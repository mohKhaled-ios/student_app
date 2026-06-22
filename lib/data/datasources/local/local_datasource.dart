// ════════════════════════════════════════════════════
//  local_datasource.dart
//  كل عمليات Hive (القراءة والكتابة) في مكان واحد
//  Strategy: Cache-First
//  → نعرض البيانات المحفوظة فوراً
//  → ثم نحدّثها في الخلفية من الـ API
// ════════════════════════════════════════════════════

// import 'package:hive/hive.dart';
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// import '../../models/user_model.dart';
// import '../../models/subject_model.dart';
// import '../../models/grade_model.dart';
// import '../../models/attendance_model.dart';
// import '../../models/exam_model.dart';
// import '../../models/notification_model.dart';
// import '../../models/message_model.dart';
// import '../../../core/constants/app_constants.dart';

// class LocalDatasource {
//   final FlutterSecureStorage _secureStorage;

//   LocalDatasource(this._secureStorage);

//   // ══════════════════════════════════════
//   //  USER
//   // ══════════════════════════════════════

//   Box<UserModel> get _userBox => Hive.box<UserModel>(AppConstants.userBox);

//   // حفظ بيانات المستخدم بعد تسجيل الدخول
//   Future<void> cacheUser(UserModel user) async {
//     await _userBox.put('current_user', user);
//     // نحفظ الـ Token في Secure Storage للأمان
//     await _secureStorage.write(key: AppConstants.tokenKey, value: user.token);
//   }

//   // جلب المستخدم المحفوظ
//   UserModel? getCachedUser() => _userBox.get('current_user');

//   // هل المستخدم مسجل دخول؟
//   bool get isLoggedIn => _userBox.containsKey('current_user');

//   // مسح بيانات المستخدم عند تسجيل الخروج
//   Future<void> clearUser() async {
//     await _userBox.delete('current_user');
//     await _secureStorage.delete(key: AppConstants.tokenKey);
//   }

//   // ══════════════════════════════════════
//   //  SUBJECTS
//   // ══════════════════════════════════════

//   Box<SubjectModel> get _subjectsBox =>
//       Hive.box<SubjectModel>(AppConstants.subjectsBox);

//   List<SubjectModel> getCachedSubjects() => _subjectsBox.values.toList();

//   Future<void> cacheSubjects(List<SubjectModel> subjects) async {
//     await _subjectsBox.clear();
//     for (final subject in subjects) {
//       await _subjectsBox.put(subject.id, subject);
//     }
//   }

//   // ══════════════════════════════════════
//   //  GRADES
//   // ══════════════════════════════════════

//   Box<GradeModel> get _gradesBox =>
//       Hive.box<GradeModel>(AppConstants.gradesBox);

//   List<GradeModel> getCachedGrades() => _gradesBox.values.toList();

//   Future<void> cacheGrades(List<GradeModel> grades) async {
//     await _gradesBox.clear();
//     for (final grade in grades) {
//       await _gradesBox.put(grade.id, grade);
//     }
//   }

//   // ══════════════════════════════════════
//   //  ATTENDANCE
//   // ══════════════════════════════════════

//   Box<AttendanceModel> get _attendanceBox =>
//       Hive.box<AttendanceModel>(AppConstants.attendanceBox);

//   List<AttendanceModel> getCachedAttendance() => _attendanceBox.values.toList();

//   Future<void> cacheAttendance(List<AttendanceModel> records) async {
//     await _attendanceBox.clear();
//     for (final record in records) {
//       await _attendanceBox.put(record.id, record);
//     }
//   }

//   // ══════════════════════════════════════
//   //  EXAMS
//   // ══════════════════════════════════════

//   Box<ExamModel> get _examsBox => Hive.box<ExamModel>(AppConstants.examsBox);

//   List<ExamModel> getCachedExams() => _examsBox.values.toList();

//   Future<void> cacheExams(List<ExamModel> exams) async {
//     await _examsBox.clear();
//     for (final exam in exams) {
//       await _examsBox.put(exam.id, exam);
//     }
//   }

//   // ══════════════════════════════════════
//   //  NOTIFICATIONS
//   // ══════════════════════════════════════

//   Box<NotificationModel> get _notifBox =>
//       Hive.box<NotificationModel>(AppConstants.notifBox);

//   List<NotificationModel> getCachedNotifications() =>
//       _notifBox.values.toList()
//         ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

//   Future<void> cacheNotifications(List<NotificationModel> notifs) async {
//     await _notifBox.clear();
//     for (final notif in notifs) {
//       await _notifBox.put(notif.id, notif);
//     }
//   }

//   // تحديث إشعار كمقروء محلياً (بدون انتظار الـ API)
//   Future<void> markNotificationRead(String id) async {
//     final notif = _notifBox.get(id);
//     if (notif != null) {
//       notif.isRead = true;
//       await notif.save();
//     }
//   }

//   // عدد الإشعارات غير المقروءة
//   int getUnreadCount() => _notifBox.values.where((n) => !n.isRead).length;

//   // ══════════════════════════════════════
//   //  CHAT MESSAGES
//   // ══════════════════════════════════════

//   Box<MessageModel> get _chatBox =>
//       Hive.box<MessageModel>(AppConstants.chatBox);

//   // جلب رسائل محادثة معينة
//   List<MessageModel> getCachedMessages(String otherUserId) {
//     return _chatBox.values
//         .where((m) => m.senderId == otherUserId || m.receiverId == otherUserId)
//         .toList()
//       ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
//   }

//   Future<void> cacheMessages(List<MessageModel> messages) async {
//     for (final msg in messages) {
//       await _chatBox.put(msg.id, msg);
//     }
//   }

//   Future<void> cacheMessage(MessageModel message) async {
//     await _chatBox.put(message.id, message);
//   }

