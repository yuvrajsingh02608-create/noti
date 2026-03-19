package com.example.pingwise

import android.Manifest
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import android.util.Log
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * MainActivity for PINGWISE.
 *
 * Exposes a MethodChannel ("com.pingwise/notifications") to Flutter for:
 * - Notification Access permission check and navigation
 * - POST_NOTIFICATIONS runtime permission (Android 13+, API 33+)
 * - Battery optimization check and whitelist request
 * - OEM-specific autostart/sleeping-app settings:
 *     MIUI / HyperOS  (Xiaomi / Redmi)
 *     OneUI           (Samsung)
 *     ColorOS         (Oppo / Realme)
 *     OxygenOS        (OnePlus)
 * - Device/manufacturer info for Flutter to adapt its UI
 */
class MainActivity : FlutterActivity() {

    companion object {
        const val CHANNEL = "com.pingwise/notifications"
        private const val TAG = "PINGWISE_Main"
        private const val REQUEST_POST_NOTIF = 1001
    }

    // Pending result for async POST_NOTIFICATIONS permission request
    private var postNotifResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val channel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL
        )

        // Share this channel with the NotificationListener service so it can
        // invoke methods on Flutter without needing a second Dart isolate.
        NotificationListener.methodChannel = channel

        channel.setMethodCallHandler { call, result ->
            when (call.method) {

                // ── Core permission checks ────────────────────────────────────
                "isNotificationPermissionGranted" ->
                    result.success(isNotificationServiceEnabled())

                "openNotificationSettings" -> {
                    try {
                        startActivity(
                            Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS)
                                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        )
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("SETTINGS_ERROR", e.message, null)
                    }
                }

                "getListenerStatus" ->
                    result.success(
                        mapOf(
                            "granted"      to isNotificationServiceEnabled(),
                            "packageName"  to packageName,
                            "serviceClass" to "$packageName.NotificationListener",
                            "sdkInt"       to Build.VERSION.SDK_INT,
                        )
                    )

                // ── Android 13+ POST_NOTIFICATIONS ────────────────────────────
                "requestPostNotificationsPermission" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                        val granted = ContextCompat.checkSelfPermission(
                            this, Manifest.permission.POST_NOTIFICATIONS
                        ) == PackageManager.PERMISSION_GRANTED

                        if (granted) {
                            result.success(true)
                        } else {
                            postNotifResult = result
                            ActivityCompat.requestPermissions(
                                this,
                                arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                                REQUEST_POST_NOTIF
                            )
                            // result will be returned in onRequestPermissionsResult
                        }
                    } else {
                        // Below API 33 — permission not needed, treat as granted
                        result.success(true)
                    }
                }

                "isPostNotificationsGranted" -> {
                    val granted = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                        ContextCompat.checkSelfPermission(
                            this, Manifest.permission.POST_NOTIFICATIONS
                        ) == PackageManager.PERMISSION_GRANTED
                    } else {
                        true // Not required below API 33
                    }
                    result.success(granted)
                }

                // ── Battery optimization ──────────────────────────────────────
                "isIgnoringBatteryOptimizations" -> {
                    val pm = getSystemService(Context.POWER_SERVICE) as PowerManager
                    result.success(pm.isIgnoringBatteryOptimizations(packageName))
                }

                "requestIgnoreBatteryOptimizations" -> {
                    try {
                        val intent = Intent(
                            Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS,
                            Uri.parse("package:$packageName")
                        ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        startActivity(intent)
                        result.success(true)
                    } catch (e: Exception) {
                        // Fallback: open generic battery optimization settings
                        try {
                            startActivity(
                                Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS)
                                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            )
                            result.success(true)
                        } catch (e2: Exception) {
                            result.error("BATTERY_ERROR", e2.message, null)
                        }
                    }
                }

                "openBatteryOptimizationSettings" -> {
                    try {
                        startActivity(
                            Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS)
                                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        )
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("BATTERY_SETTINGS_ERROR", e.message, null)
                    }
                }

                // ── Manufacturer detection ────────────────────────────────────
                "getManufacturerInfo" -> {
                    result.success(getManufacturerInfo())
                }

                "isMiuiDevice" ->
                    result.success(isMiuiDevice())

                // ── OEM-specific autostart/battery settings ───────────────────
                // MIUI / HyperOS (Xiaomi / Redmi)
                "openMiuiAutoStart" -> {
                    val opened = tryOpenMiuiAutoStart()
                    if (opened) result.success(true)
                    else result.error("AUTOSTART_NOT_FOUND", "AutoStart not available", null)
                }

                "openMiuiBatterySaver" -> {
                    val opened = tryOpenMiuiBatterySaver()
                    if (opened) result.success(true)
                    else result.error("BATTERY_ERROR", "Battery settings not available", null)
                }

                // Samsung OneUI
                "openSamsungSleepingApps" -> {
                    val opened = tryOpenSamsungSleepingApps()
                    if (opened) result.success(true)
                    else result.error("SAMSUNG_NOT_FOUND", "Samsung settings not available", null)
                }

                // Oppo / Realme (ColorOS)
                "openOppoAutoStart" -> {
                    val opened = tryOpenOppoAutoStart()
                    if (opened) result.success(true)
                    else result.error("OPPO_NOT_FOUND", "Oppo/ColorOS settings not available", null)
                }

                // OnePlus (OxygenOS)
                "openOnePlusAutoStart" -> {
                    val opened = tryOpenOnePlusAutoStart()
                    if (opened) result.success(true)
                    else result.error("ONEPLUS_NOT_FOUND", "OnePlus settings not available", null)
                }

                // Generic fallback battery settings
                "openGenericBatterySettings" -> {
                    try {
                        startActivity(
                            Intent(Settings.ACTION_BATTERY_SAVER_SETTINGS)
                                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        )
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("SETTINGS_ERROR", e.message, null)
                    }
                }

                else -> result.notImplemented()
            }
        }
    }

    // ── Notification Access check ─────────────────────────────────────────────

    /**
     * Checks Notification Access using Settings.Secure.
     * Works on all OEMs including MIUI/HyperOS and Samsung.
     */
    private fun isNotificationServiceEnabled(): Boolean {
        val flat = Settings.Secure.getString(
            contentResolver,
            "enabled_notification_listeners"
        ) ?: return false
        return flat.split(":").any { name ->
            ComponentName.unflattenFromString(name)?.packageName == packageName
        }
    }

    // ── POST_NOTIFICATIONS result ─────────────────────────────────────────────

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == REQUEST_POST_NOTIF) {
            val granted = grantResults.isNotEmpty() &&
                    grantResults[0] == PackageManager.PERMISSION_GRANTED
            Log.d(TAG, "POST_NOTIFICATIONS result: granted=$granted")
            postNotifResult?.success(granted)
            postNotifResult = null
        }
    }

    // ── Manufacturer detection ────────────────────────────────────────────────

    private fun getManufacturerInfo(): Map<String, Any> {
        val brand = Build.BRAND.lowercase()
        val manufacturer = Build.MANUFACTURER.lowercase()
        val model = Build.MODEL
        return mapOf(
            "brand"        to Build.BRAND,
            "manufacturer" to Build.MANUFACTURER,
            "model"        to model,
            "sdkInt"       to Build.VERSION.SDK_INT,
            "miui"         to isMiuiDevice(),
            "samsung"      to (brand.contains("samsung") || manufacturer.contains("samsung")),
            "oppo"         to (brand.contains("oppo") || brand.contains("realme") ||
                               manufacturer.contains("oppo")),
            "oneplus"      to (brand.contains("oneplus") || manufacturer.contains("oneplus")),
        )
    }

    private fun isMiuiDevice(): Boolean {
        return try {
            val prop = Runtime.getRuntime()
                .exec(arrayOf("getprop", "ro.miui.ui.version.name"))
                .inputStream.bufferedReader().readLine()
            !prop.isNullOrBlank()
        } catch (e: Exception) {
            false
        }
    }

    // ── OEM deep-links ────────────────────────────────────────────────────────

    private fun tryOpenMiuiAutoStart(): Boolean {
        val intents = listOf(
            // MIUI 12+ / HyperOS — direct to PINGWISE autostart entry
            Intent().apply {
                setClassName(
                    "com.miui.securitycenter",
                    "com.miui.permcenter.autostart.AutoStartManagementActivity"
                )
                putExtra("packageName", packageName)
            },
            // Fallback (older MIUI)
            Intent().apply {
                setClassName(
                    "com.miui.securitycenter",
                    "com.miui.permcenter.autostart.AutoStartManagementActivity"
                )
            },
        )
        return tryIntents(intents)
    }

    private fun tryOpenMiuiBatterySaver(): Boolean {
        val intents = listOf(
            Intent().apply {
                setClassName(
                    "com.miui.powerkeeper",
                    "com.miui.powerkeeper.ui.HideAppsContainerManagementActivity"
                )
                putExtra("package_name", packageName)
                putExtra("package_label", "PINGWISE")
            },
            Intent(Settings.ACTION_BATTERY_SAVER_SETTINGS),
        )
        return tryIntents(intents)
    }

    private fun tryOpenSamsungSleepingApps(): Boolean {
        // Samsung OneUI: "Sleeping apps" / "Deep sleeping apps" management
        val intents = listOf(
            Intent().apply {
                // OneUI 3.x
                setClassName(
                    "com.samsung.android.lool",
                    "com.samsung.android.sm.ui.battery.BatteryActivity"
                )
            },
            Intent().apply {
                // OneUI 4.x / 5.x
                setClassName(
                    "com.samsung.android.lool",
                    "com.samsung.android.sm.ui.battery.AppSleepActivity"
                )
            },
            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                data = Uri.parse("package:$packageName")
            },
        )
        return tryIntents(intents)
    }

    private fun tryOpenOppoAutoStart(): Boolean {
        // Oppo ColorOS / Realme UI autostart manager
        val intents = listOf(
            Intent().apply {
                setClassName(
                    "com.coloros.safecenter",
                    "com.coloros.privacypermissionsentry.PermissionTopActivity"
                )
            },
            Intent().apply {
                setClassName(
                    "com.oppo.safe",
                    "com.oppo.safe.permission.startup.StartupAppListActivity"
                )
            },
            Intent().apply {
                setClassName(
                    "com.coloros.safecenter",
                    "com.coloros.safecenter.permission.startup.StartupAppListActivity"
                )
            },
            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                data = Uri.parse("package:$packageName")
            },
        )
        return tryIntents(intents)
    }

    private fun tryOpenOnePlusAutoStart(): Boolean {
        // OnePlus OxygenOS autostart
        val intents = listOf(
            Intent().apply {
                setClassName(
                    "com.oneplus.security",
                    "com.oneplus.security.chainlaunch.view.ChainLaunchAppListActivity"
                )
            },
            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                data = Uri.parse("package:$packageName")
            },
        )
        return tryIntents(intents)
    }

    /**
     * Tries a list of intents in order, returns true on first success.
     * Adds FLAG_ACTIVITY_NEW_TASK to each before trying.
     */
    private fun tryIntents(intents: List<Intent>): Boolean {
        for (intent in intents) {
            try {
                intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                startActivity(intent)
                return true
            } catch (e: Exception) {
                Log.v(TAG, "Intent failed: ${intent.component} — ${e.message}")
            }
        }
        return false
    }
}
