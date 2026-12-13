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

public final class QalbeNextPrayerWidgetProvider extends AppWidgetProvider {
    @Override
    public void onUpdate(Context context, AppWidgetManager mgr, int[] ids) {
        if (context == null || mgr == null || ids == null) return;
        for (int id : ids) updateSingle(context, mgr, id);
    }

    public static void updateAll(Context context) {
        if (context == null) return;
        try {
            AppWidgetManager mgr = AppWidgetManager.getInstance(context);
            int[] ids = mgr.getAppWidgetIds(new ComponentName(context, QalbeNextPrayerWidgetProvider.class));
            if (ids != null) for (int id : ids) updateSingle(context, mgr, id);
        } catch (Throwable ignored) {}
    }

    private static void updateSingle(Context context, AppWidgetManager mgr, int widgetId) {
        try {
            SharedPreferences sp = context.getSharedPreferences(QalbeSalimWidgetProvider.PREFS_NAME, Context.MODE_PRIVATE);
            RemoteViews rv = new RemoteViews(context.getPackageName(), R.layout.qalbe_next_prayer_widget);
            rv.setTextViewText(R.id.wc_label, sp.getString("next_label", "Next Prayer"));
            rv.setTextViewText(R.id.wc_name, sp.getString("next_name", "Fajr"));
            rv.setTextViewText(R.id.wc_city, sp.getString("subtitle", "Qalbe Salim"));
            rv.setTextViewText(R.id.wc_time, sp.getString("next_time", "--:--"));
            Intent launch = new Intent(context, MainActivity.class);
            launch.setFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP);
            int flags = PendingIntent.FLAG_UPDATE_CURRENT | (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M ? PendingIntent.FLAG_IMMUTABLE : 0);
            rv.setOnClickPendingIntent(R.id.widget_compact_root, PendingIntent.getActivity(context, 7702, launch, flags));
            mgr.updateAppWidget(widgetId, rv);
        } catch (Throwable ignored) {}
    }
}
