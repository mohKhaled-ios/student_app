// ════════════════════════════════════════════════════
//  failures.dart
//  أنواع الأخطاء المختلفة في التطبيق
//  بنستخدم Either<Failure, Data> في كل usecase
// ════════════════════════════════════════════════════

abstract class Failure {
  final String message;
  final int? statusCode;
  const Failure({required this.message, this.statusCode});
}

// خطأ من السيرفر (4xx, 5xx)
class ServerFailure extends Failure {
  const ServerFailure({required super.message, super.statusCode});
}

// خطأ من Hive (بيانات محلية)
class CacheFailure extends Failure {
  const CacheFailure({required super.message});
}

// لا يوجد اتصال بالإنترنت
class NetworkFailure extends Failure {
  const NetworkFailure({super.message = 'لا يوجد اتصال بالإنترنت'});
}

// انتهت صلاحية الـ Token
class AuthFailure extends Failure {
  const AuthFailure({super.message = 'انتهت الجلسة، سجل دخولك مجدداً'});
}

// خطأ في البيانات المدخلة
class ValidationFailure extends Failure {
  const ValidationFailure({required super.message});
}
