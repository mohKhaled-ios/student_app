// ════════════════════════════════════════════════════
//  notification_model.dart
//  مطابق Notification Schema:
//  { userId, title, body, type, isRead, data }
//  type: 'attendance' | 'exam' | 'grade' | 'material' | 'general'
// ════════════════════════════════════════════════════

import 'package:hive/hive.dart';

part 'notification_model.g.dart';

@HiveType(typeId: 6)
class NotificationModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String body;

  @HiveField(3)
  String type; // attendance | exam | grade | material | general

  @HiveField(4)
  bool isRead;

  @HiveField(5)
  DateTime createdAt;

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.isRead,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['_id'] ?? json['id'] ?? '',
      title: json['title'] ?? '',
      body: json['body'] ?? '',
      type: json['type'] ?? 'general',
      isRead: json['isRead'] ?? false,
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    );
  }

  // أيقونة مناسبة لكل نوع إشعار
  String get icon {
    switch (type) {
      case 'attendance': return '📋';
      case 'exam':       return '📝';
      case 'grade':      return '📊';
      case 'material':   return '📚';
      default:           return '🔔';
    }
  }
}