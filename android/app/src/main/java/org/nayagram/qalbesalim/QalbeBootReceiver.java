package org.nayagram.qalbesalim;

import android.app.AlarmManager;
import android.app.PendingIntent;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.os.Build;

import org.json.JSONObject;

import java.util.Calendar;
import java.util.Map;

/**
 * Qalbe Salim — Boot & Timezone Rescheduler
 * Restores all active user-configured prayer, Jumu'ah, Quran, Zikr & custom reminders
 * from private SharedPreferences after phone reboot, app update, or timezone change.
 */
public final class QalbeBootReceiver extends BroadcastReceiver {
    public static final String ALARM_PREFS = "qalbe_alarm_registry";

    public static void persistAlarm(
            Context ctx,
            int id,
            int hour,
            int minute,
            String title,
            String body,
            String route,
            String azanPath,
            String channelId,
            String mode,
            int dayOfWeek
    ) {
        if (ctx == null) return;
        try {
            JSONObject obj = new JSONObject();
            obj.put("id", id);
            obj.put("hour", hour);
            obj.put("minute", minute);
            obj.put("title", title != null ? title : "");
            obj.put("body", body != null ? body : "");
            obj.put("route", route != null ? route : "reminder_detail");
            obj.put("azanPath", azanPath != null ? azanPath : "");
            obj.put("channelId", channelId != null ? channelId : QalbeReminderReceiver.CHANNEL_ID);
            obj.put("mode", mode != null ? mode : "full_azan");
            obj.put("dayOfWeek", dayOfWeek);
            SharedPreferences sp = ctx.getSharedPreferences(ALARM_PREFS, Context.MODE_PRIVATE);
            sp.edit().putString("alarm_" + id, obj.toString()).apply();
        } catch (Throwable ignored) {
        }
    }

    public static void removePersistedAlarm(Context ctx, int id) {
        if (ctx == null) return;
        try {
            SharedPreferences sp = ctx.getSharedPreferences(ALARM_PREFS, Context.MODE_PRIVATE);
            sp.edit().remove("alarm_" + id).apply();
        } catch (Throwable ignored) {
        }
    }

    public static int getPersistedAlarmCount(Context ctx) {
        if (ctx == null) return 0;
        try {
            SharedPreferences sp = ctx.getSharedPreferences(ALARM_PREFS, Context.MODE_PRIVATE);
            return sp.getAll().size();
        } catch (Throwable ignored) {
            return 0;
        }
    }

    @Override
    public void onReceive(Context context, Intent intent) {
        if (context == null || intent == null) return;
        String action = intent.getAction();
        if (!Intent.ACTION_BOOT_COMPLETED.equals(action)
                && !Intent.ACTION_MY_PACKAGE_REPLACED.equals(action)
                && !Intent.ACTION_TIMEZONE_CHANGED.equals(action)) {
            return;
        }
        try {
            SharedPreferences sp = context.getSharedPreferences(ALARM_PREFS, Context.MODE_PRIVATE);
            AlarmManager am = (AlarmManager) context.getSystemService(Context.ALARM_SERVICE);
            if (am == null) return;
            Map<String, ?> all = sp.getAll();
            for (Object val : all.values()) {
                if (!(val instanceof String)) continue;
                try {
                    JSONObject o = new JSONObject((String) val);
                    int id = o.getInt("id");
                    int hour = o.getInt("hour");
                    int minute = o.getInt("minute");
                    Intent i = new Intent(context, QalbeReminderReceiver.class);
                    i.putExtra(QalbeReminderReceiver.EXTRA_ID, id);
                    i.putExtra(QalbeReminderReceiver.EXTRA_TITLE, o.optString("title", ""));
                    i.putExtra(QalbeReminderReceiver.EXTRA_BODY, o.optString("body", ""));
                    i.putExtra(QalbeReminderReceiver.EXTRA_ROUTE, o.optString("route", "reminder_detail"));
                    i.putExtra(QalbeReminderReceiver.EXTRA_AZAN_PATH, o.optString("azanPath", ""));
                    i.putExtra(QalbeReminderReceiver.EXTRA_CHANNEL, o.optString("channelId", QalbeReminderReceiver.CHANNEL_ID));
                    i.putExtra(QalbeReminderReceiver.EXTRA_MODE, o.optString("mode", "full_azan"));
                    i.putExtra(QalbeReminderReceiver.EXTRA_DAY_OF_WEEK, o.optInt("dayOfWeek", 0));

                    int flags = PendingIntent.FLAG_UPDATE_CURRENT;
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                        flags |= PendingIntent.FLAG_IMMUTABLE;
                    }
                    PendingIntent pi = PendingIntent.getBroadcast(context, id, i, flags);
                    am.cancel(pi);

                    Calendar cal = Calendar.getInstance();
                    cal.set(Calendar.HOUR_OF_DAY, Math.max(0, Math.min(23, hour)));
                    cal.set(Calendar.MINUTE, Math.max(0, Math.min(59, minute)));
                    cal.set(Calendar.SECOND, 0);
                    cal.set(Calendar.MILLISECOND, 0);
                    if (cal.getTimeInMillis() <= System.currentTimeMillis() + 5000L) {
                        cal.add(Calendar.DAY_OF_YEAR, 1);
                    }
                    am.setInexactRepeating(AlarmManager.RTC_WAKEUP, cal.getTimeInMillis(), AlarmManager.INTERVAL_DAY, pi);
                } catch (Throwable ignored) {
                }
            }
            QalbeSalimWidgetProvider.updateAllWidgets(context);
        } catch (Throwable ignored) {
        }
    }
}
