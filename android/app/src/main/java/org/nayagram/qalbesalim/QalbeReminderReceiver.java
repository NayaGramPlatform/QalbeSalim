package org.nayagram.qalbesalim;

import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.content.res.AssetFileDescriptor;
import android.media.AudioAttributes;
import android.media.MediaPlayer;
import android.net.Uri;
import android.os.Build;
import android.os.Handler;
import android.os.Looper;
import android.os.PowerManager;

import androidx.core.app.NotificationCompat;

import java.io.File;
import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.Date;
import java.util.Locale;

/**
 * Qalbe Salim — Reliable Exact-Time Prayer Adhan & Smart Reminder Receiver
 * - Plays built-in res/raw Adhan MP3 (or custom user file) with PARTIAL_WAKE_LOCK + USAGE_ALARM
 * - Clean light notification card with one-tap "আজান বন্ধ করুন / Stop Adhan" button
 * - Automatically reschedules itself for tomorrow so every prayer rings daily without opening the app
 */
public final class QalbeReminderReceiver extends BroadcastReceiver {
    public static final String CHANNEL_ADHAN_ALERT = "qalbe_salim_adhan_voice_v2";
    public static final String CHANNEL_ID = "qalbe_salim_namaz_v5";
    public static final String CHANNEL_PRE_PRAYER = "qalbe_salim_pre_prayer_v5";
    public static final String CHANNEL_DAILY_WORSHIP = "qalbe_salim_worship_v5";
    public static final String CHANNEL_SILENT = "qalbe_salim_silent_channel";
    public static final String CHANNEL_VIBRATE = "qalbe_salim_vibe_channel";

    public static final String ACTION_STOP_AZAN = "org.nayagram.qalbesalim.ACTION_STOP_AZAN";
    public static final String EXTRA_ID = "reminder_id";
    public static final String EXTRA_TITLE = "reminder_title";
    public static final String EXTRA_BODY = "reminder_body";
    public static final String EXTRA_TIME_MS = "reminder_time_ms";
    public static final String EXTRA_ROUTE = "reminder_route";
    public static final String EXTRA_AZAN_PATH = "reminder_azan_path";
    public static final String EXTRA_CHANNEL = "reminder_channel";
    public static final String EXTRA_MODE = "reminder_mode"; // full_azan | short_azan | silent | vibration
    public static final String EXTRA_DAY_OF_WEEK = "reminder_day_of_week";
    public static final String EXTRA_HOUR = "reminder_hour";
    public static final String EXTRA_MINUTE = "reminder_minute";

    private static final Handler mainHandler = new Handler(Looper.getMainLooper());
    private static MediaPlayer activeAzanPlayer;
    private static Runnable shortAzanStopRunnable;
    private static PowerManager.WakeLock activeWakeLock;

    public static synchronized void stopActiveAzan() {
        if (shortAzanStopRunnable != null) {
            mainHandler.removeCallbacks(shortAzanStopRunnable);
            shortAzanStopRunnable = null;
        }
        if (activeAzanPlayer != null) {
            try {
                if (activeAzanPlayer.isPlaying()) {
                    activeAzanPlayer.stop();
                }
                activeAzanPlayer.release();
            } catch (Throwable ignored) {
            }
            activeAzanPlayer = null;
        }
        if (activeWakeLock != null) {
            try {
                if (activeWakeLock.isHeld()) {
                    activeWakeLock.release();
                }
            } catch (Throwable ignored) {
            }
            activeWakeLock = null;
        }
    }

    private static synchronized boolean playAdhanNow(Context ctx, String pathOrRaw, boolean shortClip) {
        stopActiveAzan();
        try {
            // Hold partial wakelock so MIUI/Android keeps playing Adhan cleanly when screen is locked
            PowerManager pm = (PowerManager) ctx.getSystemService(Context.POWER_SERVICE);
            if (pm != null) {
                activeWakeLock = pm.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "QalbeSalim:AdhanPlayback");
                activeWakeLock.setReferenceCounted(false);
                activeWakeLock.acquire(4 * 60 * 1000L);
            }

            MediaPlayer mp = new MediaPlayer();
            mp.setAudioAttributes(new AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_ALARM)
                    .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                    .build());

