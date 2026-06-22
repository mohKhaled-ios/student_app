// ════════════════════════════════════════════════════
//  auth_repository.dart  (Abstract)
//  الـ Contract بين Domain و Data layers
//  بنستخدم Either<Failure, T> من dartz
// ════════════════════════════════════════════════════

import 'package:dartz/dartz.dart';
import '../../core/utils/failures.dart';
import '../../data/models/user_model.dart';

abstract class AuthRepository {
  // تسجيل الدخول
  Future<Either<Failure, UserModel>> login({
    required String email,
    required String password,
  });

  // تسجيل الخروج
  Future<Either<Failure, void>> logout();

  // جلب المستخدم المحفوظ من Hive
  UserModel? getCachedUser();

  // هل المستخدم مسجل دخول؟
  bool get isLoggedIn;
}
