package org.nayagram.qalbesalim;

import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.media.AudioAttributes;
import android.media.MediaPlayer;
import android.net.Uri;
import android.os.Build;
import android.os.Handler;
import android.os.Looper;

import androidx.core.app.NotificationCompat;

import java.io.File;
import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.Date;
import java.util.Locale;

/**
 * Qalbe Salim — Smart Prayer, Adhan & Worship Notification Receiver
 * Supports 4 authentic alert modes: full_azan, short_azan (22s), silent, vibration,
 * optional weekly day-of-week filtering (e.g. Friday Jumu'ah), and one-tap Stop Adhan action.
 */
public final class QalbeReminderReceiver extends BroadcastReceiver {
    public static final String CHANNEL_ID = "qalbe_salim_namaz_channel";
    public static final String CHANNEL_PRE_PRAYER = "qalbe_salim_pre_prayer_channel";
    public static final String CHANNEL_DAILY_WORSHIP = "qalbe_salim_daily_worship_channel";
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
    public static final String EXTRA_DAY_OF_WEEK = "reminder_day_of_week"; // 0 = daily, 1..7 = Calendar.SUNDAY..SATURDAY

    private static final Handler mainHandler = new Handler(Looper.getMainLooper());
    private static MediaPlayer activeAzanPlayer;
    private static Runnable shortAzanStopRunnable;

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
    }

    private static synchronized void playOfflineAzanIfPresent(Context ctx, String path, boolean shortClip) {
        if (path == null || path.trim().isEmpty()) return;
        File f = new File(path.trim());
        if (!f.exists() || f.length() < 4096L) return;
        stopActiveAzan();
        try {
            MediaPlayer mp = new MediaPlayer();
            mp.setAudioAttributes(new AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_NOTIFICATION_EVENT)
                    .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                    .build());
            mp.setDataSource(ctx, Uri.fromFile(f));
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
                mainHandler.postDelayed(shortAzanStopRunnable, 22_000L);
            }
        } catch (Throwable ignored) {
            stopActiveAzan();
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
        if (nm == null || Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return;

        NotificationChannel prayer = new NotificationChannel(
                CHANNEL_ID, "Prayer Times & Adhan", NotificationManager.IMPORTANCE_HIGH);
        prayer.setDescription("Daily 5-waqt prayer times and Adhan alerts");
        prayer.enableVibration(true);
        nm.createNotificationChannel(prayer);

        NotificationChannel pre = new NotificationChannel(
                CHANNEL_PRE_PRAYER, "Pre-Prayer Reminders", NotificationManager.IMPORTANCE_DEFAULT);
        pre.setDescription("Early preparation reminders before prayer times");
        pre.enableVibration(true);
        nm.createNotificationChannel(pre);

        NotificationChannel daily = new NotificationChannel(
                CHANNEL_DAILY_WORSHIP, "Daily Quran, Zikr & Jumu'ah", NotificationManager.IMPORTANCE_DEFAULT);
        daily.setDescription("Daily Quran, Zikr, Jumu'ah, Islamic Days & custom reminders");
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
        vibe.setDescription("Prayer notifications with vibration only (no loud audio)");
        vibe.setSound(null, null);
        vibe.enableVibration(true);
        vibe.setVibrationPattern(new long[]{0, 350, 200, 350, 200, 450});
        nm.createNotificationChannel(vibe);
    }

    @Override
    public void onReceive(Context context, Intent intent) {
        if (context == null || intent == null) return;
        if (ACTION_STOP_AZAN.equals(intent.getAction())) {
            stopActiveAzan();
            return;
        }
        try {
            // Optional weekly day-of-week filter (e.g. Calendar.FRIDAY = 6 for Jumu'ah)
            int targetDow = intent.getIntExtra(EXTRA_DAY_OF_WEEK, 0);
            if (targetDow >= Calendar.SUNDAY && targetDow <= Calendar.SATURDAY) {
                int todayDow = Calendar.getInstance().get(Calendar.DAY_OF_WEEK);
                if (todayDow != targetDow) {
                    return;
                }
            }

            NotificationManager nm = (NotificationManager) context.getSystemService(Context.NOTIFICATION_SERVICE);
            if (nm == null) return;
            ensureChannels(nm);
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N && !nm.areNotificationsEnabled()) {
                return;
            }

            int id = intent.getIntExtra(EXTRA_ID, 2001);
            String title = intent.getStringExtra(EXTRA_TITLE);
            String body = intent.getStringExtra(EXTRA_BODY);
            String route = intent.getStringExtra(EXTRA_ROUTE);
            String azanPath = intent.getStringExtra(EXTRA_AZAN_PATH);
            String channelId = intent.getStringExtra(EXTRA_CHANNEL);
            String mode = intent.getStringExtra(EXTRA_MODE);
            long nowMs = System.currentTimeMillis();

            if (title == null || title.isEmpty()) title = "Qalbe Salim · Prayer & Zikr Reminder";
            if (body == null || body.isEmpty()) body = "Keep your heart peaceful with Salah and remembrance of Allah.";
            if (route == null || route.isEmpty()) route = "reminder_detail";
            if (mode == null || mode.isEmpty()) mode = "full_azan";

            // Resolve channel from mode
            if ("silent".equals(mode)) {
                channelId = CHANNEL_SILENT;
            } else if ("vibration".equals(mode)) {
                channelId = CHANNEL_VIBRATE;
            } else if (channelId == null || channelId.isEmpty()) {
                channelId = CHANNEL_ID;
            }

            boolean playedAzan = false;
            if (("full_azan".equals(mode) || "short_azan".equals(mode)) && azanPath != null && !azanPath.isEmpty()) {
                File f = new File(azanPath);
                if (f.exists() && f.length() > 4096L) {
                    playOfflineAzanIfPresent(context, azanPath, "short_azan".equals(mode));
                    playedAzan = true;
                }
            }

            String dateStamp = formatTimestamp(nowMs);
            String richBody = dateStamp.isEmpty() ? body : (dateStamp + "\n" + body);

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

            Bitmap largeIcon = null;
            try {
                largeIcon = BitmapFactory.decodeResource(context.getResources(), R.mipmap.ic_launcher);
            } catch (Throwable ignored) {
            }

            NotificationCompat.Builder builder = new NotificationCompat.Builder(context, channelId)
                    .setSmallIcon(R.drawable.ic_stat_qalbe_salim)
                    .setColor(0xFF0B63CE)
                    .setContentTitle(title)
                    .setContentText(body)
                    .setSubText(dateStamp)
                    .setWhen(nowMs)
                    .setShowWhen(true)
                    .setContentIntent(pi)
                    .setAutoCancel(true)
                    .setPriority("silent".equals(mode) ? NotificationCompat.PRIORITY_LOW : NotificationCompat.PRIORITY_HIGH)
                    .setCategory(NotificationCompat.CATEGORY_REMINDER)
                    .setStyle(new NotificationCompat.BigTextStyle().bigText(richBody));

            if ("silent".equals(mode)) {
                builder.setSilent(true);
            }
            if (playedAzan) {
                Intent stopI = new Intent(context, QalbeReminderReceiver.class);
                stopI.setAction(ACTION_STOP_AZAN);
                PendingIntent stopPi = PendingIntent.getBroadcast(context, id + 20000, stopI, flags);
                builder.addAction(android.R.drawable.ic_media_pause, "Stop Adhan", stopPi);
                builder.setDeleteIntent(stopPi);
            }
            if (largeIcon != null) {
                builder.setLargeIcon(largeIcon);
            }
            nm.notify(id, builder.build());
        } catch (Throwable ignored) {
        }
    }
}
