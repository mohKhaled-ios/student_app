// ════════════════════════════════════════════════════
//  attendance_model.dart
//  مطابق Attendance Schema:
//  { studentId, classId, date, status, notes }
//  status values: 'present' | 'absent' | 'late'
// ════════════════════════════════════════════════════

import 'package:hive/hive.dart';

part 'attendance_model.g.dart';

@HiveType(typeId: 3)
class AttendanceModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String? studentId;

  @HiveField(2)
  String? classId;

  @HiveField(3)
  String? className;

  @HiveField(4)
  String status; // present | absent | late

  @HiveField(5)
  DateTime date;

  @HiveField(6)
  String? notes;

  AttendanceModel({
    required this.id,
    this.studentId,
    this.classId,
    this.className,
    required this.status,
    required this.date,
    this.notes,
  });

  // ─── Helpers ───
  bool get isPresent => status == 'present';
  bool get isAbsent  => status == 'absent';
  bool get isLate    => status == 'late';

  String get arabicStatus {
    switch (status) {
      case 'present': return 'حاضر';
      case 'absent':  return 'غائب';
      case 'late':    return 'متأخر';
      default:        return 'غائب';
    }
  }

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    return AttendanceModel(
      id: json['_id'] ?? json['id'] ?? '',
      studentId: json['studentId'] is Map
          ? json['studentId']['_id']
          : json['studentId'],
      classId: json['classId'] is Map
          ? json['classId']['_id']
          : json['classId'],
      className: json['classId'] is Map
          ? json['classId']['name']
          : null,
      status: json['status'] ?? 'absent',
      date: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
      notes: json['notes'],
    );
  }
}