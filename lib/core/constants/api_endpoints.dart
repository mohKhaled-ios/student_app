// ════════════════════════════════════════════════════
//  api_endpoints.dart
//  كل الـ API routes بالظبط زي ما هي في الـ Backend
//  مأخوذة من routes/ في server.js
// ════════════════════════════════════════════════════

class ApiEndpoints {
  // ─── Auth (/api/auth) ───
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String getMe = '/auth/me';

  // ─── Users (/api/users) ───
  static const String users = '/users';
  static String userById(String id) => '/users/$id';

  // ─── Subjects (/api/subjects) ───
  static const String subjects = '/subjects';
  static String subjectById(String id) => '/subjects/$id';

  // ─── Attendance (/api/attendance) ───
  static const String attendance = '/attendance';
  static const String attendanceStats = '/attendance/stats';
  static String attendanceById(String id) => '/attendance/$id';

  // ─── Exams (/api/exams) ───
  static const String exams = '/exams';
  static String examById(String id) => '/exams/$id';

  // ─── Grades (/api/grades) ───
  static const String grades = '/grades';
  static const String gradeStats = '/grades/stats';

  // ─── Materials (/api/materials) ───
  static const String materials = '/materials';
  static String materialById(String id) => '/materials/$id';

  // ─── Notifications (/api/notifications) ───
  static const String notifications = '/notifications';
  static const String unreadCount = '/notifications/unread-count';
  static const String readAll = '/notifications/read-all';
  static String markRead(String id) => '/notifications/$id/read';
  static String notifById(String id) => '/notifications/$id';

  // ─── Chat (/api/chat) ───
  static const String sendMessage = '/chat/send';
  static const String chatRooms = '/chat/rooms';
  static const String messages = '/chat/messages';
  static const String markChatRead = '/chat/read';

  // ─── Payments (/api/payments) ───
  static const String invoices = '/payments/invoices';
}
