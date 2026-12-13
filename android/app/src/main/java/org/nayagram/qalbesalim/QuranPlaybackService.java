package org.nayagram.qalbesalim;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.app.Service;
import android.content.Context;
import android.content.Intent;
import android.content.pm.ServiceInfo;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.os.Build;
import android.os.IBinder;
import android.support.v4.media.MediaMetadataCompat;
import android.support.v4.media.session.MediaSessionCompat;
import android.support.v4.media.session.PlaybackStateCompat;

import androidx.annotation.Nullable;
import androidx.core.app.NotificationCompat;
import androidx.media.app.NotificationCompat.MediaStyle;

/**
 * Qalbe Salim — Universal Foreground Media Playback Service
 * Provides lock-screen controls, notification media controls (Prev / Play-Pause / Next / Stop),
 * Bluetooth / wired headphone AVRCP media button callbacks, and background audio continuity
 * across Android 7 through Android 16 (Samsung, Xiaomi/MIUI, Pixel, Oppo, Vivo, Realme, OnePlus).
 */
public final class QuranPlaybackService extends Service {
    public static final String CHANNEL_ID = "qalbe_salim_quran_audio_channel";
    public static final int NOTIFICATION_ID = 4101;

    public static final String ACTION_UPDATE = "org.nayagram.qalbesalim.ACTION_AUDIO_UPDATE";
    public static final String ACTION_PLAY_PAUSE = "org.nayagram.qalbesalim.ACTION_AUDIO_PLAY_PAUSE";
    public static final String ACTION_NEXT = "org.nayagram.qalbesalim.ACTION_AUDIO_NEXT";
    public static final String ACTION_PREV = "org.nayagram.qalbesalim.ACTION_AUDIO_PREV";
    public static final String ACTION_STOP = "org.nayagram.qalbesalim.ACTION_AUDIO_STOP";

    public static final String EXTRA_TITLE = "extra_title";
    public static final String EXTRA_SUBTITLE = "extra_subtitle";
    public static final String EXTRA_PLAYING = "extra_playing";
    public static final String EXTRA_DURATION = "extra_duration";
    public static final String EXTRA_POSITION = "extra_position";

    private MediaSessionCompat mediaSession;
    private Bitmap largeIcon;
    private boolean isForegroundStarted = false;

    @Override
    public void onCreate() {
        super.onCreate();
        ensureChannel();
        try {
            largeIcon = BitmapFactory.decodeResource(getResources(), R.mipmap.ic_launcher);
        } catch (Throwable ignored) {
        }
        try {
            mediaSession = new MediaSessionCompat(this, "QalbeSalimQuranSession");
            mediaSession.setCallback(new MediaSessionCompat.Callback() {
                @Override
                public void onPlay() {
                    QuranAudioEngine.getInstance(getApplicationContext()).resume();
                }

                @Override
                public void onPause() {
                    QuranAudioEngine.getInstance(getApplicationContext()).pause();
                }

                @Override
                public void onSkipToNext() {
                    QuranAudioEngine.getInstance(getApplicationContext()).emitRemoteCommand("next");
                }

                @Override
                public void onSkipToPrevious() {
                    QuranAudioEngine.getInstance(getApplicationContext()).emitRemoteCommand("previous");
                }

                @Override
                public void onStop() {
                    QuranAudioEngine.getInstance(getApplicationContext()).stop();
                    stopSelfSafely();
                }
            });
            mediaSession.setActive(true);
        } catch (Throwable ignored) {
        }
    }

    @Override
    public int onStartCommand(Intent intent, int flags, int startId) {
        if (intent == null) {
            return START_NOT_STICKY;
        }
        String action = intent.getAction();
        QuranAudioEngine engine = QuranAudioEngine.getInstance(getApplicationContext());
        if (ACTION_STOP.equals(action)) {
            engine.stop();
            stopSelfSafely();
            return START_NOT_STICKY;
        } else if (ACTION_PLAY_PAUSE.equals(action)) {
            if (engine.isPlaying()) {
                engine.pause();
            } else {
                engine.resume();
            }
            return START_NOT_STICKY;
        } else if (ACTION_NEXT.equals(action)) {
            engine.emitRemoteCommand("next");
            return START_NOT_STICKY;
        } else if (ACTION_PREV.equals(action)) {
            engine.emitRemoteCommand("previous");
            return START_NOT_STICKY;
        }

        String title = intent.getStringExtra(EXTRA_TITLE);
        String subtitle = intent.getStringExtra(EXTRA_SUBTITLE);
        boolean playing = intent.getBooleanExtra(EXTRA_PLAYING, true);
        long duration = intent.getLongExtra(EXTRA_DURATION, 0L);
        long position = intent.getLongExtra(EXTRA_POSITION, 0L);

        if (title == null || title.isEmpty()) {
            title = "Qalbe Salim · Holy Quran";
        }
        if (subtitle == null || subtitle.isEmpty()) {
            subtitle = "Quran Recitation";
        }

        updateSessionState(title, subtitle, playing, duration, position);
        Notification notif = buildNotification(title, subtitle, playing);
        promoteOrUpdateNotification(notif, playing);
        return START_NOT_STICKY;
    }

