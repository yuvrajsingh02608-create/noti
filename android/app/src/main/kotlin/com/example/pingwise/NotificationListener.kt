package com.example.pingwise

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import android.util.Log
import io.flutter.plugin.common.MethodChannel
import java.util.LinkedList

/**
 * Native NotificationListenerService for PINGWISE.
 *
 * Supports Android 5.0 (API 21) through Android 14 (API 34) with
 * appropriate version-gated code paths.
 *
 * ─── API LEVEL NOTES ────────────────────────────────────────────────────────
 * API 21-25 : Basic notification extras (title, text, bigText)
 * API 26+   : Notification channels — extract channelId for richer data
 * API 24+   : MessagingStyle — extract individual chat messages
 * API 29+   : Bubble metadata and conversation flags available
 * API 31+   : Trampoline restrictions — we never use trampolines, so fine
 * API 33+   : POST_NOTIFICATIONS runtime permission (handled in MainActivity)
 *
 * ─── MANUFACTURER NOTES ─────────────────────────────────────────────────────
 * MIUI/HyperOS : AutoStart + Battery "No restrictions" required (Settings)
 *                requestRebind() on onDestroy nudges the OS to reconnect quickly
 * Samsung      : Keep app in "Unmonitored" sleeping apps list
 * Oppo/Realme  : Enable "Allow auto-launch" in ColorOS security center
 * OnePlus      : Disable "Battery optimization" for PINGWISE
 */
class NotificationListener : NotificationListenerService() {

    companion object {
        private const val TAG = "PINGWISE_NLS"
        private const val FOREGROUND_NOTIF_ID = 9001
        private const val FOREGROUND_CHANNEL_ID = "pingwise_service_channel"

        /**
         * Static MethodChannel set by MainActivity when the FlutterEngine initialises.
         * We use the existing engine — no second Dart VM needed.
         *
         * When this is null (e.g. app not yet opened after boot), notifications
         * are buffered in [pendingBuffer] and flushed on [onListenerConnected].
         */
        var methodChannel: MethodChannel? = null

        /** Packages whose notifications we should silently ignore. */
        private val IGNORED_PACKAGES = setOf(
            "com.example.pingwise",
            "com.android.systemui",
            "com.android.phone",
            "android",
            "com.miui.notification",
            "com.miui.core",
            "com.miui.securitycenter",
        )

        /**
         * Buffer for notifications received before Flutter's MethodChannel is ready.
         * Holds up to MAX_BUFFER_SIZE entries; oldest entries are dropped when full.
         */
        private val pendingBuffer: LinkedList<Map<String, Any?>> = LinkedList()
        private const val MAX_BUFFER_SIZE = 30
    }

    private val mainHandler = Handler(Looper.getMainLooper())

    // ── Lifecycle ─────────────────────────────────────────────────────────────