            boolean sourceSet = false;
            if (pathOrRaw != null && !pathOrRaw.trim().isEmpty()) {
                String clean = pathOrRaw.trim();
                if (!clean.startsWith(AzanAudioEngine.RAW_PREFIX)) {
                    File f = new File(clean);
                    if (f.exists() && f.length() > 4096L) {
                        mp.setDataSource(ctx, Uri.fromFile(f));
                        sourceSet = true;
                    }
                }
            }
            if (!sourceSet) {
                int rawRes = AzanAudioEngine.getBundledRawResId(pathOrRaw);
                if (rawRes == 0) rawRes = R.raw.adhan_makkah_haram;
                AssetFileDescriptor afd = ctx.getResources().openRawResourceFd(rawRes);
                if (afd != null) {
                    mp.setDataSource(afd.getFileDescriptor(), afd.getStartOffset(), afd.getLength());
                    afd.close();
                    sourceSet = true;
                }
            }
            if (!sourceSet) {
                mp.release();
                stopActiveAzan();
                return false;
            }

            mp.setOnCompletionListener(p -> stopActiveAzan());
            mp.setOnErrorListener((p, w, e) -> {
                stopActiveAzan();
                return true;
            });
            mp.prepare();
            mp.start();
            activeAzanPlayer = mp;

