package com.example.productive_muslim

import android.app.job.JobInfo
import android.app.job.JobParameters
import android.app.job.JobScheduler
import android.app.job.JobService
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * Tells whether Android still has the alarms this app set.
 *
 * A forced stop, which some phones do on their own to save battery, drops all
 * of them without a word, and Android has no way to ask about an alarm. But it
 * drops jobs together with alarms, and a job can be asked about. So a job for
 * next year stands guard: when it is gone, the adhan alarms are gone too.
 */
class AlarmMark(private val context: Context, messenger: BinaryMessenger) {

    private val jobs =
        context.getSystemService(Context.JOB_SCHEDULER_SERVICE) as JobScheduler

    init {
        MethodChannel(messenger, "productive_muslim/alarms")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "intact" -> result.success(jobs.getPendingJob(JOB) != null)
                    "mark" -> {
                        jobs.schedule(
                            JobInfo.Builder(JOB, ComponentName(context, AlarmMarkJob::class.java))
                                .setMinimumLatency(YEAR)
                                .build()
                        )
                        result.success(null)
                    }
                    "openSettings" -> {
                        context.startActivity(notificationSettings())
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun notificationSettings(): Intent {
        val intent = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                .putExtra(Settings.EXTRA_APP_PACKAGE, context.packageName)
        } else {
            Intent(
                Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                Uri.fromParts("package", context.packageName, null)
            )
        }
        return intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
    }

    private companion object {
        const val JOB = 1
        const val YEAR = 365L * 24 * 60 * 60 * 1000
    }
}

/** Only its place in the queue matters. */
class AlarmMarkJob : JobService() {
    override fun onStartJob(params: JobParameters?) = false
    override fun onStopJob(params: JobParameters?) = false
}
