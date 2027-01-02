package com.example.productive_muslim

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * Tells whether Android still has the alarms this app set.
 *
 * A forced stop, which some phones do on their own to save battery, drops all
 * of them without a word. An alarm far in the future is dropped with the rest,
 * so when it is gone, the adhan alarms are gone too.
 */
class AlarmMark(private val context: Context, messenger: BinaryMessenger) {

    init {
        MethodChannel(messenger, "productive_muslim/alarms")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "intact" -> result.success(mark(PendingIntent.FLAG_NO_CREATE) != null)
                    "mark" -> {
                        val alarms =
                            context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
                        alarms.set(
                            AlarmManager.RTC,
                            System.currentTimeMillis() + YEAR,
                            mark(PendingIntent.FLAG_UPDATE_CURRENT)!!
                        )
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    /** The widget ignores this action, so nothing happens if it ever goes off. */
    private fun mark(flag: Int): PendingIntent? = PendingIntent.getBroadcast(
        context, 1,
        Intent(context, ProductiveMuslimWidgetProvider::class.java).setAction("alarm_mark"),
        flag or PendingIntent.FLAG_IMMUTABLE
    )

    private companion object {
        const val YEAR = 365L * 24 * 60 * 60 * 1000
    }
}
