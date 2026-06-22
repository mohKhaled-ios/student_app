// ════════════════════════════════════════════════════
//  message_model.dart
//  مطابق Message Schema:
//  { senderId, receiverId, message, messageType, fileUrl, isRead }
// ════════════════════════════════════════════════════

import 'package:hive/hive.dart';

part 'message_model.g.dart';

@HiveType(typeId: 7)
class MessageModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String senderId;

  @HiveField(2)
  String senderName;

  @HiveField(3)
  String? senderImage;

  @HiveField(4)
  String receiverId;

  @HiveField(5)
  String message;

  @HiveField(6)
  String messageType; // text | image | file

  @HiveField(7)
  String? fileUrl;

  @HiveField(8)
  bool isRead;

  @HiveField(9)
  DateTime createdAt;

  MessageModel({
    required this.id,
    required this.senderId,
    required this.senderName,
    this.senderImage,
    required this.receiverId,
    required this.message,
    this.messageType = 'text',
    this.fileUrl,
    this.isRead = false,
    required this.createdAt,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['_id'] ?? json['id'] ?? '',
      senderId: json['senderId'] is Map
          ? json['senderId']['_id']
          : json['senderId'] ?? '',
      senderName: json['senderId'] is Map
          ? json['senderId']['name']
          : '',
      senderImage: json['senderId'] is Map
          ? json['senderId']['profileImage']
          : null,
      receiverId: json['receiverId'] is Map
          ? json['receiverId']['_id']
          : json['receiverId'] ?? '',
      message: json['message'] ?? '',
      messageType: json['messageType'] ?? 'text',
      fileUrl: json['fileUrl'],
      isRead: json['isRead'] ?? false,
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    );
  }
}