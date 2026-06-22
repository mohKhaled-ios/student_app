// ════════════════════════════════════════════════════
//  subject_model.dart
//  مطابق لـ Subject Schema:
//  { name, code, description, teacherId, classId }
// ════════════════════════════════════════════════════

import 'package:hive/hive.dart';

part 'subject_model.g.dart';

@HiveType(typeId: 1)
class SubjectModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String? code;

  @HiveField(3)
  String? description;

  @HiveField(4)
  String? teacherId;

  @HiveField(5)
  String? teacherName;

  @HiveField(6)
  String? classId;

  @HiveField(7)
  String? className;

  @HiveField(8)
  int colorIndex; // index في AppColors.subjectColors

  SubjectModel({
    required this.id,
    required this.name,
    this.code,
    this.description,
    this.teacherId,
    this.teacherName,
    this.classId,
    this.className,
    this.colorIndex = 0,
  });

  factory SubjectModel.fromJson(Map<String, dynamic> json, int index) {
    return SubjectModel(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      code: json['code'],
      description: json['description'],
      teacherId: json['teacherId'] is Map
          ? json['teacherId']['_id']
          : json['teacherId'],
      teacherName: json['teacherId'] is Map ? json['teacherId']['name'] : null,
      classId: json['classId'] is Map
          ? json['classId']['_id']
          : json['classId'],
      className: json['classId'] is Map ? json['classId']['name'] : null,
      colorIndex: index % 8,
    );
  }
}