    private void updateSessionState(String title, String subtitle, boolean playing, long duration, long position) {
        if (mediaSession == null) return;
        try {
            MediaMetadataCompat.Builder meta = new MediaMetadataCompat.Builder()
                    .putString(MediaMetadataCompat.METADATA_KEY_TITLE, title)
                    .putString(MediaMetadataCompat.METADATA_KEY_ARTIST, subtitle)
                    .putString(MediaMetadataCompat.METADATA_KEY_ALBUM, "Qalbe Salim · Holy Quran");
            if (duration > 0) {
                meta.putLong(MediaMetadataCompat.METADATA_KEY_DURATION, duration);
            }
            if (largeIcon != null) {
                meta.putBitmap(MediaMetadataCompat.METADATA_KEY_ALBUM_ART, largeIcon);
            }
            mediaSession.setMetadata(meta.build());

            long actions = PlaybackStateCompat.ACTION_PLAY
                    | PlaybackStateCompat.ACTION_PAUSE
                    | PlaybackStateCompat.ACTION_PLAY_PAUSE
                    | PlaybackStateCompat.ACTION_SKIP_TO_NEXT
                    | PlaybackStateCompat.ACTION_SKIP_TO_PREVIOUS
                    | PlaybackStateCompat.ACTION_STOP;
            int state = playing ? PlaybackStateCompat.STATE_PLAYING : PlaybackStateCompat.STATE_PAUSED;
            PlaybackStateCompat pb = new PlaybackStateCompat.Builder()
                    .setActions(actions)
                    .setState(state, Math.max(0L, position), playing ? 1.0f : 0.0f)
                    .build();
            mediaSession.setPlaybackState(pb);
        } catch (Throwable ignored) {
        }
    }

    private Notification buildNotification(String title, String subtitle, boolean playing) {
        Intent openIntent = new Intent(this, MainActivity.class);
        openIntent.setFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP | Intent.FLAG_ACTIVITY_SINGLE_TOP);
        openIntent.putExtra(QalbeReminderReceiver.EXTRA_ROUTE, "audio_player");
        openIntent.putExtra(QalbeReminderReceiver.EXTRA_TITLE, title);
        openIntent.putExtra(QalbeReminderReceiver.EXTRA_BODY, subtitle);
        openIntent.putExtra(QalbeReminderReceiver.EXTRA_TIME_MS, System.currentTimeMillis());

