// ════════════════════════════════════════════════════
//  material_model.dart
//  مطابق Material Schema
// ════════════════════════════════════════════════════
// ════════════════════════════════════════════════════
//  material_model.dart - نموذج المواد التعليمية
// ════════════════════════════════════════════════════

import 'package:hive/hive.dart';

part 'material_model.g.dart';

@HiveType(typeId: 5)
class MaterialModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String? description;

  @HiveField(3)
  String? subjectId;

  @HiveField(4)
  String? subjectName;

  @HiveField(5)
  String? classId;

  @HiveField(6)
  String? teacherId;

  @HiveField(7)
  String? teacherName;

  @HiveField(8)
  String fileType; // pdf, video, image, document

  @HiveField(9)
  String fileUrl;

  @HiveField(10)
  String? fileName;

  @HiveField(11)
  int? fileSize;

  @HiveField(12)
  DateTime createdAt;

  MaterialModel({
    required this.id,
    required this.title,
    this.description,
    this.subjectId,
    this.subjectName,
    this.classId,
    this.teacherId,
    this.teacherName,
    required this.fileType,
    required this.fileUrl,
    this.fileName,
    this.fileSize,
    required this.createdAt,
  });

  factory MaterialModel.fromJson(Map<String, dynamic> json) {
    return MaterialModel(
      id: json['_id'] ?? json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'],
      subjectId: json['subjectId'] is Map
          ? json['subjectId']['_id']
          : json['subjectId'],
      subjectName: json['subjectId'] is Map ? json['subjectId']['name'] : null,
      classId: json['classId'] is Map
          ? json['classId']['_id']
          : json['classId'],
      teacherId: json['teacherId'] is Map
          ? json['teacherId']['_id']
          : json['teacherId'],
      teacherName: json['teacherId'] is Map ? json['teacherId']['name'] : null,
      fileType: json['fileType'] ?? 'document',
      fileUrl: json['fileUrl'] ?? '',
      fileName: json['fileName'],
      fileSize: json['fileSize'],
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    );
  }
}
