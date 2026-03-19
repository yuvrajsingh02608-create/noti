import 'package:flutter/material.dart';
import 'package:pingwise/services/database_service.dart';
import 'package:pingwise/services/notification_bridge_service.dart';

class SettingsScreen extends StatefulWidget {
  final bool isFirstTime;
  const SettingsScreen({super.key, this.isFirstTime = false});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Map<String, int>? _stats;
  Map<String, dynamic>? _listenerStatus;
  Map<String, dynamic> _oemInfo = {};
  bool _checkingStatus = false;
  bool _batteryOptimized =
      false; // true = restricted (bad), false = whitelisted (good)

  @override
  void initState() {
    super.initState();
    _loadStats();
    _checkListenerStatus();
    _loadOemInfo();
    _checkBatteryOptimization();
  }

  Future<void> _loadStats() async {
    final stats = await DatabaseService.instance.getTodayStats();
    if (!mounted) return;
    setState(() => _stats = stats);
  }

  Future<void> _checkListenerStatus() async {
    setState(() => _checkingStatus = true);
    final status = await NotificationBridgeService.getListenerStatus();
    if (!mounted) return;
    setState(() {
      _listenerStatus = status;
      _checkingStatus = false;
    });
  }

  Future<void> _loadOemInfo() async {
    final info = await NotificationBridgeService.getManufacturerInfo();
    if (!mounted) return;
    setState(() => _oemInfo = info);
  }

  Future<void> _checkBatteryOptimization() async {
    final ignoring =
        await NotificationBridgeService.isIgnoringBatteryOptimizations();
    // ignoring == true means app is whitelisted (NOT restricted)
    if (!mounted) return;
    setState(() => _batteryOptimized = !ignoring);
  }

  @override
  Widget build(BuildContext context) {
    final bool isMiui = _oemInfo['miui'] == true;
    final bool isSamsung = _oemInfo['samsung'] == true;
    final bool isOppo = _oemInfo['oppo'] == true;
    final bool isOnePlus = _oemInfo['oneplus'] == true;
    final bool isKnownOem = isMiui || isSamsung || isOppo || isOnePlus;

    return Scaffold(
      appBar: widget.isFirstTime
          ? null
          : AppBar(
              title: const Text('Settings',
                  style: TextStyle(fontWeight: FontWeight.bold))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // ── Today's Stats ────────────────────────────────────────
          if (_stats != null)
            _buildCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("📊 Today's Performance",
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 16),
                  _buildStatRow(
                      'Total Classified', _stats!['total'].toString()),
                  _buildStatRow('Important', _stats!['important'].toString()),
                  _buildStatRow('Digest', _stats!['digest'].toString()),
                  _buildStatRow('Spam', _stats!['spam'].toString()),
                  _buildStatRow('Action Rate', '${_stats!['actionRate']}%'),
                ],
              ),
            ),

          const SizedBox(height: 20),