        int piFlags = PendingIntent.FLAG_UPDATE_CURRENT;
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            piFlags |= PendingIntent.FLAG_IMMUTABLE;
        }
        PendingIntent contentPi = PendingIntent.getActivity(this, 4100, openIntent, piFlags);

        PendingIntent prevPi = serviceActionPendingIntent(ACTION_PREV, 4102);
        PendingIntent playPausePi = serviceActionPendingIntent(ACTION_PLAY_PAUSE, 4103);
        PendingIntent nextPi = serviceActionPendingIntent(ACTION_NEXT, 4104);
        PendingIntent stopPi = serviceActionPendingIntent(ACTION_STOP, 4105);

        NotificationCompat.Builder builder = new NotificationCompat.Builder(this, CHANNEL_ID)
                .setSmallIcon(R.drawable.ic_stat_qalbe_salim)
                .setColor(0xFF0B63CE)
                .setContentTitle(title)
                .setContentText(subtitle)
                .setContentIntent(contentPi)
                .setDeleteIntent(stopPi)
                .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
                .setOnlyAlertOnce(true)
                .setOngoing(playing)
                .setShowWhen(false)
                .addAction(android.R.drawable.ic_media_previous, "Previous", prevPi)
                .addAction(
                        playing ? android.R.drawable.ic_media_pause : android.R.drawable.ic_media_play,
                        playing ? "Pause" : "Play",
                        playPausePi
                )
                .addAction(android.R.drawable.ic_media_next, "Next", nextPi)
                .addAction(android.R.drawable.ic_menu_close_clear_cancel, "Stop", stopPi);

        if (largeIcon != null) {
            builder.setLargeIcon(largeIcon);
        }

        if (mediaSession != null) {
            builder.setStyle(new MediaStyle()
                    .setMediaSession(mediaSession.getSessionToken())
                    .setShowActionsInCompactView(0, 1, 2));
        }

        return builder.build();
    }

    private PendingIntent serviceActionPendingIntent(String action, int reqCode) {
        Intent i = new Intent(this, QuranPlaybackService.class);
        i.setAction(action);
        int flags = PendingIntent.FLAG_UPDATE_CURRENT;
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            flags |= PendingIntent.FLAG_IMMUTABLE;
        }
        return PendingIntent.getService(this, reqCode, i, flags);
    }

    private void promoteOrUpdateNotification(Notification notif, boolean playing) {
        try {
            if (!isForegroundStarted) {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    startForeground(
                            NOTIFICATION_ID,
                            notif,
                            ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK
                    );
                } else {
                    startForeground(NOTIFICATION_ID, notif);
                }
                isForegroundStarted = true;
            } else {
                NotificationManager nm = (NotificationManager) getSystemService(Context.NOTIFICATION_SERVICE);
                if (nm != null) {
                    nm.notify(NOTIFICATION_ID, notif);
                }
            }
        } catch (Throwable t) {
            // Safe fallback on OEM background restriction: post standard notification without crashing
            try {
                NotificationManager nm = (NotificationManager) getSystemService(Context.NOTIFICATION_SERVICE);
                if (nm != null) {
                    nm.notify(NOTIFICATION_ID, notif);
                }
            } catch (Throwable ignored) {
            }
        }
    }

    private void ensureChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            try {
                NotificationManager nm = (NotificationManager) getSystemService(Context.NOTIFICATION_SERVICE);
                if (nm != null) {
                    NotificationChannel ch = new NotificationChannel(
                            CHANNEL_ID,
                            "Qalbe Salim Quran Audio Player",
                            NotificationManager.IMPORTANCE_LOW
                    );
                    ch.setDescription("Lock-screen and notification controls for Quran recitation");
                    ch.setShowBadge(false);
                    nm.createNotificationChannel(ch);
                }
            } catch (Throwable ignored) {
            }
        }
    }

    private void stopSelfSafely() {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                stopForeground(STOP_FOREGROUND_REMOVE);
            } else {
                //noinspection deprecation
                stopForeground(true);
            }
        } catch (Throwable ignored) {
        }
        isForegroundStarted = false;
        stopSelf();
    }

    @Override
    public void onDestroy() {
        if (mediaSession != null) {
            try {
                mediaSession.setActive(false);
                mediaSession.release();
            } catch (Throwable ignored) {
            }
            mediaSession = null;
        }
        isForegroundStarted = false;
        super.onDestroy();
    }

    @Nullable
    @Override
    public IBinder onBind(Intent intent) {
        return null;
    }

    public static void syncState(
            Context ctx,
            String title,
            String subtitle,
            boolean playing,
            long durationMs,
            long positionMs
    ) {
        if (ctx == null) return;
        try {
            Intent i = new Intent(ctx.getApplicationContext(), QuranPlaybackService.class);
            i.setAction(ACTION_UPDATE);
            i.putExtra(EXTRA_TITLE, title);
            i.putExtra(EXTRA_SUBTITLE, subtitle);
            i.putExtra(EXTRA_PLAYING, playing);
            i.putExtra(EXTRA_DURATION, durationMs);
            i.putExtra(EXTRA_POSITION, positionMs);
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && playing) {
                ctx.getApplicationContext().startForegroundService(i);
            } else {
                ctx.getApplicationContext().startService(i);
            }
        } catch (Throwable ignored) {
        }
    }

    public static void stopService(Context ctx) {
        if (ctx == null) return;
        try {
            Intent i = new Intent(ctx.getApplicationContext(), QuranPlaybackService.class);
            ctx.getApplicationContext().stopService(i);
            NotificationManager nm = (NotificationManager) ctx.getApplicationContext().getSystemService(Context.NOTIFICATION_SERVICE);
            if (nm != null) {
                nm.cancel(NOTIFICATION_ID);
            }
        } catch (Throwable ignored) {
        }
    }
}
