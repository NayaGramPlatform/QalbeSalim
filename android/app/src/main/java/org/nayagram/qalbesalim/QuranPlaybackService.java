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
import android.graphics.Canvas;
import android.graphics.LinearGradient;
import android.graphics.Paint;
import android.graphics.RectF;
import android.graphics.Shader;
import android.graphics.Typeface;
import android.os.Build;
import android.os.IBinder;
import android.support.v4.media.MediaMetadataCompat;
import android.support.v4.media.session.MediaSessionCompat;
import android.support.v4.media.session.PlaybackStateCompat;
import androidx.annotation.Nullable;
import androidx.core.app.NotificationCompat;
import androidx.media.app.NotificationCompat.MediaStyle;

/**
 * Qalbe Salim — Luminous Sapphire-Blue Media3 Foreground Notification & Lock-Screen Service.
 * Generates a bright Islamic Sapphire-Cyan-Emerald album artwork bitmap so Android 13-16 & MIUI/HyperOS
 * render a vibrant blue/cyan media card instead of a black fallback background.
 */
public final class QuranPlaybackService extends Service {

    public static final String CHANNEL_ID = "qalbe_salim_quran_audio_v2";
    public static final int NOTIFICATION_ID = 4101;

    public static final String ACTION_UPDATE = "org.nayagram.qalbesalim.ACTION_AUDIO_UPDATE";
    public static final String ACTION_PLAY_PAUSE = "org.nayagram.qalbesalim.ACTION_AUDIO_PLAY_PAUSE";
    public static final String ACTION_NEXT = "org.nayagram.qalbesalim.ACTION_AUDIO_NEXT";
    public static final String ACTION_PREV = "org.nayagram.qalbesalim.ACTION_AUDIO_PREV";
    public static final String ACTION_STOP = "org.nayagram.qalbesalim.ACTION_AUDIO_STOP";

    public static final String EXTRA_TITLE = "title";
    public static final String EXTRA_SUBTITLE = "subtitle";
    public static final String EXTRA_PLAYING = "playing";
    public static final String EXTRA_DURATION = "duration";
    public static final String EXTRA_POSITION = "position";

    private MediaSessionCompat mediaSession;
    private Bitmap artworkBitmap;
    private boolean isForegroundStarted = false;

    @Override
    public void onCreate() {
        super.onCreate();
        ensureChannel();
        artworkBitmap = buildBrandArtworkBitmap();
        try {
            mediaSession = new MediaSessionCompat(this, "QalbeSalimAudioSession");
            mediaSession.setCallback(new MediaSessionCompat.Callback() {
                @Override
                public void onPlay() {
                    if (AzanAudioEngine.getInstance(getApplicationContext()).isActive()) {
                        AzanAudioEngine.getInstance(getApplicationContext()).resume();
                    } else {
                        QuranAudioEngine.getInstance(getApplicationContext()).resume();
                    }
                }

                @Override
                public void onPause() {
                    AzanAudioEngine.getInstance(getApplicationContext()).pause();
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
                    AzanAudioEngine.getInstance(getApplicationContext()).stop();
                    QuranAudioEngine.getInstance(getApplicationContext()).stop();
                    stopSelfSafely();
                }
            });
            mediaSession.setActive(true);
        } catch (Throwable ignored) {
        }
    }

