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

public final class QalbeDailyAyatWidgetProvider extends AppWidgetProvider {
    @Override
    public void onUpdate(Context context, AppWidgetManager mgr, int[] ids) {
        if (context == null || mgr == null || ids == null) return;
        for (int id : ids) updateSingle(context, mgr, id);
    }

    public static void updateAll(Context context) {
        if (context == null) return;
        try {
            AppWidgetManager mgr = AppWidgetManager.getInstance(context);
            int[] ids = mgr.getAppWidgetIds(new ComponentName(context, QalbeDailyAyatWidgetProvider.class));
            if (ids != null) for (int id : ids) updateSingle(context, mgr, id);
        } catch (Throwable ignored) {}
    }

    private static void updateSingle(Context context, AppWidgetManager mgr, int widgetId) {
        try {
            SharedPreferences sp = context.getSharedPreferences(QalbeSalimWidgetProvider.PREFS_NAME, Context.MODE_PRIVATE);
            RemoteViews rv = new RemoteViews(context.getPackageName(), R.layout.qalbe_daily_ayat_widget);
            rv.setTextViewText(R.id.wa_badge, sp.getString("ayat_badge", "Qalbe Salim · Daily Ayat"));
            rv.setTextViewText(R.id.wa_ref, sp.getString("ayat_ref", "Ar-Ra'd 13:28"));
            rv.setTextViewText(R.id.wa_arabic, sp.getString("ayat_ar", "أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ"));
            rv.setTextViewText(R.id.wa_meaning, sp.getString("ayat_meaning", "Verily, in the remembrance of Allah do hearts find rest."));
            Intent launch = new Intent(context, MainActivity.class);
            launch.setFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP);
            int flags = PendingIntent.FLAG_UPDATE_CURRENT | (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M ? PendingIntent.FLAG_IMMUTABLE : 0);
            rv.setOnClickPendingIntent(R.id.widget_ayat_root, PendingIntent.getActivity(context, 7703, launch, flags));
            mgr.updateAppWidget(widgetId, rv);
        } catch (Throwable ignored) {}
    }
}
