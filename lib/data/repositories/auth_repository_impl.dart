// ════════════════════════════════════════════════════
//  auth_repository_impl.dart
//  تنفيذ AuthRepository
//  Login → API → حفظ في Hive و SecureStorage
//  Logout → مسح Hive و SecureStorage
// ════════════════════════════════════════════════════

import 'package:dartz/dartz.dart';
import '../../core/network/network_checker.dart';
import '../../core/utils/failures.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/local/local_datasource.dart';
import '../datasources/remote/auth_remote_datasource.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDatasource _remote;
  final LocalDatasource _local;
  final NetworkChecker _networkChecker;

  AuthRepositoryImpl({
    required AuthRemoteDatasource remote,
    required LocalDatasource local,
    required NetworkChecker networkChecker,
  }) : _remote = remote,
       _local = local,
       _networkChecker = networkChecker;

  @override
  Future<Either<Failure, UserModel>> login({
    required String email,
    required String password,
  }) async {
    // نتحقق من الإنترنت أولاً
    if (!await _networkChecker.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      // نطلب من الـ API
      final user = await _remote.login(email: email, password: password);

      // نحفظ في Hive و SecureStorage
      await _local.cacheUser(user);

      return Right(user);
    } on ServerFailure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await _local.clearUser();
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }

  @override
  UserModel? getCachedUser() => _local.getCachedUser();

  @override
  bool get isLoggedIn => _local.isLoggedIn;
}
