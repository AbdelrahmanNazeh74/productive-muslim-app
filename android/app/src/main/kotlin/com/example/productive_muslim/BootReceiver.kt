package com.example.productive_muslim

import android.content.Context
import android.content.Intent
import com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver
import java.time.Instant
import java.time.LocalDateTime
import java.time.ZoneId
import org.json.JSONArray
import org.json.JSONObject

/**
 * Sets the alarms again after the phone starts, without the ones it missed.
 *
 * The notifications plugin sets every alarm it remembers. Android fires a past
 * one at once, so a phone that was off overnight would call several adhans
 * together when it starts.
 */
class BootReceiver : ScheduledNotificationBootReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        forgetMissed(context)
        super.onReceive(context, intent)
    }

    private fun forgetMissed(context: Context) {
        val store = context.getSharedPreferences(STORE, Context.MODE_PRIVATE)
        val saved = JSONArray(store.getString(STORE, null) ?: return)
        val oldest = Instant.now().minusSeconds(STILL_USEFUL)
        val kept = JSONArray()
        for (i in 0 until saved.length()) {
            val one = saved.getJSONObject(i)
            if (!timeOf(one).isBefore(oldest)) kept.put(one)
        }
        if (kept.length() < saved.length()) {
            store.edit().putString(STORE, kept.toString()).commit()
        }
    }

    private fun timeOf(notification: JSONObject): Instant =
        LocalDateTime.parse(notification.getString("scheduledDateTime"))
            .atZone(ZoneId.of(notification.getString("timeZoneName")))
            .toInstant()

    private companion object {
        /** Where flutter_local_notifications 17 keeps them, file and key. */
        const val STORE = "scheduled_notifications"

        /** In seconds. An adhan a few minutes late is still worth hearing. */
        const val STILL_USEFUL = 5 * 60L
    }
}
