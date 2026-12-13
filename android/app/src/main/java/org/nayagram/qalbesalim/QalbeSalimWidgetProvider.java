package org.nayagram.qalbesalim;

import android.app.PendingIntent;
import android.appwidget.AppWidgetManager;
import android.appwidget.AppWidgetProvider;
import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.os.Build;
import android.widget.RemoteViews;

/**
 * Qalbe Salim — Android Home Screen Prayer Times & Hijri Widget (4x2 Resizable)
 * Syncs live localized prayer schedule, next prayer highlight & Hijri date directly from Flutter.
 */
public final class QalbeSalimWidgetProvider extends AppWidgetProvider {

    public static final String PREFS_NAME = "qalbe_widget_prefs";

    @Override
    public void onUpdate(Context context, AppWidgetManager appWidgetManager, int[] appWidgetIds) {
        if (context == null || appWidgetManager == null || appWidgetIds == null) return;
        for (int widgetId : appWidgetIds) {
            updateSingleWidget(context, appWidgetManager, widgetId);
        }
    }

    public static void updateAllWidgets(Context context) {
        if (context == null) return;
        try {
            AppWidgetManager mgr = AppWidgetManager.getInstance(context);
            ComponentName cn = new ComponentName(context, QalbeSalimWidgetProvider.class);
            int[] ids = mgr.getAppWidgetIds(cn);
            if (ids != null && ids.length > 0) {
                for (int id : ids) {
                    updateSingleWidget(context, mgr, id);
                }
            }
            QalbeNextPrayerWidgetProvider.updateAll(context);
            QalbeDailyAyatWidgetProvider.updateAll(context);
            QalbeQuickIbadahWidgetProvider.updateAll(context);
        } catch (Throwable ignored) {
        }
    }

    public static void saveWidgetData(
            Context context,
            String brandTitle,
            String cityAndHijri,
            String nextLabel,
            String nextPrayerName,
            String nextPrayerTime,
            String fajrLabel, String fajrTime,
            String dhuhrLabel, String dhuhrTime,
            String asrLabel, String asrTime,
            String maghribLabel, String maghribTime,
            String ishaLabel, String ishaTime
    ) {
        if (context == null) return;
        try {
            SharedPreferences sp = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE);
            sp.edit()
                    .putString("brand", nonEmpty(brandTitle, "Qalbe Salim"))
                    .putString("subtitle", nonEmpty(cityAndHijri, "Dhaka · Islamic Calendar"))
                    .putString("next_label", nonEmpty(nextLabel, "Next Prayer"))
                    .putString("next_name", nonEmpty(nextPrayerName, "Fajr"))
                    .putString("next_time", nonEmpty(nextPrayerTime, "--:--"))
                    .putString("fajr_l", nonEmpty(fajrLabel, "Fajr"))
                    .putString("fajr_t", nonEmpty(fajrTime, "--:--"))
                    .putString("dhuhr_l", nonEmpty(dhuhrLabel, "Dhuhr"))
                    .putString("dhuhr_t", nonEmpty(dhuhrTime, "--:--"))
                    .putString("asr_l", nonEmpty(asrLabel, "Asr"))
                    .putString("asr_t", nonEmpty(asrTime, "--:--"))
                    .putString("maghrib_l", nonEmpty(maghribLabel, "Maghrib"))
                    .putString("maghrib_t", nonEmpty(maghribTime, "--:--"))
                    .putString("isha_l", nonEmpty(ishaLabel, "Isha"))
                    .putString("isha_t", nonEmpty(ishaTime, "--:--"))
                    .apply();
            updateAllWidgets(context);
        } catch (Throwable ignored) {
        }
    }

    public static boolean requestPinWidget(Context context) {
        return requestPinWidget(context, "full_prayer");
    }

    public static boolean requestPinWidget(Context context, String widgetType) {
        if (context == null) return false;
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                AppWidgetManager mgr = AppWidgetManager.getInstance(context);
                if (mgr != null && mgr.isRequestPinAppWidgetSupported()) {
                    Class<?> cls = QalbeSalimWidgetProvider.class;
                    if ("compact_prayer".equals(widgetType)) cls = QalbeNextPrayerWidgetProvider.class;
                    else if ("daily_ayat".equals(widgetType)) cls = QalbeDailyAyatWidgetProvider.class;
                    else if ("quick_ibadah".equals(widgetType)) cls = QalbeQuickIbadahWidgetProvider.class;
                    ComponentName provider = new ComponentName(context, cls);
                    return mgr.requestPinAppWidget(provider, null, null);
                }
            }
        } catch (Throwable ignored) {
        }
        return false;
    }

    private static void updateSingleWidget(Context context, AppWidgetManager mgr, int widgetId) {
        try {
            SharedPreferences sp = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE);
            RemoteViews rv = new RemoteViews(context.getPackageName(), R.layout.qalbe_salim_widget);

            rv.setTextViewText(R.id.widget_brand, sp.getString("brand", "Qalbe Salim"));
            rv.setTextViewText(R.id.widget_subtitle, sp.getString("subtitle", "Peaceful Heart · Prayer Times"));
            rv.setTextViewText(R.id.widget_next_label, sp.getString("next_label", "Next Prayer"));
            rv.setTextViewText(R.id.widget_next_name, sp.getString("next_name", "Fajr"));
            rv.setTextViewText(R.id.widget_next_time, sp.getString("next_time", "--:--"));

            rv.setTextViewText(R.id.w_fajr_l, sp.getString("fajr_l", "Fajr"));
            rv.setTextViewText(R.id.w_fajr_t, sp.getString("fajr_t", "--:--"));
            rv.setTextViewText(R.id.w_dhuhr_l, sp.getString("dhuhr_l", "Dhuhr"));
            rv.setTextViewText(R.id.w_dhuhr_t, sp.getString("dhuhr_t", "--:--"));
            rv.setTextViewText(R.id.w_asr_l, sp.getString("asr_l", "Asr"));
            rv.setTextViewText(R.id.w_asr_t, sp.getString("asr_t", "--:--"));
            rv.setTextViewText(R.id.w_maghrib_l, sp.getString("maghrib_l", "Maghrib"));
            rv.setTextViewText(R.id.w_maghrib_t, sp.getString("maghrib_t", "--:--"));
            rv.setTextViewText(R.id.w_isha_l, sp.getString("isha_l", "Isha"));
            rv.setTextViewText(R.id.w_isha_t, sp.getString("isha_t", "--:--"));

            Intent launch = new Intent(context, MainActivity.class);
            launch.setFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP);
            int flags = PendingIntent.FLAG_UPDATE_CURRENT;
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                flags |= PendingIntent.FLAG_IMMUTABLE;
            }
            PendingIntent pi = PendingIntent.getActivity(context, 7701, launch, flags);
            rv.setOnClickPendingIntent(R.id.widget_root, pi);

            mgr.updateAppWidget(widgetId, rv);
        } catch (Throwable ignored) {
        }
    }

    private static String nonEmpty(String s, String def) {
        return (s != null && !s.trim().isEmpty()) ? s.trim() : def;
    }
}
