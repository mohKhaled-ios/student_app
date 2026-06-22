import 'package:dartz/dartz.dart';
import '../../core/network/network_checker.dart';
import '../../core/utils/failures.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../datasources/local/local_datasource.dart';
import '../datasources/remote/attendance_remote_datasource.dart';
import '../models/attendance_model.dart';

class AttendanceRepositoryImpl implements AttendanceRepository {
  final AttendanceRemoteDatasource _remote;
  final LocalDatasource _local;
  final NetworkChecker _networkChecker;

  AttendanceRepositoryImpl({
    required AttendanceRemoteDatasource remote,
    required LocalDatasource local,
    required NetworkChecker networkChecker,
  }) : _remote = remote,
       _local = local,
       _networkChecker = networkChecker;

  @override
  Future<Either<Failure, List<AttendanceModel>>> getAttendance({
    String? studentId,
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh) {
      final cached = _local.getCachedAttendance();
      if (cached.isNotEmpty) return Right(cached);
    }

    if (!await _networkChecker.isConnected) {
      final cached = _local.getCachedAttendance();
      if (cached.isNotEmpty) return Right(cached);
      return const Left(NetworkFailure());
    }

    try {
      final records = await _remote.getAttendance(studentId: studentId);
      await _local.cacheAttendance(records);
      return Right(records);
    } on ServerFailure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> getAttendanceStats({
    required String studentId,
    required int month,
    required int year,
  }) async {
    if (!await _networkChecker.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final stats = await _remote.getAttendanceStats(
        studentId: studentId,
        month: month,
        year: year,
      );
      return Right(stats);
    } on ServerFailure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