          // ── Listener Status / Debug Panel ─────────────────────────
          _buildCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('🔍 Listener Status',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, color: Colors.white)),
                    GestureDetector(
                      onTap: _checkListenerStatus,
                      child: const Icon(Icons.refresh,
                          color: Color(0xFF7B5CF6), size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (_checkingStatus)
                  const Center(
                      child:
                          CircularProgressIndicator(color: Color(0xFF7B5CF6)))
                else if (_listenerStatus != null) ...[
                  _buildStatusRow(
                    'Notification Access',
                    _listenerStatus!['granted'] == true,
                    trueText: 'GRANTED ✅',
                    falseText: 'NOT GRANTED ❌',
                  ),
                  const SizedBox(height: 8),
                  _buildStatRow(
                      'Package', _listenerStatus!['packageName'] ?? '—'),
                  if (_listenerStatus!['sdkInt'] != null)
                    _buildStatRow(
                        'Android API', _listenerStatus!['sdkInt'].toString()),
                  if (_oemInfo['brand'] != null)
                    _buildStatRow('Device',
                        '${_oemInfo['brand']} ${_oemInfo['model'] ?? ''}'),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.bug_report_outlined, size: 16),
                    label: const Text('Test Notification Listener'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF7B5CF6),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () async {
                      await _checkListenerStatus();
                      if (!mounted) return;
                      final granted = _listenerStatus?['granted'] == true;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: granted
                              ? const Color(0xFF10B981)
                              : const Color(0xFFFF3B30),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                          content: Text(
                            granted
                                ? '✅ Service CONNECTED — notifications flowing!'
                                : '❌ Not granted. Tap "Notification Access" below.',
                            style: const TextStyle(color: Colors.white),
                          ),
                          duration: const Duration(seconds: 5),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ── Battery Optimization (ALL devices) ─────────────────────
          _buildCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('🔋 Battery Optimization',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: _batteryOptimized
                            ? const Color(0xFFFF3B30).withOpacity(0.15)
                            : const Color(0xFF10B981).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                            color: _batteryOptimized
                                ? const Color(0xFFFF3B30).withOpacity(0.5)
                                : const Color(0xFF10B981).withOpacity(0.5)),
                      ),
                      child: Text(
                        _batteryOptimized ? 'RESTRICTED ❌' : 'UNRESTRICTED ✅',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: _batteryOptimized
                              ? const Color(0xFFFF3B30)
                              : const Color(0xFF10B981),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _batteryOptimized
                      ? 'Android is restricting PINGWISE in the background. This can prevent notifications from being captured. Disable battery optimization for reliable service.'
                      : 'PINGWISE is whitelisted from battery optimization. Great! The service will run reliably.',
                  style: const TextStyle(
                      color: Color(0xFF6B7280), fontSize: 12, height: 1.5),
                ),
                if (_batteryOptimized) ...[
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.battery_alert, size: 16),
                      label: const Text('Disable Battery Restriction'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF9F0A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () async {
                        await NotificationBridgeService
                            .requestIgnoreBatteryOptimizations();
                        await Future.delayed(const Duration(seconds: 1));
                        await _checkBatteryOptimization();
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ── OEM-specific Setup ─────────────────────────────────────
          // Show MIUI card for Xiaomi/Redmi
          if (isMiui)
            _buildCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('📱 Redmi / MIUI / HyperOS Setup',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 4),
                  Text(
                    'Extra steps required on your ${_oemInfo['brand'] ?? 'Xiaomi'} device.',
                    style: const TextStyle(
                        color: Color(0xFF6B7280), fontSize: 12, height: 1.4),
                  ),
                  const SizedBox(height: 16),
                  _buildOemStep(
                    icon: '🔔',
                    title: 'Notification Access',
                    subtitle:
                        'Settings → Notifications → Notification Access → PINGWISE → ON',
                    buttonText: 'Open Settings',
                    onTap: () =>
                        NotificationBridgeService.openNotificationSettings(),
                  ),
                  const SizedBox(height: 12),
                  _buildOemStep(
                    icon: '🚀',
                    title: 'Enable AutoStart',
                    subtitle:
                        'Settings → Apps → Manage Apps → PINGWISE → Autostart → ON',
                    buttonText: 'Open AutoStart',
                    onTap: () async {
                      final opened =
                          await NotificationBridgeService.openMiuiAutoStart();
                      if (!opened && mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                '⚙️ Settings → Apps → Manage Apps → PINGWISE → Autostart'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildOemStep(
                    icon: '🔋',
                    title: 'No Battery Restrictions',
                    subtitle:
                        'Settings → Battery & Performance → App Battery Saver → PINGWISE → No restrictions',
                    buttonText: 'Open Battery',
                    onTap: () async {
                      final opened = await NotificationBridgeService
                          .openMiuiBatterySaver();
                      if (!opened && mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                '⚙️ Settings → Battery & Performance → App Battery Saver → PINGWISE'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),

          // Samsung OneUI card
          if (isSamsung) ...[
            if (isMiui) const SizedBox(height: 20),
            _buildCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('📱 Samsung OneUI Setup',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 4),
                  const Text(
                    'Samsung\'s Adaptive Battery can put PINGWISE to sleep. Remove it from sleeping apps.',
                    style: TextStyle(
                        color: Color(0xFF6B7280), fontSize: 12, height: 1.4),
                  ),
                  const SizedBox(height: 16),
                  _buildOemStep(
                    icon: '🔔',
                    title: 'Notification Access',
                    subtitle:
                        'Settings → Notifications → Advanced settings → Notification Access → PINGWISE',
                    buttonText: 'Open Settings',
                    onTap: () =>
                        NotificationBridgeService.openNotificationSettings(),
                  ),
                  const SizedBox(height: 12),
                  _buildOemStep(
                    icon: '😴',
                    title: 'Remove from Sleeping Apps',
                    subtitle:
                        'Settings → Battery → Background usage limits → Sleeping apps → Remove PINGWISE',
                    buttonText: 'Open Battery',
                    onTap: () async {
                      final opened = await NotificationBridgeService
                          .openSamsungSleepingApps();
                      if (!opened && mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                '⚙️ Settings → Battery → Background usage limits'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ],

          // Oppo / Realme ColorOS card
          if (isOppo) ...[
            if (isMiui || isSamsung) const SizedBox(height: 20),
            _buildCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('📱 Oppo / Realme (ColorOS) Setup',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 4),
                  const Text(
                    'ColorOS restricts background apps. Enable auto-launch for PINGWISE.',
                    style: TextStyle(
                        color: Color(0xFF6B7280), fontSize: 12, height: 1.4),
                  ),
                  const SizedBox(height: 16),
                  _buildOemStep(
                    icon: '🔔',
                    title: 'Notification Access',
                    subtitle:
                        'Settings → Notifications & status bar → Notification Access → PINGWISE',
                    buttonText: 'Open Settings',
                    onTap: () =>
                        NotificationBridgeService.openNotificationSettings(),
                  ),
                  const SizedBox(height: 12),
                  _buildOemStep(
                    icon: '🚀',
                    title: 'Allow Auto-Launch',
                    subtitle:
                        'Settings → App Management → PINGWISE → Auto-launch → Allow',
                    buttonText: 'Open AutoLaunch',
                    onTap: () async {
                      final opened =
                          await NotificationBridgeService.openOppoAutoStart();
                      if (!opened && mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                '⚙️ Settings → App Management → PINGWISE → Auto-launch'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ],

          // OnePlus OxygenOS card
          if (isOnePlus) ...[
            if (isKnownOem) const SizedBox(height: 20),
            _buildCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('📱 OnePlus (OxygenOS) Setup',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 4),
                  const Text(
                    'OxygenOS aggressively kills background apps. Enable auto-start for PINGWISE.',
                    style: TextStyle(
                        color: Color(0xFF6B7280), fontSize: 12, height: 1.4),
                  ),
                  const SizedBox(height: 16),
                  _buildOemStep(
                    icon: '🔔',
                    title: 'Notification Access',
                    subtitle:
                        'Settings → Apps & Notifications → Notifications → Notification Access → PINGWISE',
                    buttonText: 'Open Settings',
                    onTap: () =>
                        NotificationBridgeService.openNotificationSettings(),
                  ),
                  const SizedBox(height: 12),
                  _buildOemStep(
                    icon: '🚀',
                    title: 'Enable Auto-Start',
                    subtitle:
                        'Settings → Apps & Notifications → App Management → PINGWISE → Auto-start',
                    buttonText: 'Open Auto-Start',
                    onTap: () async {
                      final opened = await NotificationBridgeService
                          .openOnePlusAutoStart();
                      if (!opened && mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                '⚙️ Settings → Apps → PINGWISE → Auto-start'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ],

          // Generic device: show standard notification access steps
          if (!isKnownOem) ...[
            const SizedBox(height: 20),
            _buildCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('📱 Notification Access Setup',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 16),
                  _buildOemStep(
                    icon: '🔔',
                    title: 'Grant Notification Access',
                    subtitle:
                        'Settings → Notifications → Notification Access → PINGWISE → ON',
                    buttonText: 'Open Settings',
                    onTap: () =>
                        NotificationBridgeService.openNotificationSettings(),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 20),

          // ── Clear Data ─────────────────────────────────────────────
          _buildCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('⚙️ Data',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.delete_sweep_outlined,
                        color: Color(0xFFFF3B30), size: 16),
                    label: const Text('Clear old notifications (7+ days)',
                        style: TextStyle(color: Color(0xFFFF3B30))),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(
                          color: Color(0xFFFF3B30), width: 0.5),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () async {
                      final count =
                          await DatabaseService.instance.deleteOlderThan7Days();
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content: Text('Deleted $count old notifications')),
                      );
                      _loadStats();
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),
          Center(
            child: Text(
              'PINGWISE v1.0 • AI by OpenRouter\n'
              'Android API ${_listenerStatus?['sdkInt'] ?? '?'} • ${_oemInfo['brand'] ?? 'Generic'} ${_oemInfo['model'] ?? ''}\n'
              'Built with ❤️ and Flutter',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF6B7280), fontSize: 11),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF0D0D14),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: child,
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(color: Color(0xFF6B7280), fontSize: 13)),
          Text(value,
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildStatusRow(String label, bool status,
      {String trueText = 'Yes', String falseText = 'No'}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(color: Color(0xFF6B7280), fontSize: 13)),
        Text(
          status ? trueText : falseText,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: status ? const Color(0xFF10B981) : const Color(0xFFFF3B30),
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _buildOemStep({
    required String icon,
    required String title,
    required String subtitle,
    required String buttonText,
    required VoidCallback onTap,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(icon, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(subtitle,
                    style: const TextStyle(
                        color: Color(0xFF6B7280), fontSize: 11, height: 1.4)),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: onTap,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF7B5CF6).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: const Color(0xFF7B5CF6).withOpacity(0.3)),
                    ),
                    child: Text(buttonText,
                        style: const TextStyle(
                            color: Color(0xFF7B5CF6),
                            fontSize: 11,
                            fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
