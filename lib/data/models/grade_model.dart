// ════════════════════════════════════════════════════
//  grade_model.dart
//  مطابق Grade Schema:
//  { studentId, examId, subjectId, marksObtained, totalMarks, grade, comments }
//  الـ grade letter (A+, A, B, C, D, F) بيتحسب في الـ Backend
// ════════════════════════════════════════════════════

import 'package:hive/hive.dart';

part 'grade_model.g.dart';

@HiveType(typeId: 2)
class GradeModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String? examId;

  @HiveField(2)
  String? examTitle;

  @HiveField(3)
  String? subjectId;

  @HiveField(4)
  String? subjectName;

  @HiveField(5)
  double marksObtained;

  @HiveField(6)
  double totalMarks;

  @HiveField(7)
  String grade; // A+, A, B, C, D, F

  @HiveField(8)
  String? comments;

  @HiveField(9)
  DateTime? examDate;

  @HiveField(10)
  String? subjectCode;

  GradeModel({
    required this.id,
    this.examId,
    this.examTitle,
    this.subjectId,
    this.subjectName,
    required this.marksObtained,
    required this.totalMarks,
    required this.grade,
    this.comments,
    this.examDate,
    this.subjectCode,
  });

  // نسبة الدرجة (مفيدة لعرض الـ Progress)
  double get percentage =>
      totalMarks > 0 ? (marksObtained / totalMarks) * 100 : 0;

  factory GradeModel.fromJson(Map<String, dynamic> json) {
    return GradeModel(
      id: json['_id'] ?? json['id'] ?? '',
      examId: json['examId'] is Map
          ? json['examId']['_id']
          : json['examId'],
      examTitle: json['examId'] is Map
          ? json['examId']['title']
          : null,
      subjectId: json['subjectId'] is Map
          ? json['subjectId']['_id']
          : json['subjectId'],
      subjectName: json['subjectId'] is Map
          ? json['subjectId']['name']
          : null,
      subjectCode: json['subjectId'] is Map
          ? json['subjectId']['code']
          : null,
      marksObtained: (json['marksObtained'] ?? 0).toDouble(),
      totalMarks: (json['totalMarks'] ?? 100).toDouble(),
      grade: json['grade'] ?? 'F',
      comments: json['comments'],
      examDate: json['examId'] is Map
          ? DateTime.tryParse(json['examId']['date'] ?? '')
          : null,
    );
  }
}