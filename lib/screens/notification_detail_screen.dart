import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:pingwise/models/notification_model.dart';
import 'package:pingwise/services/database_service.dart';

class NotificationDetailScreen extends StatelessWidget {
  final NotificationModel notification;

  const NotificationDetailScreen({super.key, required this.notification});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050508),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            _buildPriorityBadge(),
            const SizedBox(height: 24),
            Text(
              notification.app.toUpperCase(),
              style: const TextStyle(
                  color: Color(0xFF6B7280),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2),
            ),
            const SizedBox(height: 12),
            Text(
              notification.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  height: 1.2),
            ),
            const SizedBox(height: 16),
            Text(
              notification.body,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Color(0xFF9ca3af), fontSize: 16, height: 1.5),
            ),
            const SizedBox(height: 48),
            _buildAIAnalysisCard(),
            const SizedBox(height: 48),
            _buildActionButtons(context),
          ],
        ),
      ),
    );
  }

  Widget _buildPriorityBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: notification.priorityColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: notification.priorityColor.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.shield, color: notification.priorityColor, size: 14),
          const SizedBox(width: 8),
          Text(
            notification.priority,
            style: TextStyle(
                color: notification.priorityColor,
                fontSize: 11,
                fontWeight: FontWeight.w900,
                letterSpacing: 1),
          ),
        ],
      ),
    );
  }

  Widget _buildAIAnalysisCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF0D0D14),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '🧠 AI ANALYSIS',
            style: TextStyle(
                color: Color(0xFF7B5CF6),
                fontSize: 11,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Text(notification.emoji, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  notification.priority,
                  style: TextStyle(
                      color: notification.priorityColor,
                      fontSize: 18,
                      fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          RichText(
            text: TextSpan(
              style: const TextStyle(
                  color: Color(0xFF6B7280), fontSize: 14, height: 1.5),
              children: [
                const TextSpan(
                    text: 'Reason: ',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                TextSpan(text: notification.reason),
              ],
            ),
          ),
          const SizedBox(height: 12),
          RichText(
            text: TextSpan(
              style: const TextStyle(
                  color: Colors.white, fontSize: 14, height: 1.5),
              children: [
                const TextSpan(
                    text: 'Action: ',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: Color(0xFF7B5CF6))),
                TextSpan(text: notification.action),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildActionBtn(
            icon: Icons.check_circle,
            label: 'Done',
            color: const Color(0xFF10B981),
            onTap: () async {
              await DatabaseService.instance.markRead(notification.id!);
              if (!context.mounted) return;
              Navigator.pop(context);
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildActionBtn(
            icon: Icons.snooze,
            label: 'Snooze',
            color: const Color(0xFFFF9F0A),
            onTap: () async {
              await DatabaseService.instance.markSnoozed(notification.id!);
              if (!context.mounted) return;
              Navigator.pop(context);
            },
          ),
        ),
        const SizedBox(width: 12),
        _buildActionBtn(
          icon: Icons.share_outlined,
          label: '',
          color: const Color(0xFF6B7280),
          isSquare: true,
          onTap: () {
            Share.share(
                "${notification.title}\n${notification.body}\n\nProcessed by PINGWISE AI");
          },
        ),
      ],
    );
  }

  Widget _buildActionBtn({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
    bool isSquare = false,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding:
              EdgeInsets.symmetric(vertical: 16, horizontal: isSquare ? 16 : 0),
          decoration: BoxDecoration(
            border: Border.all(color: color.withOpacity(0.3)),
            borderRadius: BorderRadius.circular(16),
            color: color.withOpacity(0.05),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 20),
              if (label.isNotEmpty) ...[
                const SizedBox(width: 8),
                Text(label,
                    style:
                        TextStyle(color: color, fontWeight: FontWeight.bold)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