    override fun onCreate() {
        super.onCreate()
        Log.d(TAG, "Service created (SDK ${Build.VERSION.SDK_INT})")

        // API 26+: Post a persistent (but silent) foreground notification so
        // the OS treats our process with higher priority and is less likely
        // to kill it under memory pressure.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            startForegroundCompat()
        }
    }

    override fun onDestroy() {
        super.onDestroy()
        Log.d(TAG, "Service destroyed — requesting rebind")
        // Ask Android to reconnect — critical on MIUI where battery killer terminates us
        requestRebind(
            android.content.ComponentName(this, NotificationListener::class.java)
        )
    }

    override fun onListenerConnected() {
        super.onListenerConnected()
        Log.d(TAG, "✅ onListenerConnected — now reading notifications (SDK ${Build.VERSION.SDK_INT})")
        mainHandler.post {
            methodChannel?.invokeMethod("onListenerConnected", null)
            // Flush any buffered notifications that arrived before Flutter was ready
            flushPendingBuffer()
        }
    }

    override fun onListenerDisconnected() {
        super.onListenerDisconnected()
        Log.d(TAG, "⚠️ onListenerDisconnected")
        mainHandler.post {
            methodChannel?.invokeMethod("onListenerDisconnected", null)
        }
        // Trigger rebind — Android will reconnect if Notification Access is still granted
        requestRebind(
            android.content.ComponentName(this, NotificationListener::class.java)
        )
    }

    // ── Notification handling ─────────────────────────────────────────────────

    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        if (sbn == null) return

        val pkg = sbn.packageName ?: return
        if (IGNORED_PACKAGES.contains(pkg)) return
        if (sbn.isOngoing) return  // Skip persistent/media/call notifications

        val notification: Notification = sbn.notification ?: return
        val extras: Bundle = notification.extras ?: return

        // ── Extract title & body (all API levels) ─────────────────────────────
        val title = extras.getCharSequence(Notification.EXTRA_TITLE)?.toString()

        // Try rich text variants before falling back to plain text
        var body: String? = null

        // API 24+ MessagingStyle — extract most-recent chat message
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            body = extractMessagingStyleText(extras)
        }

        // Fallback: BigText, then plain Text
        if (body.isNullOrBlank()) {
            body = extras.getCharSequence(Notification.EXTRA_BIG_TEXT)?.toString()
                ?: extras.getCharSequence(Notification.EXTRA_TEXT)?.toString()
        }

        if (body.isNullOrBlank()) return

        // ── App name ──────────────────────────────────────────────────────────
        val appName = try {
            val flags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                PackageManager.MATCH_UNINSTALLED_PACKAGES
            } else {
                @Suppress("DEPRECATION")
                PackageManager.GET_UNINSTALLED_PACKAGES
            }
            val info: ApplicationInfo = packageManager.getApplicationInfo(pkg, 0)
            packageManager.getApplicationLabel(info).toString()
        } catch (e: PackageManager.NameNotFoundException) {
            pkg
        }

        // ── Channel ID (API 26+) ──────────────────────────────────────────────
        val channelId: String? = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            notification.channelId
        } else null

        // ── Category & group key ──────────────────────────────────────────────
        val category = notification.category  // e.g. Notification.CATEGORY_MESSAGE
        val groupKey = sbn.groupKey

        // ── Timestamp ─────────────────────────────────────────────────────────
        val timestamp = notification.`when`.takeIf { it > 0 }
            ?: sbn.postTime.takeIf { it > 0 }
            ?: System.currentTimeMillis()

        Log.d(TAG, "📬 [$appName] $title: ${body.take(80)}")

        val data: Map<String, Any?> = mapOf(
            "appName"     to appName,
            "packageName" to pkg,
            "title"       to (title ?: appName),
            "body"        to body,
            "timestamp"   to timestamp,
            "channelId"   to channelId,
            "category"    to category,
            "groupKey"    to groupKey,
            "sdkInt"      to Build.VERSION.SDK_INT,
        )

        // Must invoke on main thread — Flutter MethodChannel requirement
        mainHandler.post {
            val channel = methodChannel
            if (channel != null) {
                channel.invokeMethod("onNotification", data)
            } else {
                // Flutter isn't ready yet — buffer the notification
                Log.w(TAG, "MethodChannel null — buffering notification from $pkg")
                bufferNotification(data)
            }
        }
    }

    override fun onNotificationRemoved(sbn: StatusBarNotification?) {
        // Not needed for current feature set; implement if you want "dismissed" tracking
        super.onNotificationRemoved(sbn)
    }

    // ── Helpers ───────────────────────────────────────────────────────────────

    /**
     * Extracts the text of the most-recent message from a [Notification.MessagingStyle]
     * notification (WhatsApp, Telegram, etc.).
     * Only available on API 24+.
     */
    private fun extractMessagingStyleText(extras: Bundle): String? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.N) return null

        // EXTRA_MESSAGES is a Parcelable[] of Message objects
        val messages = extras.getParcelableArray(Notification.EXTRA_MESSAGES) ?: return null
        if (messages.isEmpty()) return null

        // The last message is the most recent
        val lastBundle = messages.last() as? Bundle ?: return null
        val msgText = lastBundle.getCharSequence("text")?.toString()

        // Also optionally grab sender name for richer context
        val sender = lastBundle.getCharSequence("sender")?.toString()
        return if (!sender.isNullOrBlank() && !msgText.isNullOrBlank()) {
            "$sender: $msgText"
        } else {
            msgText
        }
    }

    /**
     * Buffers a notification data map for later delivery when Flutter is ready.
     * Oldest entries are evicted when the buffer exceeds [MAX_BUFFER_SIZE].
     */
    private fun bufferNotification(data: Map<String, Any?>) {
        if (pendingBuffer.size >= MAX_BUFFER_SIZE) {
            pendingBuffer.removeFirst()  // Drop oldest
        }
        pendingBuffer.addLast(data)
    }

    /**
     * Flushes all buffered notifications to Flutter via the MethodChannel.
     * Called when [onListenerConnected] fires and the channel is available.
     */
    private fun flushPendingBuffer() {
        val channel = methodChannel ?: return
        val count = pendingBuffer.size
        if (count == 0) return
        Log.d(TAG, "Flushing $count buffered notifications to Flutter")
        while (pendingBuffer.isNotEmpty()) {
            val data = pendingBuffer.removeFirst()
            channel.invokeMethod("onNotification", data)
        }
    }

    /**
     * On API 26+, post ourselves as a foreground service with a silent,
     * non-intrusive notification so Android elevates our process priority.
     * This dramatically reduces the chance of the OS killing us under memory
     * pressure, especially on MIUI/HyperOS with aggressive battery management.
     */
    private fun startForegroundCompat() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return

        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

        // Create a silent notification channel
        val channel = NotificationChannel(
            FOREGROUND_CHANNEL_ID,
            "PINGWISE Service",
            NotificationManager.IMPORTANCE_MIN  // Silent, no sound/vibration
        ).apply {
            description = "Keeps PINGWISE notification listener active"
            setShowBadge(false)
            enableLights(false)
            enableVibration(false)
        }
        manager.createNotificationChannel(channel)

        // Build the foreground notification
        val launchIntent = packageManager.getLaunchIntentForPackage(packageName)
        val pendingFlags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        } else {
            PendingIntent.FLAG_UPDATE_CURRENT
        }
        val pendingIntent = PendingIntent.getActivity(this, 0, launchIntent, pendingFlags)

        val notification = Notification.Builder(this, FOREGROUND_CHANNEL_ID)
            .setContentTitle("PINGWISE")
            .setContentText("Monitoring notifications...")
            .setSmallIcon(android.R.drawable.ic_dialog_info)
            .setContentIntent(pendingIntent)
            .setOngoing(true)
            .build()

        startForeground(FOREGROUND_NOTIF_ID, notification)
    }
}
