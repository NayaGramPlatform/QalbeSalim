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
import android.graphics.Path;
import android.graphics.Matrix;
import android.graphics.BitmapShader;
import android.graphics.BitmapFactory;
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
    private void drawStarRosette(Canvas canvas, float cx, float cy, float radius, Paint outerP, Paint innerP) {
        for (int sq = 0; sq < 2; sq++) {
            Path p = new Path();
            double base = sq * (Math.PI / 4.0);
            for (int i = 0; i < 4; i++) {
                double a = base + i * (Math.PI / 2.0);
                float x = (float) (cx + radius * Math.cos(a));
                float y = (float) (cy + radius * Math.sin(a));
                if (i == 0) p.moveTo(x, y); else p.lineTo(x, y);
            }
            p.close();
            canvas.drawPath(p, outerP);
        }
        for (int sq = 0; sq < 2; sq++) {
            Path p = new Path();
            double base = Math.PI / 8.0 + sq * (Math.PI / 4.0);
            float r = radius * 0.72f;
            for (int i = 0; i < 4; i++) {
                double a = base + i * (Math.PI / 2.0);
                float x = (float) (cx + r * Math.cos(a));
                float y = (float) (cy + r * Math.sin(a));
                if (i == 0) p.moveTo(x, y); else p.lineTo(x, y);
            }
            p.close();
            canvas.drawPath(p, innerP);
        }
        canvas.drawCircle(cx, cy, radius * 1.15f, innerP);
        canvas.drawCircle(cx, cy, radius * 1.02f, outerP);
    }

    private Bitmap buildBrandArtworkBitmap() {
        try {
            final int size = 384;
            Bitmap bmp = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888);
            Canvas canvas = new Canvas(bmp);

            // Vibrant Qalbe Salim Royal Blue -> Ocean Blue -> Sky-Cyan gradient
            Paint bgPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
            bgPaint.setShader(new LinearGradient(
                    0f, 0f, size, size,
                    new int[]{0xFF0D47A1, 0xFF0284C7, 0xFF00A3E0},
                    new float[]{0f, 0.52f, 1f},
                    Shader.TileMode.CLAMP
            ));
            canvas.drawRect(0, 0, size, size, bgPaint);

            // Crisp ornate Islamic geometric star rosettes
            Paint geoOuter = new Paint(Paint.ANTI_ALIAS_FLAG);
            geoOuter.setStyle(Paint.Style.STROKE);
            geoOuter.setStrokeWidth(3.0f);
            geoOuter.setColor(0x52FFFFFF);

            Paint geoInner = new Paint(Paint.ANTI_ALIAS_FLAG);
            geoInner.setStyle(Paint.Style.STROKE);
            geoInner.setStrokeWidth(2.0f);
            geoInner.setColor(0x36FFFFFF);

            drawStarRosette(canvas, size * 0.5f, size * 0.5f, 148f, geoOuter, geoInner);
            drawStarRosette(canvas, size * 0.14f, size * 0.14f, 64f, geoInner, geoInner);
            drawStarRosette(canvas, size * 0.86f, size * 0.86f, 64f, geoInner, geoInner);

            // Luminous white outer medallion frame
            float cx = size * 0.5f;
            float cy = size * 0.5f;
            Paint haloPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
            haloPaint.setColor(0x36FFFFFF);
            canvas.drawCircle(cx, cy, 114f, haloPaint);

            Paint whiteRim = new Paint(Paint.ANTI_ALIAS_FLAG);
            whiteRim.setColor(0xFFFFFFFF);
            canvas.drawCircle(cx, cy, 102f, whiteRim);

            // Composite the real Qalbe Salim launcher logo cleanly inside the medallion
            Bitmap logo = null;
            try {
                logo = BitmapFactory.decodeResource(getResources(), R.drawable.launch_logo);
            } catch (Throwable ignored) {
            }
            if (logo != null && logo.getWidth() > 0 && logo.getHeight() > 0) {
                float r = 94f;
                float d = r * 2f;
                float scale = Math.max(d / logo.getWidth(), d / logo.getHeight());
                Matrix mat = new Matrix();
                mat.setScale(scale, scale);
                mat.postTranslate(cx - (logo.getWidth() * scale) / 2f, cy - (logo.getHeight() * scale) / 2f);
                BitmapShader shader = new BitmapShader(logo, Shader.TileMode.CLAMP, Shader.TileMode.CLAMP);
                shader.setLocalMatrix(mat);
                Paint logoPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
                logoPaint.setShader(shader);
                canvas.drawCircle(cx, cy, r, logoPaint);
            } else {
                // Clean crescent fallback if resource ever unavailable
                Paint core = new Paint(Paint.ANTI_ALIAS_FLAG);
                core.setColor(0xFF0284C7);
                canvas.drawCircle(cx, cy, 94f, core);
                Paint moon = new Paint(Paint.ANTI_ALIAS_FLAG);
                moon.setColor(0xFFFFFFFF);
                canvas.drawCircle(cx - 4f, cy, 46f, moon);
                Paint cut = new Paint(Paint.ANTI_ALIAS_FLAG);
                cut.setColor(0xFF0284C7);
                canvas.drawCircle(cx + 18f, cy - 10f, 38f, cut);
            }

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
                .setColor(0xFF0284C7)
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
