package com.example.productive_muslim

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import com.abdelrahmannazeh.betweenprayers.R
import es.antonborri.home_widget.HomeWidgetPlugin
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import org.json.JSONObject

/** Shows the next prayer from the list the app saved, also while it is closed. */
class ProductiveMuslimWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        val next = nextPrayer(context)
        val views = RemoteViews(context.packageName, R.layout.productive_muslim_widget)
        views.setTextViewText(
            R.id.tv_next_prayer_name, next?.name ?: context.getString(R.string.app_name)
        )
        // Past the saved days, opening the app is what brings the times back.
        views.setTextViewText(R.id.tv_next_prayer_time, next?.time ?: "—")
        views.setOnClickPendingIntent(
            R.id.widget_root,
            PendingIntent.getActivity(
                context, 0, Intent(context, MainActivity::class.java),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
        )
        appWidgetManager.updateAppWidget(appWidgetIds, views)
        if (next != null && appWidgetIds.isNotEmpty()) {
            redrawAt(context, appWidgetIds, next.at)
        }
    }

    private class Next(val name: String, val time: String, val at: Long)

    private fun nextPrayer(context: Context): Next? = runCatching {
        val saved = JSONObject(HomeWidgetPlugin.getData(context).getString("upcoming", null)!!)
        val prayers = saved.getJSONArray("prayers")
        val now = System.currentTimeMillis()
        val next = (0 until prayers.length())
            .map { prayers.getJSONObject(it) }
            .firstOrNull { it.getLong("at") > now } ?: return null
        val at = next.getLong("at")
        val locale =
            if (saved.getString("language") == "ar") Locale.forLanguageTag("ar-EG-u-nu-arab")
            else Locale.ENGLISH
        val pattern = if (saved.getBoolean("use24Hour")) "HH:mm" else "h:mm a"
        Next(next.getString("name"), SimpleDateFormat(pattern, locale).format(Date(at)), at)
    }.getOrNull()

    /** When this prayer comes in, the widget moves on to the one after it. */
    private fun redrawAt(context: Context, ids: IntArray, time: Long) {
        val intent = Intent(context, ProductiveMuslimWidgetProvider::class.java)
            .setAction(AppWidgetManager.ACTION_APPWIDGET_UPDATE)
            .putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
        val alarms = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        alarms.set(
            AlarmManager.RTC, time + 1000,
            PendingIntent.getBroadcast(
                context, 2, intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
        )
    }
}
