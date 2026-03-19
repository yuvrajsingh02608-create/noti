package com.example.pingwise

import android.content.ComponentName
import android.content.Context
import android.service.notification.NotificationListenerService
import android.util.Log
import androidx.work.CoroutineWorker
import androidx.work.WorkerParameters

/**
 * Periodic WorkManager worker that attempts to rebind [NotificationListener]
 * if it has been killed by the OS.
 *
 * Runs every 15 minutes (minimum WorkManager interval). The worker is
 * scheduled by both [PingwiseApplication.onCreate] and [BootReceiver].
 *
 * Strategy:
 *  - Call [NotificationListenerService.requestRebind] — Android will reconnect
 *    the service if Notification Access is still granted for this package.
 *  - Always returns [Result.success] so WorkManager keeps the periodic schedule
 *    running; we never want this job to be cancelled on failure.
 */
class NotificationRestartWorker(
    appContext: Context,
    params: WorkerParameters
) : CoroutineWorker(appContext, params) {

    companion object {
        private const val TAG = "PINGWISE_RestartWorker"
    }

    override suspend fun doWork(): Result {
        Log.d(TAG, "doWork — requesting NotificationListener rebind")
        return try {
            val component = ComponentName(
                applicationContext,
                NotificationListener::class.java
            )
            NotificationListenerService.requestRebind(component)
            Log.d(TAG, "requestRebind dispatched successfully")
            Result.success()
        } catch (e: Exception) {
            // Log but still return success — we don't want WorkManager to
            // cancel the periodic job just because one attempt failed.
            Log.e(TAG, "requestRebind failed: ${e.message}")
            Result.success()
        }
    }
}