//   // ══════════════════════════════════════
//   //  THEME SETTINGS
//   // ══════════════════════════════════════

//   Box get _settingsBox => Hive.box(AppConstants.settingsBox);

//   bool get isDarkMode =>
//       _settingsBox.get('isDark', defaultValue: false) as bool;

//   Future<void> setDarkMode(bool isDark) async {
//     await _settingsBox.put('isDark', isDark);
//   }

//   bool loadThemeMode() {
//     return _settingsBox.get('isDark', defaultValue: false) as bool;
//   }
// }
import 'package:hive/hive.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../models/user_model.dart';
import '../../models/subject_model.dart';
import '../../models/grade_model.dart';
import '../../models/attendance_model.dart';
import '../../models/exam_model.dart';
import '../../models/notification_model.dart';
import '../../models/message_model.dart';
import '../../../core/constants/app_constants.dart';

class LocalDatasource {
  final FlutterSecureStorage _secureStorage;

  LocalDatasource(this._secureStorage);

  // ══════════════════════════════════════
  //  USER
  // ══════════════════════════════════════

  Box<UserModel> get _userBox => Hive.box<UserModel>(AppConstants.userBox);

  Future<void> cacheUser(UserModel user) async {
    await _userBox.put('current_user', user);
    await _secureStorage.write(key: AppConstants.tokenKey, value: user.token);
  }

  UserModel? getCachedUser() => _userBox.get('current_user');

  bool get isLoggedIn => _userBox.containsKey('current_user');

  Future<void> clearUser() async {
    await _userBox.delete('current_user');
    await _secureStorage.delete(key: AppConstants.tokenKey);
  }

  // ══════════════════════════════════════
  //  SUBJECTS
  // ══════════════════════════════════════

  Box<SubjectModel> get _subjectsBox =>
      Hive.box<SubjectModel>(AppConstants.subjectsBox);

  List<SubjectModel> getCachedSubjects() => _subjectsBox.values.toList();

  Future<void> cacheSubjects(List<SubjectModel> subjects) async {
    await _subjectsBox.clear();
    for (final subject in subjects) {
      await _subjectsBox.put(subject.id, subject);
    }
  }

  // ══════════════════════════════════════
  //  GRADES
  // ══════════════════════════════════════

  Box<GradeModel> get _gradesBox =>
      Hive.box<GradeModel>(AppConstants.gradesBox);

  List<GradeModel> getCachedGrades() => _gradesBox.values.toList();

  Future<void> cacheGrades(List<GradeModel> grades) async {
    await _gradesBox.clear();
    for (final grade in grades) {
      await _gradesBox.put(grade.id, grade);
    }
  }

  // ══════════════════════════════════════
  //  ATTENDANCE
  // ══════════════════════════════════════

  Box<AttendanceModel> get _attendanceBox =>
      Hive.box<AttendanceModel>(AppConstants.attendanceBox);

  List<AttendanceModel> getCachedAttendance() => _attendanceBox.values.toList();

  Future<void> cacheAttendance(List<AttendanceModel> records) async {
    await _attendanceBox.clear();
    for (final record in records) {
      await _attendanceBox.put(record.id, record);
    }
  }

  // ══════════════════════════════════════
  //  EXAMS
  // ══════════════════════════════════════

  Box<ExamModel> get _examsBox => Hive.box<ExamModel>(AppConstants.examsBox);

  List<ExamModel> getCachedExams() => _examsBox.values.toList();

  Future<void> cacheExams(List<ExamModel> exams) async {
    await _examsBox.clear();
    for (final exam in exams) {
      await _examsBox.put(exam.id, exam);
    }
  }

  // ✅ مسح كاش الامتحانات بشكل صريح
  Future<void> clearExamsCache() async {
    await _examsBox.clear();
  }

  // ══════════════════════════════════════
  //  NOTIFICATIONS
  // ══════════════════════════════════════

  Box<NotificationModel> get _notifBox =>
      Hive.box<NotificationModel>(AppConstants.notifBox);

  List<NotificationModel> getCachedNotifications() =>
      _notifBox.values.toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  Future<void> cacheNotifications(List<NotificationModel> notifs) async {
    await _notifBox.clear();
    for (final notif in notifs) {
      await _notifBox.put(notif.id, notif);
    }
  }

  Future<void> markNotificationRead(String id) async {
    final notif = _notifBox.get(id);
    if (notif != null) {
      notif.isRead = true;
      await notif.save();
    }
  }

  int getUnreadCount() => _notifBox.values.where((n) => !n.isRead).length;

  // ══════════════════════════════════════
  //  CHAT MESSAGES
  // ══════════════════════════════════════

  Box<MessageModel> get _chatBox =>
      Hive.box<MessageModel>(AppConstants.chatBox);

  List<MessageModel> getCachedMessages(String otherUserId) {
    return _chatBox.values
        .where((m) => m.senderId == otherUserId || m.receiverId == otherUserId)
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  Future<void> cacheMessages(List<MessageModel> messages) async {
    for (final msg in messages) {
      await _chatBox.put(msg.id, msg);
    }
  }

  Future<void> cacheMessage(MessageModel message) async {
    await _chatBox.put(message.id, message);
  }

  // ══════════════════════════════════════
  //  THEME SETTINGS
  // ══════════════════════════════════════

  Box get _settingsBox => Hive.box(AppConstants.settingsBox);

  bool get isDarkMode =>
      _settingsBox.get('isDark', defaultValue: false) as bool;

  Future<void> setDarkMode(bool isDark) async {
    await _settingsBox.put('isDark', isDark);
  }

  bool loadThemeMode() {
    return _settingsBox.get('isDark', defaultValue: false) as bool;
  }
}
