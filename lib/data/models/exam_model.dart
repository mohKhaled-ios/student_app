// import 'package:hive/hive.dart';

// part 'exam_model.g.dart';

// @HiveType(typeId: 4)
// class ExamModel extends HiveObject {
//   @HiveField(0)
//   String id;

//   @HiveField(1)
//   String title;

//   @HiveField(2)
//   String? subjectId;

//   @HiveField(3)
//   String? subjectName;

//   @HiveField(4)
//   String? subjectCode;

//   @HiveField(5)
//   String? classId;

//   @HiveField(6)
//   DateTime date;

//   @HiveField(7)
//   int? duration; // بالدقائق

//   @HiveField(8)
//   double? totalMarks;

//   // ✅ إضافة حقل questions
//   @HiveField(9)
//   List<Map<String, dynamic>>? questions;

//   ExamModel({
//     required this.id,
//     required this.title,
//     this.subjectId,
//     this.subjectName,
//     this.subjectCode,
//     this.classId,
//     required this.date,
//     this.duration,
//     this.totalMarks,
//     this.questions, // ✅ إضافة في الـ constructor
//   });

//   // ─── Helpers ───
//   bool get isUpcoming => date.isAfter(DateTime.now());
//   int get daysLeft => date.difference(DateTime.now()).inDays;

//   factory ExamModel.fromJson(Map<String, dynamic> json) {
//     return ExamModel(
//       id: json['_id'] ?? json['id'] ?? '',
//       title: json['title'] ?? '',
//       subjectId: json['subjectId'] is Map
//           ? json['subjectId']['_id']
//           : json['subjectId'],
//       subjectName: json['subjectId'] is Map ? json['subjectId']['name'] : null,
//       subjectCode: json['subjectId'] is Map ? json['subjectId']['code'] : null,
//       classId: json['classId'] is Map
//           ? json['classId']['_id']
//           : json['classId'],
//       date: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
//       duration: json['duration'],
//       totalMarks: (json['totalMarks'] ?? 0).toDouble(),
//       // ✅ إضافة questions من JSON
//       questions: json['questions'] != null
//           ? List<Map<String, dynamic>>.from(json['questions'] as List)
//           : null,
//     );
//   }

//   // ✅ إضافة toJson للتخزين
//   Map<String, dynamic> toJson() {
//     return {
//       '_id': id,
//       'title': title,
//       'subjectId': subjectId,
//       'date': date.toIso8601String(),
//       'duration': duration,
//       'totalMarks': totalMarks,
//       'questions': questions,
//     };
//   }
// }
// ════════════════════════════════════════════════════
//  exam_model.dart - معالجة التاريخ بشكل صحيح
// ════════════════════════════════════════════════════

// import 'package:hive/hive.dart';

// part 'exam_model.g.dart';

// @HiveType(typeId: 4)
// class ExamModel extends HiveObject {
//   @HiveField(0)
//   String id;

//   @HiveField(1)
//   String title;

//   @HiveField(2)
//   String? subjectId;

//   @HiveField(3)
//   String? subjectName;

//   @HiveField(4)
//   String? subjectCode;

//   @HiveField(5)
//   String? classId;

//   @HiveField(6)
//   DateTime date;

//   @HiveField(7)
//   int? duration;

//   @HiveField(8)
//   double? totalMarks;

//   @HiveField(9)
//   List<Map<String, dynamic>>? questions;

//   ExamModel({
//     required this.id,
//     required this.title,
//     this.subjectId,
//     this.subjectName,
//     this.subjectCode,
//     this.classId,
//     required this.date,
//     this.duration,
//     this.totalMarks,
//     this.questions,
//   });

//   // ✅ تجاهل الوقت في المقارنة
//   bool get isUpcoming {
//     final now = DateTime.now();
//     final today = DateTime(now.year, now.month, now.day);
//     final examDate = DateTime(date.year, date.month, date.day);
//     return examDate.isAtSameMomentAs(today) || examDate.isAfter(today);
//   }

//   // ✅ تجاهل الوقت في حساب الأيام المتبقية
//   int get daysLeft {
//     final now = DateTime.now();
//     final today = DateTime(now.year, now.month, now.day);
//     final examDate = DateTime(date.year, date.month, date.day);
//     return examDate.difference(today).inDays;
//   }

//   factory ExamModel.fromJson(Map<String, dynamic> json) {
//     DateTime parsedDate;

//     if (json['date'] != null) {
//       try {
//         parsedDate = DateTime.parse(json['date']);

