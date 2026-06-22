// ════════════════════════════════════════════════════
//  app_constants.dart
//  كل الثوابت المستخدمة في التطبيق في مكان واحد
// ════════════════════════════════════════════════════

class AppConstants {
  // ─── Base URL للـ Backend ───
  // غيّر الـ IP ده لـ IP السيرفر بتاعك
  // لو بتشغّل على Emulator → 10.0.2.2
  // لو بتشغّل على جهاز حقيقي → IP الـ WiFi بتاعك
  static const String baseUrl = 'http://192.168.1.4:50000/api';

  // ─── Hive Box Names ───
  static const String userBox = 'user_box';
  static const String subjectsBox = 'subjects_box';
  static const String gradesBox = 'grades_box';
  static const String attendanceBox = 'attendance_box';
  static const String examsBox = 'exams_box';
  static const String materialsBox = 'materials_box';
  static const String notifBox = 'notifications_box';
  static const String chatBox = 'chat_box';
  static const String settingsBox = 'settings_box';

  // ─── Hive Type IDs (لازم كل واحد مختلف عن التاني) ───
  static const int userTypeId = 0;
  static const int subjectTypeId = 1;
  static const int gradeTypeId = 2;
  static const int attendanceTypeId = 3;
  static const int examTypeId = 4;
  static const int materialTypeId = 5;
  static const int notifTypeId = 6;
  static const int messageTypeId = 7;

  // ─── Secure Storage Keys ───
  static const String tokenKey = 'auth_token';

  // ─── أيام الأسبوع بالعربي ───
  static const List<String> arabicDays = [
    'الأحد',
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
  ];

  // ─── Route Names ───
  static const String routeLogin = '/login';
  static const String routeHome = '/home';
  static const String routeProfile = '/profile';
  static const String routeSettings = '/settings';
  static const String routeGrades = '/grades';
  static const String routeAttendance = '/attendance';
  static const String routeExams = '/exams';
  static const String routeMaterials = '/materials';
  static const String routeChat = '/chat';
  static const String routeNotifications = '/notifications';
}
