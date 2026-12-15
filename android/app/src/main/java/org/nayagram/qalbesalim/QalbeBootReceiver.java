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
 * Qalbe Salim — Exact Prayer Alarm Scheduler + Boot & Timezone Rescheduler
 * Uses AlarmManager.setAlarmClock() for prayer Adhan alarms so MIUI/HyperOS/Samsung/Pixel
 * deliver exact on-time Adhan audio even in deep Doze, and automatically reschedules daily.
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
            obj.put("channelId", channelId != null ? channelId : QalbeReminderReceiver.CHANNEL_ADHAN_ALERT);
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

    public static void scheduleExactDaily(
            Context ctx,
            int id,
            int hour,
            int minute,
            Intent intent,
            String mode,
            boolean forceTomorrow
    ) {
        if (ctx == null || intent == null) return;
        try {
            AlarmManager am = (AlarmManager) ctx.getSystemService(Context.ALARM_SERVICE);
            if (am == null) return;
            intent.putExtra(QalbeReminderReceiver.EXTRA_HOUR, hour);
            intent.putExtra(QalbeReminderReceiver.EXTRA_MINUTE, minute);

            int flags = PendingIntent.FLAG_UPDATE_CURRENT;
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                flags |= PendingIntent.FLAG_IMMUTABLE;
            }
            PendingIntent pi = PendingIntent.getBroadcast(ctx, id, intent, flags);
            am.cancel(pi);

            Calendar cal = Calendar.getInstance();
            cal.set(Calendar.HOUR_OF_DAY, Math.max(0, Math.min(23, hour)));
            cal.set(Calendar.MINUTE, Math.max(0, Math.min(59, minute)));
            cal.set(Calendar.SECOND, 0);
            cal.set(Calendar.MILLISECOND, 0);
            if (forceTomorrow || cal.getTimeInMillis() <= System.currentTimeMillis() + 5000L) {
                cal.add(Calendar.DAY_OF_YEAR, 1);
            }
            long triggerMs = cal.getTimeInMillis();

            boolean isAdhanAlarm = "full_azan".equals(mode) || "short_azan".equals(mode);
            boolean canExact = true;
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                canExact = am.canScheduleExactAlarms();
            }

            if (isAdhanAlarm && canExact && Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                try {
                    Intent showIntent = new Intent(ctx, MainActivity.class);
                    PendingIntent showPi = PendingIntent.getActivity(ctx, id + 30000, showIntent, flags);
                    am.setAlarmClock(new AlarmManager.AlarmClockInfo(triggerMs, showPi), pi);
                    return;
                } catch (SecurityException ignored) {
                }
            }
            if (canExact && Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                try {
                    am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerMs, pi);
                    return;
                } catch (SecurityException ignored) {
                }
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerMs, pi);
            } else {
                am.set(AlarmManager.RTC_WAKEUP, triggerMs, pi);
            }
        } catch (Throwable ignored) {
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
            Map<String, ?> all = sp.getAll();
            for (Object val : all.values()) {
                if (!(val instanceof String)) continue;
                try {
                    JSONObject o = new JSONObject((String) val);
                    int id = o.getInt("id");
                    int hour = o.getInt("hour");
                    int minute = o.getInt("minute");
                    String mode = o.optString("mode", "full_azan");
                    Intent i = new Intent(context, QalbeReminderReceiver.class);
                    i.putExtra(QalbeReminderReceiver.EXTRA_ID, id);
                    i.putExtra(QalbeReminderReceiver.EXTRA_TITLE, o.optString("title", ""));
                    i.putExtra(QalbeReminderReceiver.EXTRA_BODY, o.optString("body", ""));
                    i.putExtra(QalbeReminderReceiver.EXTRA_ROUTE, o.optString("route", "reminder_detail"));
                    i.putExtra(QalbeReminderReceiver.EXTRA_AZAN_PATH, o.optString("azanPath", ""));
                    i.putExtra(QalbeReminderReceiver.EXTRA_CHANNEL, o.optString("channelId", QalbeReminderReceiver.CHANNEL_ADHAN_ALERT));
                    i.putExtra(QalbeReminderReceiver.EXTRA_MODE, mode);
                    i.putExtra(QalbeReminderReceiver.EXTRA_DAY_OF_WEEK, o.optInt("dayOfWeek", 0));
                    scheduleExactDaily(context, id, hour, minute, i, mode, false);
                } catch (Throwable ignored) {
                }
            }
            QalbeSalimWidgetProvider.updateAllWidgets(context);
        } catch (Throwable ignored) {
        }
    }
}
