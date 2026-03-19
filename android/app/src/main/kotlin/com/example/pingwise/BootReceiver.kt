package com.example.pingwise

import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.service.notification.NotificationListenerService
import android.util.Log
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import java.util.concurrent.TimeUnit

/**
 * Fires when the device boots (or quick-boots on Xiaomi/HyperOS).
 *
 * Two jobs on receipt:
 *  1. Ask Android to rebind [NotificationListener] (if Notification Access was
 *     granted before the reboot, Android should rebind automatically — but this
 *     nudge helps on MIUI/HyperOS where it is sometimes delayed).
 *  2. Re-enqueue the periodic [NotificationRestartWorker] via WorkManager so the
 *     service continues to be monitored every 15 minutes.
 *
 * Registered in AndroidManifest.xml for:
 *   - android.intent.action.BOOT_COMPLETED
 *   - android.intent.action.QUICKBOOT_POWERON   (Xiaomi)
 *   - com.htc.intent.action.QUICKBOOT_POWERON   (HTC / some Samsung)
 */
class BootReceiver : BroadcastReceiver() {

    companion object {
        private const val TAG = "PINGWISE_Boot"
    }

    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.action ?: return
        Log.d(TAG, "onReceive: $action — scheduling listener rebind")

        // 1. Request Android to rebind the NotificationListenerService
        try {
            val component = ComponentName(context, NotificationListener::class.java)
            NotificationListenerService.requestRebind(component)
            Log.d(TAG, "requestRebind sent for NotificationListener")
        } catch (e: Exception) {
            Log.w(TAG, "requestRebind failed: ${e.message}")
        }

        // 2. Re-enqueue the periodic restart worker
        try {
            val request = PeriodicWorkRequestBuilder<NotificationRestartWorker>(
                15, TimeUnit.MINUTES
            )
                .addTag(PingwiseApplication.RESTART_WORK_TAG)
                .build()

            WorkManager.getInstance(context).enqueueUniquePeriodicWork(
                PingwiseApplication.RESTART_WORK_TAG,
                ExistingPeriodicWorkPolicy.KEEP,
                request
            )
            Log.d(TAG, "WorkManager restart job re-enqueued after boot")
        } catch (e: Exception) {
            Log.e(TAG, "WorkManager enqueue failed: ${e.message}")
        }
    }
}
