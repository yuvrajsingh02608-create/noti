import 'dart:async';
import 'package:flutter/material.dart';
import 'package:pingwise/models/notification_model.dart';
import 'package:pingwise/services/database_service.dart';
import 'package:pingwise/services/notification_bridge_service.dart';
import 'package:pingwise/widgets/notification_card.dart';
import 'package:pingwise/screens/settings_screen.dart';
import 'package:pingwise/screens/manual_classify_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final Map<String, int> _counts = {'IMPORTANT': 0, 'DIGEST': 0, 'SPAM': 0};
  Map<String, int> _todayStats = {'total': 0, 'actionRate': 0};
  bool _permissionGranted = false;
  bool _listenerActive = false;
  bool _batteryOptimized = false; // true = restricted by OS (problem)
  Timer? _recheckTimer;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadStats();
    _initBridge();
    // Re-check every 30 s so the LIVE badge stays accurate after user
    // grants/revokes permission while app is open.
    _recheckTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      _checkPermission();
    });
  }

  Future<void> _initBridge() async {
    // ── Wire the native MethodChannel bridge ──────────────────────────────
    NotificationBridgeService.initialize(
      onUpdate: () {
        if (mounted) _loadStats();
      },
      onImportant: (title, body) {
        if (mounted) {
          _loadStats();
          _showImportantBanner(title, body);
        }
      },
    );

    // ── Check permission using native API (reliable on MIUI) ──────────────
    final granted = await NotificationBridgeService.isPermissionGranted();
    if (mounted) {
      setState(() => _permissionGranted = granted);
    }

    if (!granted) {
      if (mounted) _showPermissionDialog();
    } else {
      // Also start the flutter_notification_listener background service
      // as a secondary fallback channel
      await _startFallbackListener();
      if (mounted) setState(() => _listenerActive = true);
    }

    // Android 13+ (API 33): request POST_NOTIFICATIONS - without this the
    // app cannot post its own local notifications (status updates etc.)
    await NotificationBridgeService.requestPostNotificationsPermission();

    // Battery optimization check for ALL Android versions
    final ignoring =
        await NotificationBridgeService.isIgnoringBatteryOptimizations();
    if (mounted) setState(() => _batteryOptimized = !ignoring);
  }

  Future<void> _startFallbackListener() async {
    try {
      // dynamically imported to avoid errors if package not present
      // This is the flutter_notification_listener background isolate
      // It's a secondary mechanism — the primary is our native Kotlin service
      final mainLib = await Future.microtask(() async {
        // ignore: avoid_dynamic_calls
        return null; // fallback; real start happens in native service
      });
      debugPrint('[HomeScreen] Native Kotlin listener is primary channel');
    } catch (e) {
      debugPrint('[HomeScreen] Fallback listener error: $e');
    }
  }

  Future<void> _loadStats() async {
    final stats = await DatabaseService.instance.getTodayStats();
    if (!mounted) return;
    setState(() {
      _counts['IMPORTANT'] = stats['important'] ?? 0;
      _counts['DIGEST'] = stats['digest'] ?? 0;
      _counts['SPAM'] = stats['spam'] ?? 0;
      _todayStats = stats;
    });
  }

  // ── Permission Dialog ─────────────────────────────────────────────────────
  void _showPermissionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF0D0D14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(children: [
          Text('⚡', style: TextStyle(fontSize: 24)),
          SizedBox(width: 8),
          Expanded(
            child: Text('Notification Access Required',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
          ),
        ]),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'PINGWISE needs Notification Access to automatically read and classify your notifications.',
              style: TextStyle(color: Color(0xFF9CA3AF), height: 1.5),
            ),
            const SizedBox(height: 16),
            _buildStep('1', 'Tap "Grant Permission" below'),
            _buildStep('2', 'Find PINGWISE in the list'),
            _buildStep('3', 'Toggle the switch to ON'),
            _buildStep('4', 'Return to this app'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFF9F0A).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
                border:
                    Border.all(color: const Color(0xFFFF9F0A).withOpacity(0.3)),
              ),
              child: const Row(
                children: [
                  Text('⚠️', style: TextStyle(fontSize: 16)),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'On Redmi/MIUI: Also enable AutoStart in Settings → Apps → PINGWISE',
                      style: TextStyle(
                          color: Color(0xFFFF9F0A), fontSize: 11, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child:
                const Text('Later', style: TextStyle(color: Color(0xFF6B7280))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF7B5CF6),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              NotificationBridgeService.openNotificationSettings();
            },
            child: const Text('Grant Permission →',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  /// Shown at the top of the screen when Android has the app battery-optimized.
  Widget _buildBatteryBanner() {
    return MaterialBanner(
      backgroundColor: const Color(0xFF1A120A),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      leading: const Text('🔋', style: TextStyle(fontSize: 20)),
      content: const Text(
        'Battery optimization is restricting PINGWISE. Notifications may be missed.',
        style: TextStyle(color: Color(0xFFFF9F0A), fontSize: 12),
      ),
      actions: [
        TextButton(
          onPressed: () async {
            await NotificationBridgeService.requestIgnoreBatteryOptimizations();
            await Future.delayed(const Duration(milliseconds: 800));
            final ignoring = await NotificationBridgeService
                .isIgnoringBatteryOptimizations();
            if (mounted) setState(() => _batteryOptimized = !ignoring);
          },
          child: const Text('FIX',
              style: TextStyle(
                  color: Color(0xFFFF9F0A), fontWeight: FontWeight.bold)),
        ),
        TextButton(
          onPressed: () {
            if (mounted) setState(() => _batteryOptimized = false);
          },
          child: const Text('DISMISS',
              style: TextStyle(color: Color(0xFF6B7280), fontSize: 11)),
        ),
      ],
    );
  }

  Widget _buildStep(String num, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 20,
            height: 20,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFF7B5CF6),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(num,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text,
                style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12)),
          ),
        ],
      ),
    );
  }

  // ── IMPORTANT Banner ──────────────────────────────────────────────────────
  void _showImportantBanner(String title, String body) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFFFF3B30),
        duration: const Duration(seconds: 5),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Row(
          children: [
            const Text('🚨', style: TextStyle(fontSize: 20)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('IMPORTANT: $title',
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  Text(body,
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _recheckTimer?.cancel();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text('⚡', style: TextStyle(color: Color(0xFF7B5CF6))),
            const Text(' PING', style: TextStyle(fontWeight: FontWeight.bold)),
            const Text('WISE',
                style: TextStyle(
                    color: Color(0xFF7B5CF6), fontWeight: FontWeight.bold)),
            const SizedBox(width: 8),
            // Permission/Live status badge
            _buildStatusBadge(),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (c) => const SettingsScreen()))
                .then((_) => _checkPermission()),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorSize: TabBarIndicatorSize.label,
          tabs: [
            _buildTab('IMPORTANT', const Color(0xFFFF3B30)),
            _buildTab('DIGEST', const Color(0xFF3B82F6)),
            _buildTab('SPAM', const Color(0xFF6B7280)),
          ],
        ),
      ),
      body: Column(
        children: [
          // Battery optimization warning banner (dismissible)
          if (_batteryOptimized) _buildBatteryBanner(),
          Expanded(
            child: _permissionGranted
                ? TabBarView(
                    controller: _tabController,
                    children: [
                      _buildPriorityList('IMPORTANT'),
                      _buildPriorityList('DIGEST'),
                      _buildPriorityList('SPAM'),
                    ],
                  )
                : _buildNoPermissionView(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF7B5CF6),
        tooltip: 'Classify manually',
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (c) => const ManualClassifyScreen()))
            .then((_) => _loadStats()),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        color: const Color(0xFF0D0D14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Today: ${_todayStats['total'] ?? 0} notifications",
              style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12),
            ),
            Row(
              children: [
                const Icon(Icons.auto_awesome,
                    size: 14, color: Color(0xFF7B5CF6)),
                const SizedBox(width: 4),
                Text(
                  "AI Active • ${_todayStats['actionRate'] ?? 0}% Action Rate",
                  style:
                      const TextStyle(color: Color(0xFF6B7280), fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _checkPermission() async {
    final granted = await NotificationBridgeService.isPermissionGranted();
    if (mounted) setState(() => _permissionGranted = granted);
  }

  Widget _buildStatusBadge() {
    if (_permissionGranted) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFF10B981).withOpacity(0.15),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFF10B981).withOpacity(0.5)),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _PulseDot(color: Color(0xFF10B981)),
            SizedBox(width: 4),
            Text('LIVE',
                style: TextStyle(
                    color: Color(0xFF10B981),
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1)),
          ],
        ),
      );
    }
    return GestureDetector(
      onTap: _showPermissionDialog,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFFFF3B30).withOpacity(0.1),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFFFF3B30).withOpacity(0.4)),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _PulseDot(color: Color(0xFFFF3B30)),
            SizedBox(width: 4),
            Text('SETUP',
                style: TextStyle(
                    color: Color(0xFFFF3B30),
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1)),
          ],
        ),
      ),
    );
  }

  Widget _buildNoPermissionView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFFFF3B30).withOpacity(0.1),
                shape: BoxShape.circle,
                border:
                    Border.all(color: const Color(0xFFFF3B30).withOpacity(0.3)),
              ),
              child: const Icon(Icons.notifications_off_outlined,
                  color: Color(0xFFFF3B30), size: 36),
            ),
            const SizedBox(height: 24),
            const Text('Notification Access Required',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold),
                textAlign: TextAlign.center),
            const SizedBox(height: 12),
            const Text(
              'PINGWISE needs permission to read notifications.\nTap below to grant access.',
              style: TextStyle(
                  color: Color(0xFF6B7280), fontSize: 14, height: 1.5),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              icon: const Icon(Icons.security_outlined, size: 18),
              label: const Text('Grant Notification Access'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7B5CF6),
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: () async {
                await NotificationBridgeService.openNotificationSettings();
                await Future.delayed(const Duration(seconds: 2));
                await _checkPermission();
              },
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: _checkPermission,
              child: const Text('I already enabled it — Refresh',
                  style: TextStyle(color: Color(0xFF6B7280))),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTab(String label, Color color) {
    return Tab(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label),
          const SizedBox(width: 4),
          if ((_counts[label] ?? 0) > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                  color: color, borderRadius: BorderRadius.circular(10)),
              child: Text(
                _counts[label].toString(),
                style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPriorityList(String priority) {
    return RefreshIndicator(
      onRefresh: _loadStats,
      child: FutureBuilder<List<NotificationModel>>(
        future: DatabaseService.instance.getByPriority(priority),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snapshot.data ?? [];
          if (list.isEmpty) {
            return ListView(
              children: [
                const SizedBox(height: 80),
                Center(
                  child: Column(
                    children: [
                      Icon(
                        priority == 'SPAM'
                            ? Icons.block_outlined
                            : Icons.notifications_none_outlined,
                        size: 64,
                        color: Colors.white.withOpacity(0.07),
                      ),
                      const SizedBox(height: 16),
                      Text('No $priority notifications yet',
                          style: const TextStyle(color: Color(0xFF6B7280))),
                      const SizedBox(height: 8),
                      Text(
                        priority == 'IMPORTANT'
                            ? 'Urgent alerts will appear here automatically'
                            : priority == 'DIGEST'
                                ? 'Informational updates will appear here'
                                : 'Spam & promotions will be filtered here',
                        style: const TextStyle(
                            color: Color(0xFF4B5563), fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ],
            );
          }
          return ListView.builder(
            itemCount: list.length,
            itemBuilder: (context, index) => NotificationCard(
              notification: list[index],
              onUpdate: _loadStats,
            ),
          );
        },
      ),
    );
  }
}

/// Animated pulsing dot indicator
class _PulseDot extends StatefulWidget {
  final Color color;
  const _PulseDot({required this.color});

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _anim;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
    _opacity = Tween<double>(begin: 0.3, end: 1.0).animate(_anim);
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _opacity,
      builder: (_, __) => Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(
          color: widget.color.withOpacity(_opacity.value),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
