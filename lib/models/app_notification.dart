import 'package:cloud_firestore/cloud_firestore.dart';

enum NotificationType {
  deadlineReminder,
  statusUpdate,
  systemNotification,
  savedInternship,
}

class AppNotification {
  final String id;
  final String userId;
  final String title;
  final String body;
  final NotificationType type;
  final String? relatedId;
  final bool isRead;
  final DateTime createdAt;

  AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    this.relatedId,
    this.isRead = false,
    required this.createdAt,
  });

  factory AppNotification.fromMap(Map<String, dynamic> map) {
    return AppNotification(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      title: map['title'] ?? '',
      body: map['body'] ?? '',
      type: _parseType(map['type']),
      relatedId: map['relatedId'],
      isRead: map['isRead'] ?? false,
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'body': body,
      'type': _typeToString(type),
      'relatedId': relatedId,
      'isRead': isRead,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  static NotificationType _parseType(String? type) {
    switch (type) {
      case 'deadline_reminder':
        return NotificationType.deadlineReminder;
      case 'status_update':
        return NotificationType.statusUpdate;
      case 'saved_internship':
        return NotificationType.savedInternship;
      default:
        return NotificationType.systemNotification;
    }
  }

  static String _typeToString(NotificationType type) {
    switch (type) {
      case NotificationType.deadlineReminder:
        return 'deadline_reminder';
      case NotificationType.statusUpdate:
        return 'status_update';
      case NotificationType.savedInternship:
        return 'saved_internship';
      case NotificationType.systemNotification:
        return 'system_notification';
    }
  }

  String get typeDisplayName {
    switch (type) {
      case NotificationType.deadlineReminder:
        return 'Deadline Reminder';
      case NotificationType.statusUpdate:
        return 'Status Update';
      case NotificationType.savedInternship:
        return 'Saved Internship';
      case NotificationType.systemNotification:
        return 'System';
    }
  }

  String get typeIcon {
    switch (type) {
      case NotificationType.deadlineReminder:
        return '⏰';
      case NotificationType.statusUpdate:
        return '📋';
      case NotificationType.savedInternship:
        return '💾';
      case NotificationType.systemNotification:
        return 'ℹ️';
    }
  }
}