    /**
     * Generates a crisp luminous Sapphire -> Cyan -> Emerald Islamic brand artwork (384x384).
     * Android 13-16 & Xiaomi MIUI/HyperOS extract notification card tint from METADATA_KEY_ALBUM_ART,
     * turning the media notification from black into Qalbe Salim's signature blue-cyan palette.
     */
    private Bitmap buildBrandArtworkBitmap() {
        try {
            final int size = 384;
            Bitmap bmp = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888);
            Canvas canvas = new Canvas(bmp);

            Paint bgPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
            bgPaint.setShader(new LinearGradient(
                    0f, 0f, size, size,
                    new int[]{0xFF0A2540, 0xFF0F3460, 0xFF064E3B},
                    new float[]{0f, 0.55f, 1f},
                    Shader.TileMode.CLAMP
            ));
            canvas.drawRect(0, 0, size, size, bgPaint);

            // Soft geometric Islamic concentric rings
            Paint ringPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
            ringPaint.setStyle(Paint.Style.STROKE);
            ringPaint.setStrokeWidth(4f);
            ringPaint.setColor(0x38FFFFFF);
            canvas.drawCircle(size * 0.5f, size * 0.44f, 128f, ringPaint);
            canvas.drawCircle(size * 0.5f, size * 0.44f, 92f, ringPaint);

            // Soft inner medallion glow
            Paint glowPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
            glowPaint.setColor(0x28FFFFFF);
            canvas.drawCircle(size * 0.5f, size * 0.44f, 74f, glowPaint);

            // Crescent moon emblem
            Paint moonPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
            moonPaint.setColor(0xFFFFFFFF);
            canvas.drawCircle(size * 0.48f, size * 0.42f, 44f, moonPaint);
            Paint cutPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
            cutPaint.setColor(0xFF0F3460);
            canvas.drawCircle(size * 0.54f, size * 0.39f, 36f, cutPaint);

            // Accent star dot
            Paint starPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
            starPaint.setColor(0xFF38BDF8);
            canvas.drawCircle(size * 0.62f, size * 0.34f, 9f, starPaint);

            // Clean brand pill at bottom
            Paint pillPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
            pillPaint.setColor(0x33FFFFFF);
            canvas.drawRoundRect(new RectF(52f, 276f, size - 52f, 338f), 26f, 26f, pillPaint);

            Paint txtPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
            txtPaint.setColor(0xFFFFFFFF);
            txtPaint.setTextAlign(Paint.Align.CENTER);
            txtPaint.setTextSize(30f);
            txtPaint.setTypeface(Typeface.create(Typeface.SANS_SERIF, Typeface.BOLD));
            canvas.drawText("Qalbe Salim", size * 0.5f, 317f, txtPaint);

            return bmp;
        } catch (Throwable ignored) {
            return null;
        }
    }

    @Override
    public int onStartCommand(Intent intent, int flags, int startId) {
        if (intent == null) {
            return START_NOT_STICKY;
        }
        String action = intent.getAction();
        QuranAudioEngine quran = QuranAudioEngine.getInstance(getApplicationContext());
        AzanAudioEngine azan = AzanAudioEngine.getInstance(getApplicationContext());
        if (ACTION_STOP.equals(action)) {
            azan.stop();
            quran.stop();
            stopSelfSafely();
            return START_NOT_STICKY;
        } else if (ACTION_PLAY_PAUSE.equals(action)) {
            if (azan.isActive()) {
                if (azan.isPlayingNow()) {
                    azan.pause();
                } else {
                    azan.resume();
                }
            } else if (quran.isPlaying()) {
                quran.pause();
            } else {
                quran.resume();
            }
            return START_NOT_STICKY;
        } else if (ACTION_NEXT.equals(action)) {
            quran.emitRemoteCommand("next");
            return START_NOT_STICKY;
        } else if (ACTION_PREV.equals(action)) {
            quran.emitRemoteCommand("previous");
            return START_NOT_STICKY;
        }

        String title = intent.getStringExtra(EXTRA_TITLE);
        String subtitle = intent.getStringExtra(EXTRA_SUBTITLE);
        boolean playing = intent.getBooleanExtra(EXTRA_PLAYING, true);
        long duration = intent.getLongExtra(EXTRA_DURATION, 0L);
        long position = intent.getLongExtra(EXTRA_POSITION, 0L);
        if (title == null || title.isEmpty()) title = "Qalbe Salim";
        if (subtitle == null || subtitle.isEmpty()) subtitle = "Islamic Audio Player";

        updateMediaSession(title, subtitle, playing, duration, position);
        Notification notif = buildNotification(title, subtitle, playing);
        promoteOrUpdateNotification(notif, playing);
        return START_NOT_STICKY;
    }

    private void updateMediaSession(String title, String subtitle, boolean playing, long duration, long position) {
        if (mediaSession == null) return;
        try {
            MediaMetadataCompat.Builder meta = new MediaMetadataCompat.Builder()
                    .putString(MediaMetadataCompat.METADATA_KEY_TITLE, title)
                    .putString(MediaMetadataCompat.METADATA_KEY_ARTIST, subtitle)
                    .putString(MediaMetadataCompat.METADATA_KEY_ALBUM, "Qalbe Salim")
                    .putLong(MediaMetadataCompat.METADATA_KEY_DURATION, Math.max(0L, duration));
            if (artworkBitmap != null) {
                meta.putBitmap(MediaMetadataCompat.METADATA_KEY_ALBUM_ART, artworkBitmap);
                meta.putBitmap(MediaMetadataCompat.METADATA_KEY_DISPLAY_ICON, artworkBitmap);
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
                .setColor(0xFF0F3460)
                .setColorized(true)
                .setContentTitle(title)
                .setContentText(subtitle)
                .setSubText("Qalbe Salim")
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

        if (artworkBitmap != null) {
            builder.setLargeIcon(artworkBitmap);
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
                            "Qalbe Salim Audio Player",
                            NotificationManager.IMPORTANCE_LOW
                    );
                    ch.setDescription("Luminous lock-screen controls for Quran & Adhan playback");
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
