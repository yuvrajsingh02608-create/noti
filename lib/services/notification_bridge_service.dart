import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pingwise/services/ai_service.dart';
import 'package:pingwise/services/database_service.dart';
import 'package:pingwise/models/notification_model.dart';

/// Bridges the native Kotlin NotificationListener to Flutter.
/// Listens on "com.pingwise/notifications" MethodChannel and
/// processes incoming notifications through AI classification.
///
/// Supports Android 5.0 (API 21) through Android 14 (API 34).
class NotificationBridgeService {
  static const _channel = MethodChannel('com.pingwise/notifications');
  static const String tag = 'NotificationBridgeService';

  static VoidCallback? onUpdate;
  static Function(String title, String body)? onImportant;

  static bool _initialized = false;

  /// Call once from main Flutter widget. Sets up the MethodChannel handler.
  static void initialize({
    required VoidCallback onUpdate,
    required Function(String title, String body) onImportant,
  }) {
    if (_initialized) return;
    _initialized = true;

    NotificationBridgeService.onUpdate = onUpdate;
    NotificationBridgeService.onImportant = onImportant;

    _channel.setMethodCallHandler(_handleMethod);
    debugPrint('[$tag] MethodChannel handler registered');
  }

  static Future<dynamic> _handleMethod(MethodCall call) async {
    switch (call.method) {
      case 'onNotification':
        final data = Map<String, dynamic>.from(call.arguments as Map);
        debugPrint('[$tag] Received: ${data['appName']} — ${data['body']}');
        await _processNotification(data);
        break;

      case 'onListenerConnected':
        debugPrint('[$tag] ✅ NotificationListenerService CONNECTED');
        break;

      case 'onListenerDisconnected':
        debugPrint('[$tag] ⚠️ NotificationListenerService disconnected');
        break;

      default:
        debugPrint('[$tag] Unknown method: ${call.method}');
    }
  }

  static Future<void> _processNotification(Map<String, dynamic> data) async {
    final pkg = data['packageName'] as String? ?? '';
    final appName = data['appName'] as String? ?? pkg;
    final title = data['title'] as String? ?? appName;
    final body = data['body'] as String? ?? '';
    final timestamp =
        data['timestamp'] as int? ?? DateTime.now().millisecondsSinceEpoch;

    if (body.trim().isEmpty) {
      debugPrint('[$tag] Skipped empty body from $pkg');
      return;
    }

    try {
      debugPrint('[$tag] Classifying with AI: $appName — $body');
      final aiResult = await AIService.classify(pkg, body);
      final priority = aiResult['priority'] as String;

      final notif = NotificationModel(
        app: appName,
        title: title,
        body: body,
        priority: priority,
        reason: aiResult['reason'] ?? '',
        action: aiResult['action'] ?? '',
        emoji: aiResult['emoji'] ?? '🔔',
        timestamp: timestamp,
      );

      await DatabaseService.instance.insert(notif);
      debugPrint('[$tag] Saved: $priority — $appName');

      if (priority == 'IMPORTANT') {
        onImportant?.call(title, body);
      } else {
        onUpdate?.call();
      }
    } catch (e) {
      debugPrint('[$tag] Error classifying: $e');
    }
  }

  // ── Core notification permission helpers ──────────────────────────────────

  /// Checks if Notification Access is granted using native Android API.
  /// More reliable than the flutter_notification_listener package on MIUI.
  static Future<bool> isPermissionGranted() async {
    try {
      final result =
          await _channel.invokeMethod<bool>('isNotificationPermissionGranted');
      return result ?? false;
    } catch (e) {
      debugPrint('[$tag] isPermissionGranted error: $e');
      return false;
    }
  }

  /// Opens Notification Access settings page.
  static Future<void> openNotificationSettings() async {
    try {
      await _channel.invokeMethod('openNotificationSettings');
    } catch (e) {
      debugPrint('[$tag] openNotificationSettings error: $e');
    }
  }

  /// Gets diagnostic status map: {granted, packageName, serviceClass, sdkInt}
  static Future<Map<String, dynamic>> getListenerStatus() async {
    try {
      final result = await _channel.invokeMethod<Map>('getListenerStatus');
      return Map<String, dynamic>.from(result ?? {});
    } catch (e) {
      return {'granted': false, 'error': e.toString()};
    }
  }

  // ── Android 13+ POST_NOTIFICATIONS ───────────────────────────────────────

