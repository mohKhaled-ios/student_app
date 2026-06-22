import 'package:dartz/dartz.dart';
import '../../core/network/network_checker.dart';
import '../../core/utils/failures.dart';
import '../../domain/repositories/notifications_repository.dart';
import '../datasources/local/local_datasource.dart';
import '../datasources/remote/notifications_remote_datasource.dart';
import '../models/notification_model.dart';

class NotificationsRepositoryImpl implements NotificationsRepository {
  final NotificationsRemoteDatasource _remote;
  final LocalDatasource _local;
  final NetworkChecker _networkChecker;

  NotificationsRepositoryImpl({
    required NotificationsRemoteDatasource remote,
    required LocalDatasource local,
    required NetworkChecker networkChecker,
  }) : _remote = remote,
       _local = local,
       _networkChecker = networkChecker;

  @override
  Future<Either<Failure, List<NotificationModel>>> getNotifications({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh) {
      final cached = _local.getCachedNotifications();
      if (cached.isNotEmpty) return Right(cached);
    }

    if (!await _networkChecker.isConnected) {
      return Right(_local.getCachedNotifications());
    }

    try {
      final notifs = await _remote.getNotifications();
      await _local.cacheNotifications(notifs);
      return Right(notifs);
    } on ServerFailure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> getUnreadCount() async {
    try {
      // نرجع الـ count من Hive أولاً (أسرع)
      final localCount = _local.getUnreadCount();
      return Right(localCount);
    } catch (e) {
      return const Right(0);
    }
  }

  @override
  Future<Either<Failure, void>> markAsRead(String id) async {
    // نحدّث Hive فوراً (بدون انتظار)
    await _local.markNotificationRead(id);

    // ثم نبعت للـ API في الخلفية
    if (await _networkChecker.isConnected) {
      try {
        await _remote.markAsRead(id);
      } catch (_) {}
    }
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> markAllAsRead() async {
    if (!await _networkChecker.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      await _remote.markAllAsRead();
      return const Right(null);
    } on ServerFailure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteNotification(String id) async {
    if (!await _networkChecker.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      await _remote.deleteNotification(id);
      return const Right(null);
    } on ServerFailure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> clearAll() async {
    if (!await _networkChecker.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      await _remote.clearAll();
      return const Right(null);
    } on ServerFailure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
