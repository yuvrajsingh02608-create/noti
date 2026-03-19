package com.example.pingwise

import android.app.Application
import android.util.Log
import androidx.work.Configuration
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import java.util.concurrent.TimeUnit

/**
 * Custom Application class for PINGWISE.
 *
 * Responsibilities:
 * 1. Initialize WorkManager with a manual configuration (prevents duplicate-init
 *    crash when both app and auto-init provider try to initialise WorkManager).
 * 2. Schedule the periodic [NotificationRestartWorker] so the NotificationListenerService
 *    is re-bound every 15 minutes even if the OS killed it.
 */
class PingwiseApplication : Application(), Configuration.Provider {

    companion object {
        private const val TAG = "PingwiseApp"
        const val RESTART_WORK_TAG = "pingwise_restart_worker"
    }

    override val workManagerConfiguration: Configuration
        get() = Configuration.Builder()
            .setMinimumLoggingLevel(Log.DEBUG)
            .build()

    override fun onCreate() {
        super.onCreate()
        Log.d(TAG, "Application onCreate — scheduling restart worker")
        scheduleRestartWorker()
    }

    /**
     * Enqueues a [PeriodicWorkRequest] that rebinds the NotificationListenerService
     * every 15 minutes (the minimum interval allowed by WorkManager).
     *
     * [ExistingPeriodicWorkPolicy.KEEP] means if the work is already scheduled
     * (e.g. after a reboot that already triggered [BootReceiver]), we don't add
     * a duplicate.
     */
    fun scheduleRestartWorker() {
        val request = PeriodicWorkRequestBuilder<NotificationRestartWorker>(
            15, TimeUnit.MINUTES
        )
            .addTag(RESTART_WORK_TAG)
            .build()

        WorkManager.getInstance(this).enqueueUniquePeriodicWork(
            RESTART_WORK_TAG,
            ExistingPeriodicWorkPolicy.KEEP,
            request
        )
        Log.d(TAG, "Restart worker enqueued (KEEP policy)")
    }
}
