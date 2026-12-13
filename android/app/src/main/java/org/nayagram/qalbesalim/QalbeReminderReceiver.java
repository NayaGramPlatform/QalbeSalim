package org.nayagram.qalbesalim;

import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.os.Build;

import androidx.core.app.NotificationCompat;

import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.Locale;

/**
 * Qalbe Salim — Branded Notification Receiver
 * Displays custom monochrome vector icon (Crescent + Star + Open Quran) tinted #0E9F6E,
 * color large app icon, formatted Date & Time, and deep-links to ReminderDetailScreen on tap.
 */
public final class QalbeReminderReceiver extends BroadcastReceiver {
    public static final String CHANNEL_ID = "qalbe_salim_namaz_channel";
    public static final String EXTRA_ID = "reminder_id";
    public static final String EXTRA_TITLE = "reminder_title";
    public static final String EXTRA_BODY = "reminder_body";
    public static final String EXTRA_TIME_MS = "reminder_time_ms";
    public static final String EXTRA_ROUTE = "reminder_route";

    public static String formatTimestamp(long timeMs) {
        try {
            SimpleDateFormat sdf = new SimpleDateFormat("dd MMM yyyy · hh:mm a", Locale.getDefault());
            return sdf.format(new Date(timeMs));
        } catch (Throwable ignored) {
            return "";
        }
    }

    @Override
    public void onReceive(Context context, Intent intent) {
        if (context == null || intent == null) {
            return;
        }
        try {
            NotificationManager nm = (NotificationManager) context.getSystemService(Context.NOTIFICATION_SERVICE);
            if (nm == null) {
                return;
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                NotificationChannel ch = new NotificationChannel(
                        CHANNEL_ID,
                        "Qalbe Salim Namaz & Zikr Reminders",
                        NotificationManager.IMPORTANCE_HIGH
                );
                ch.setDescription("100% offline daily prayer, zikr and Jumuah reminders");
                ch.enableVibration(true);
                nm.createNotificationChannel(ch);
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N && !nm.areNotificationsEnabled()) {
                return;
            }

            int id = intent.getIntExtra(EXTRA_ID, 2001);
            String title = intent.getStringExtra(EXTRA_TITLE);
            String body = intent.getStringExtra(EXTRA_BODY);
            String route = intent.getStringExtra(EXTRA_ROUTE);
            long nowMs = System.currentTimeMillis();

            if (title == null || title.isEmpty()) {
                title = "Qalbe Salim · Prayer & Zikr Reminder";
            }
            if (body == null || body.isEmpty()) {
                body = "Keep your heart peaceful with Salah and remembrance of Allah.";
            }
            if (route == null || route.isEmpty()) {
                route = "reminder_detail";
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

            NotificationCompat.Builder builder = new NotificationCompat.Builder(context, CHANNEL_ID)
                    .setSmallIcon(R.drawable.ic_stat_qalbe_salim)
                    .setColor(0xFF0E9F6E)
                    .setContentTitle(title)
                    .setContentText(body)
                    .setSubText(dateStamp)
                    .setWhen(nowMs)
                    .setShowWhen(true)
                    .setContentIntent(pi)
                    .setAutoCancel(true)
                    .setPriority(NotificationCompat.PRIORITY_HIGH)
                    .setCategory(NotificationCompat.CATEGORY_REMINDER)
                    .setStyle(new NotificationCompat.BigTextStyle().bigText(richBody));

            if (largeIcon != null) {
                builder.setLargeIcon(largeIcon);
            }

            nm.notify(id, builder.build());
        } catch (Throwable ignored) {
        }
    }
}