            if (shortClip) {
                shortAzanStopRunnable = QalbeReminderReceiver::stopActiveAzan;
                mainHandler.postDelayed(shortAzanStopRunnable, 25_000L);
            }
            return true;
        } catch (Throwable ignored) {
            stopActiveAzan();
            return false;
        }
    }

    public static String formatTimestamp(long timeMs) {
        try {
            SimpleDateFormat sdf = new SimpleDateFormat("dd MMM yyyy · hh:mm a", Locale.getDefault());
            return sdf.format(new Date(timeMs));
        } catch (Throwable ignored) {
            return "";
        }
    }

    public static void ensureChannels(NotificationManager nm) {
        ensureChannels(null, nm);
    }

    public static void ensureChannels(Context ctx, NotificationManager nm) {
        if (nm == null || Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return;
        Uri prayerChimeUri = null;
        Uri preChimeUri = null;
        Uri worshipChimeUri = null;
        AudioAttributes chimeAttrs = null;
        if (ctx != null) {
            String pkg = ctx.getPackageName();
            prayerChimeUri = Uri.parse("android.resource://" + pkg + "/" + R.raw.qalbe_notif_prayer);
            preChimeUri = Uri.parse("android.resource://" + pkg + "/" + R.raw.qalbe_notif_pre_prayer);
            worshipChimeUri = Uri.parse("android.resource://" + pkg + "/" + R.raw.qalbe_notif_worship);
            chimeAttrs = new AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_NOTIFICATION)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build();
        }
        // Clean up older channel versions so Android refreshes the 3 real chime URIs
        String[] stale = new String[]{
                "qalbe_salim_namaz_channel", "qalbe_salim_namaz_v1", "qalbe_salim_namaz_v2", "qalbe_salim_namaz_v3", "qalbe_salim_namaz_v4",
                "qalbe_salim_pre_prayer_v1", "qalbe_salim_pre_prayer_v2", "qalbe_salim_pre_prayer_v3", "qalbe_salim_pre_prayer_v4",
                "qalbe_salim_daily_worship_channel", "qalbe_salim_worship_v1", "qalbe_salim_worship_v2", "qalbe_salim_worship_v3", "qalbe_salim_worship_v4"
        };
        for (String sid : stale) {
            try { nm.deleteNotificationChannel(sid); } catch (Throwable ignored) {}
        }
        // Dedicated silent-ping high-importance Adhan banner channel so system beep never clashes with Muezzin voice
        NotificationChannel adhan = new NotificationChannel(
                CHANNEL_ADHAN_ALERT, "Prayer Adhan Alerts", NotificationManager.IMPORTANCE_HIGH);
        adhan.setDescription("Exact-time prayer alerts with full Adhan voice and Stop button");
        adhan.setSound(null, null);
        adhan.enableVibration(true);
        adhan.setVibrationPattern(new long[]{0, 250, 150, 250});
        nm.createNotificationChannel(adhan);

        NotificationChannel prayer = new NotificationChannel(
                CHANNEL_ID, "Prayer Times & Alerts", NotificationManager.IMPORTANCE_HIGH);
        prayer.setDescription("Daily 5-waqt prayer times with warm mosque chime");
        if (prayerChimeUri != null && chimeAttrs != null) {
            prayer.setSound(prayerChimeUri, chimeAttrs);
        }
        prayer.enableVibration(true);
        nm.createNotificationChannel(prayer);

        NotificationChannel pre = new NotificationChannel(
                CHANNEL_PRE_PRAYER, "Pre-Prayer Preparation", NotificationManager.IMPORTANCE_HIGH);
        pre.setDescription("Early preparation reminders with gentle crystal droplet chime");
        if (preChimeUri != null && chimeAttrs != null) {
            pre.setSound(preChimeUri, chimeAttrs);
        }
        pre.enableVibration(true);
        nm.createNotificationChannel(pre);

        NotificationChannel daily = new NotificationChannel(
                CHANNEL_DAILY_WORSHIP, "Daily Quran, Zikr & Jumu'ah", NotificationManager.IMPORTANCE_HIGH);
        daily.setDescription("Daily Quran, Zikr, Jumu'ah & Islamic Day alerts with serene chime");
        if (worshipChimeUri != null && chimeAttrs != null) {
            daily.setSound(worshipChimeUri, chimeAttrs);
        }
        daily.enableVibration(true);
        nm.createNotificationChannel(daily);

        NotificationChannel silent = new NotificationChannel(
                CHANNEL_SILENT, "Silent Prayer Alerts", NotificationManager.IMPORTANCE_LOW);
        silent.setDescription("Quiet visual prayer notifications without sound or vibration");
        silent.setSound(null, null);
        silent.enableVibration(false);
        nm.createNotificationChannel(silent);

        NotificationChannel vibe = new NotificationChannel(
                CHANNEL_VIBRATE, "Vibration Prayer Alerts", NotificationManager.IMPORTANCE_HIGH);
        vibe.setDescription("Prayer notifications with vibration only");
        vibe.setSound(null, null);
        vibe.enableVibration(true);
        vibe.setVibrationPattern(new long[]{0, 350, 200, 350, 200, 450});
        nm.createNotificationChannel(vibe);
    }

    private static int resolveNotificationColor(String channelId, String mode, int id, boolean playedAzan, String route) {
        if (playedAzan || CHANNEL_ADHAN_ALERT.equals(channelId)) {
            // Rotate rich spiritual hues across the 5 prayers (Emerald, Royal Blue, Cyan, Violet, Teal)
            int[] prayerHues = new int[]{0xFF059669, 0xFF0284C7, 0xFF0891B2, 0xFF7C3AED, 0xFF0D9488};
            return prayerHues[Math.abs(id) % prayerHues.length];
        }
        if (CHANNEL_PRE_PRAYER.equals(channelId)) {
            return 0xFF0891B2; // Luminous Cyan
        }
        if (CHANNEL_DAILY_WORSHIP.equals(channelId)) {
            return 0xFF7C3AED; // Royal Violet
        }
        if ("vibration".equals(mode) || CHANNEL_VIBRATE.equals(channelId)) {
            return 0xFF4F46E5; // Indigo
        }
        if ("silent".equals(mode) || CHANNEL_SILENT.equals(channelId)) {
            return 0xFF0D9488; // Deep Teal
        }
        if ("audio_player".equals(route) || "quran".equals(route)) {
            return 0xFF0284C7; // Sapphire Blue
        }
        return 0xFF059669; // Emerald Green
    }

    private static boolean isBengaliLanguage(Context ctx) {
        try {
            SharedPreferences sp = ctx.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE);
            String lang = sp.getString("flutter.qalbe_language_code", "bn");
            return lang == null || lang.startsWith("bn");
        } catch (Throwable ignored) {
            return true;
        }
    }

    @Override
    public void onReceive(Context context, Intent intent) {
        if (context == null || intent == null) return;
        if (ACTION_STOP_AZAN.equals(intent.getAction())) {
            stopActiveAzan();
            try {
                int cancelId = intent.getIntExtra(EXTRA_ID, -1);
                if (cancelId != -1) {
                    NotificationManager nm = (NotificationManager) context.getSystemService(Context.NOTIFICATION_SERVICE);
                    if (nm != null) nm.cancel(cancelId);
                }
            } catch (Throwable ignored) {
            }
            return;
        }
        try {
            int id = intent.getIntExtra(EXTRA_ID, 2001);
            String title = intent.getStringExtra(EXTRA_TITLE);
            String body = intent.getStringExtra(EXTRA_BODY);
            String route = intent.getStringExtra(EXTRA_ROUTE);
            String azanPath = intent.getStringExtra(EXTRA_AZAN_PATH);
            String channelId = intent.getStringExtra(EXTRA_CHANNEL);
            String mode = intent.getStringExtra(EXTRA_MODE);
            int targetDow = intent.getIntExtra(EXTRA_DAY_OF_WEEK, 0);
            int schedHour = intent.getIntExtra(EXTRA_HOUR, -1);
            int schedMin = intent.getIntExtra(EXTRA_MINUTE, -1);

            // Auto-reschedule exact alarm for tomorrow (+1 day) so prayers ring every single day!
            if (schedHour >= 0 && schedMin >= 0) {
                Intent nextIntent = new Intent(context, QalbeReminderReceiver.class);
                nextIntent.putExtras(intent);
                QalbeBootReceiver.scheduleExactDaily(
                        context, id, schedHour, schedMin, nextIntent,
                        mode != null ? mode : "full_azan", true
                );
            }

            if (targetDow >= Calendar.SUNDAY && targetDow <= Calendar.SATURDAY) {
                int todayDow = Calendar.getInstance().get(Calendar.DAY_OF_WEEK);
                if (todayDow != targetDow) {
                    return;
                }
            }

            NotificationManager nm = (NotificationManager) context.getSystemService(Context.NOTIFICATION_SERVICE);
            if (nm == null) return;
            ensureChannels(context, nm);
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N && !nm.areNotificationsEnabled()) {
                return;
            }

            long nowMs = System.currentTimeMillis();
            if (title == null || title.isEmpty()) title = "Qalbe Salim";
            if (body == null || body.isEmpty()) body = "It is time for Salah and remembrance of Allah.";
            if (route == null || route.isEmpty()) route = "reminder_detail";
            if (mode == null || mode.isEmpty()) mode = "full_azan";

            boolean playedAzan = false;
            if ("full_azan".equals(mode) || "short_azan".equals(mode)) {
                playedAzan = playAdhanNow(context, azanPath, "short_azan".equals(mode));
                channelId = CHANNEL_ADHAN_ALERT;
            } else if ("silent".equals(mode)) {
                channelId = CHANNEL_SILENT;
            } else if ("vibration".equals(mode)) {
                channelId = CHANNEL_VIBRATE;
            } else if ("qalbe_salim_pre_prayer_v1".equals(channelId)
                    || "qalbe_salim_pre_prayer_v2".equals(channelId)
                    || "qalbe_salim_pre_prayer_v3".equals(channelId)
                    || "qalbe_salim_pre_prayer_v4".equals(channelId)
                    || CHANNEL_PRE_PRAYER.equals(channelId)) {
                channelId = CHANNEL_PRE_PRAYER;
            } else if ("qalbe_salim_worship_v1".equals(channelId)
                    || "qalbe_salim_worship_v2".equals(channelId)
                    || "qalbe_salim_worship_v3".equals(channelId)
                    || "qalbe_salim_worship_v4".equals(channelId)
                    || "qalbe_salim_daily_worship_channel".equals(channelId)
                    || CHANNEL_DAILY_WORSHIP.equals(channelId)) {
                channelId = CHANNEL_DAILY_WORSHIP;
            } else if (channelId == null
                    || channelId.isEmpty()
                    || "qalbe_salim_namaz_v1".equals(channelId)
                    || "qalbe_salim_namaz_v2".equals(channelId)
                    || "qalbe_salim_namaz_v3".equals(channelId)
                    || "qalbe_salim_namaz_v4".equals(channelId)
                    || "qalbe_salim_namaz_channel".equals(channelId)) {
                channelId = CHANNEL_ID;
            }

            Intent openIntent = new Intent(context, MainActivity.class);
            openIntent.setFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP | Intent.FLAG_ACTIVITY_SINGLE_TOP);
            openIntent.putExtra(EXTRA_ID, id);
            openIntent.putExtra(EXTRA_TITLE, title);
            openIntent.putExtra(EXTRA_BODY, body);
            openIntent.putExtra(EXTRA_TIME_MS, nowMs);
            openIntent.putExtra(EXTRA_ROUTE, route);

            int flags = PendingIntent.FLAG_UPDATE_CURRENT;
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                flags |= PendingIntent.FLAG_IMMUTABLE;
            }
            PendingIntent pi = PendingIntent.getActivity(context, id + 10000, openIntent, flags);

            // Pick distinct luminous accent color per notification category
            int accentColor = resolveNotificationColor(channelId, mode, id, playedAzan, route);

            // Clean Light Card Notification with crisp monochrome vector icon & category color
            NotificationCompat.Builder builder = new NotificationCompat.Builder(context, channelId)
                    .setSmallIcon(R.drawable.ic_stat_qalbe_salim)
                    .setColor(accentColor)
                    .setContentTitle(title)
                    .setContentText(body)
                    .setWhen(nowMs)
                    .setShowWhen(true)
                    .setContentIntent(pi)
                    .setAutoCancel(true)
                    .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
                    .setPriority("silent".equals(mode) ? NotificationCompat.PRIORITY_LOW : NotificationCompat.PRIORITY_MAX)
                    .setCategory(playedAzan ? NotificationCompat.CATEGORY_ALARM : NotificationCompat.CATEGORY_REMINDER)
                    .setStyle(new NotificationCompat.BigTextStyle().bigText(body));

            if ("silent".equals(mode)) {
                builder.setSilent(true);
            } else if (!playedAzan && !"vibration".equals(mode)) {
                try {
                    int rawId = R.raw.qalbe_notif_prayer;
                    if (CHANNEL_PRE_PRAYER.equals(channelId)) rawId = R.raw.qalbe_notif_pre_prayer;
                    else if (CHANNEL_DAILY_WORSHIP.equals(channelId)) rawId = R.raw.qalbe_notif_worship;
                    builder.setSound(Uri.parse("android.resource://" + context.getPackageName() + "/" + rawId));
                } catch (Throwable ignored) {}
            }
            if (playedAzan) {
                Intent stopI = new Intent(context, QalbeReminderReceiver.class);
                stopI.setAction(ACTION_STOP_AZAN);
                stopI.putExtra(EXTRA_ID, id);
                PendingIntent stopPi = PendingIntent.getBroadcast(context, id + 20000, stopI, flags);
                String stopLabel = isBengaliLanguage(context) ? "আজান বন্ধ করুন" : "Stop Adhan";
                builder.addAction(0, stopLabel, stopPi);
                // Do NOT attach setDeleteIntent(stopPi): clearing/swiping notification must NOT stop Adhan!
            }
            nm.notify(id, builder.build());
        } catch (Throwable ignored) {
        }
    }
}
