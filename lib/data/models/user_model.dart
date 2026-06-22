// ════════════════════════════════════════════════════
//  user_model.dart
//  Hive Model للـ User
//  مطابق لـ User Schema في الـ Backend:
//  { name, email, role, phone, profileImage, classId }
//  + الـ token اللي بيرجع من /api/auth/login
// ════════════════════════════════════════════════════

import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 0)
class UserModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String email;

  @HiveField(3)
  String role; // admin | teacher | student | parent

  @HiveField(4)
  String? phone;

  @HiveField(5)
  String? profileImage;

  @HiveField(6)
  String? classId;

  @HiveField(7)
  String? className;

  @HiveField(8)
  String token;

  @HiveField(9)
  bool isOnline;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.phone,
    this.profileImage,
    this.classId,
    this.className,
    required this.token,
    this.isOnline = false,
  });

  // ─── من response الـ Backend: { token, user: {...} } ───
  factory UserModel.fromJson(Map<String, dynamic> json, String token) {
    return UserModel(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'student',
      phone: json['phone'],
      profileImage: json['profileImage'],
      // classId ممكن يكون Object أو String
      classId: json['classId'] is Map
          ? json['classId']['_id']
          : json['classId'],
      className: json['classId'] is Map ? json['classId']['name'] : null,
      token: token,
      isOnline: json['isOnline'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'name': name,
    'email': email,
    'role': role,
    'phone': phone,
    'profileImage': profileImage,
    'classId': classId,
    'isOnline': isOnline,
  };
}