  /// Requests POST_NOTIFICATIONS at runtime on Android 13+ (API 33+).
  /// On older Android versions, returns true immediately (not required).
  static Future<bool> requestPostNotificationsPermission() async {
    try {
      final result = await _channel
          .invokeMethod<bool>('requestPostNotificationsPermission');
      return result ?? false;
    } catch (e) {
      debugPrint('[$tag] requestPostNotificationsPermission error: $e');
      return false;
    }
  }

  /// Checks if POST_NOTIFICATIONS is granted (always true for API < 33).
  static Future<bool> isPostNotificationsGranted() async {
    try {
      final result =
          await _channel.invokeMethod<bool>('isPostNotificationsGranted');
      return result ?? true;
    } catch (e) {
      return true;
    }
  }

  // ── Battery optimization ──────────────────────────────────────────────────

  /// Returns true if the app is whitelisted (NOT battery-optimized).
  /// Returns true on API < 23 where battery optimization doesn't exist.
  static Future<bool> isIgnoringBatteryOptimizations() async {
    try {
      final result =
          await _channel.invokeMethod<bool>('isIgnoringBatteryOptimizations');
      return result ?? true;
    } catch (e) {
      debugPrint('[$tag] isIgnoringBatteryOptimizations error: $e');
      return true;
    }
  }

  /// Shows the system dialog to whitelist the app from battery optimization.
  static Future<bool> requestIgnoreBatteryOptimizations() async {
    try {
      final result = await _channel
          .invokeMethod<bool>('requestIgnoreBatteryOptimizations');
      return result ?? false;
    } catch (e) {
      debugPrint('[$tag] requestIgnoreBatteryOptimizations error: $e');
      return false;
    }
  }

  /// Opens the Android battery optimization settings list.
  static Future<bool> openBatteryOptimizationSettings() async {
    try {
      await _channel.invokeMethod('openBatteryOptimizationSettings');
      return true;
    } catch (e) {
      debugPrint('[$tag] openBatteryOptimizationSettings error: $e');
      return false;
    }
  }

  // ── Manufacturer / OEM detection ──────────────────────────────────────────

  /// Returns OEM info:
  /// {brand, manufacturer, model, sdkInt, miui, samsung, oppo, oneplus}
  static Future<Map<String, dynamic>> getManufacturerInfo() async {
    try {
      final result = await _channel.invokeMethod<Map>('getManufacturerInfo');
      return Map<String, dynamic>.from(result ?? {});
    } catch (e) {
      debugPrint('[$tag] getManufacturerInfo error: $e');
      return {};
    }
  }

  // ── OEM-specific settings deep-links ─────────────────────────────────────

  /// Opens MIUI AutoStart settings. Returns false if not a MIUI device.
  static Future<bool> openMiuiAutoStart() async {
    try {
      await _channel.invokeMethod('openMiuiAutoStart');
      return true;
    } catch (e) {
      debugPrint('[$tag] AutoStart not available: $e');
      return false;
    }
  }

  /// Opens MIUI battery saver whitelist settings.
  static Future<bool> openMiuiBatterySaver() async {
    try {
      await _channel.invokeMethod('openMiuiBatterySaver');
      return true;
    } catch (e) {
      debugPrint('[$tag] Battery saver not available: $e');
      return false;
    }
  }

  /// Opens Samsung OneUI sleeping apps / device care settings.
  static Future<bool> openSamsungSleepingApps() async {
    try {
      await _channel.invokeMethod('openSamsungSleepingApps');
      return true;
    } catch (e) {
      debugPrint('[$tag] Samsung sleeping apps not available: $e');
      return false;
    }
  }

  /// Opens Oppo / Realme (ColorOS) auto-launch settings.
  static Future<bool> openOppoAutoStart() async {
    try {
      await _channel.invokeMethod('openOppoAutoStart');
      return true;
    } catch (e) {
      debugPrint('[$tag] Oppo autostart not available: $e');
      return false;
    }
  }

  /// Opens OnePlus (OxygenOS) auto-start management.
  static Future<bool> openOnePlusAutoStart() async {
    try {
      await _channel.invokeMethod('openOnePlusAutoStart');
      return true;
    } catch (e) {
      debugPrint('[$tag] OnePlus autostart not available: $e');
      return false;
    }
  }

  /// Generic fallback: opens Android battery saver settings.
  static Future<bool> openGenericBatterySettings() async {
    try {
      await _channel.invokeMethod('openGenericBatterySettings');
      return true;
    } catch (e) {
      debugPrint('[$tag] Generic battery settings error: $e');
      return false;
    }
  }
}
