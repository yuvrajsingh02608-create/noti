import 'package:flutter/material.dart';

class NotificationModel {
  final int? id;
  final String app;
  final String title;
  final String body;
  final String priority;
  final String reason;
  final String action;
  final String emoji;
  final int timestamp;
  final int isRead;
  final int isSnoozed;

  NotificationModel({
    this.id,
    required this.app,
    required this.title,
    required this.body,
    required this.priority,
    required this.reason,
    required this.action,
    required this.emoji,
    required this.timestamp,
    this.isRead = 0,
    this.isSnoozed = 0,
  });

  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      id: map['id'] as int?,
      app: map['app'] as String,
      title: map['title'] as String,
      body: map['body'] as String,
      priority: map['priority'] as String,
      reason: map['reason'] as String,
      action: map['action'] as String,
      emoji: map['emoji'] as String,
      timestamp: map['timestamp'] as int,
      isRead: map['isRead'] as int,
      isSnoozed: map['isSnoozed'] as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'app': app,
      'title': title,
      'body': body,
      'priority': priority,
      'reason': reason,
      'action': action,
      'emoji': emoji,
      'timestamp': timestamp,
      'isRead': isRead,
      'isSnoozed': isSnoozed,
    };
  }

  Color get priorityColor {
    switch (priority) {
      case 'IMPORTANT':
        return const Color(0xFFFF3B30); // Red — urgent, needs action
      case 'DIGEST':
        return const Color(0xFF3B82F6); // Blue — informational
      case 'SPAM':
        return const Color(0xFF6B7280); // Grey — junk/promotional
      default:
        return const Color(0xFF6B7280);
    }
  }

  String get timeAgo {
    final now = DateTime.now().millisecondsSinceEpoch;
    final diff = now - timestamp;
    if (diff < 0) return 'just now';
    final seconds = diff ~/ 1000;
    if (seconds < 60) return '${seconds}s ago';
    final minutes = seconds ~/ 60;
    if (minutes < 60) return '${minutes}m ago';
    final hours = minutes ~/ 60;
    if (hours < 24) return '${hours}h ago';
    final days = hours ~/ 24;
    if (days == 1) return 'yesterday';
    return '${days}d ago';
  }
}