//         // ✅ إذا كان التاريخ بدون وقت أو الوقت 00:00:00
//         // أضف وقت نهاية اليوم (23:59:59)
//         if (parsedDate.hour == 0 &&
//             parsedDate.minute == 0 &&
//             parsedDate.second == 0) {
//           parsedDate = DateTime(
//             parsedDate.year,
//             parsedDate.month,
//             parsedDate.day,
//             23,
//             59,
//             59,
//             999,
//           );
//         }
//       } catch (e) {
//         parsedDate = DateTime.now();
//       }
//     } else {
//       parsedDate = DateTime.now();
//     }

//     return ExamModel(
//       id: json['_id'] ?? json['id'] ?? '',
//       title: json['title'] ?? '',
//       subjectId: json['subjectId'] is Map
//           ? json['subjectId']['_id']
//           : json['subjectId'],
//       subjectName: json['subjectId'] is Map ? json['subjectId']['name'] : null,
//       subjectCode: json['subjectId'] is Map ? json['subjectId']['code'] : null,
//       classId: json['classId'] is Map
//           ? json['classId']['_id']
//           : json['classId'],
//       date: parsedDate,
//       duration: json['duration'],
//       totalMarks: (json['totalMarks'] ?? 0).toDouble(),
//       questions: json['questions'] != null
//           ? List<Map<String, dynamic>>.from(json['questions'] as List)
//           : null,
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       '_id': id,
//       'title': title,
//       'subjectId': subjectId,
//       'date': date.toIso8601String(),
//       'duration': duration,
//       'totalMarks': totalMarks,
//       'questions': questions,
//     };
//   }
// }

// exam_model.dart - الملف كامل بعد التعديل
import 'package:hive/hive.dart';

part 'exam_model.g.dart';

@HiveType(typeId: 4)
class ExamModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String? subjectId;

  @HiveField(3)
  String? subjectName;

  @HiveField(4)
  String? subjectCode;

  @HiveField(5)
  String? classId;

  @HiveField(6)
  DateTime date;

  @HiveField(7)
  int? duration;

  @HiveField(8)
  double? totalMarks;

  @HiveField(9)
  List<Map<String, dynamic>>? questions;

  ExamModel({
    required this.id,
    required this.title,
    this.subjectId,
    this.subjectName,
    this.subjectCode,
    this.classId,
    required this.date,
    this.duration,
    this.totalMarks,
    this.questions,
  });

  // ✅ نستخرج date-only بشكل موحد
  DateTime get _examDateOnly {
    return DateTime(date.year, date.month, date.day);
  }

  DateTime get _todayOnly {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  bool get isUpcoming {
    return _examDateOnly.isAtSameMomentAs(_todayOnly) ||
        _examDateOnly.isAfter(_todayOnly);
  }

  int get daysLeft {
    return _examDateOnly.difference(_todayOnly).inDays;
  }

  factory ExamModel.fromJson(Map<String, dynamic> json) {
    DateTime parsedDate;

    if (json['date'] != null) {
      try {
        // ✅ نعمل parse ونحول للـ local time
        final raw = DateTime.parse(json['date']).toLocal();

        print('======================');
        print('Exam: ${json['title']}');
        print('API Date: ${json['date']}');
        print('Parsed Local Date: $raw');
        print('======================');

        // ✅ نحتفظ فقط بالتاريخ (year/month/day) بدون وقت
        // عشان نتجنب أي مشاكل timezone تأثر على اليوم
        parsedDate = DateTime(raw.year, raw.month, raw.day);
      } catch (e) {
        print('❌ Error parsing date: $e');
        parsedDate = DateTime(
          DateTime.now().year,
          DateTime.now().month,
          DateTime.now().day,
        );
      }
    } else {
      parsedDate = DateTime(
        DateTime.now().year,
        DateTime.now().month,
        DateTime.now().day,
      );
    }

    return ExamModel(
      id: json['_id'] ?? json['id'] ?? '',
      title: json['title'] ?? '',
      subjectId: json['subjectId'] is Map
          ? json['subjectId']['_id']
          : json['subjectId'],
      subjectName: json['subjectId'] is Map ? json['subjectId']['name'] : null,
      subjectCode: json['subjectId'] is Map ? json['subjectId']['code'] : null,
      classId: json['classId'] is Map
          ? json['classId']['_id']
          : json['classId'],
      date: parsedDate,
      duration: json['duration'],
      totalMarks: (json['totalMarks'] ?? 0).toDouble(),
      questions: json['questions'] != null
          ? List<Map<String, dynamic>>.from(json['questions'] as List)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'title': title,
      'subjectId': subjectId,
      'date': date.toIso8601String(),
      'duration': duration,
      'totalMarks': totalMarks,
      'questions': questions,
    };
  }
}
