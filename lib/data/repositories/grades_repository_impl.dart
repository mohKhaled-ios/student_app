// // ════════════════════════════════════════════════════
// //  grades_repository_impl.dart
// //  Cache-First Strategy:
// //  1. لو في cache → ارجع cache فوراً
// //  2. حدّث من API في الخلفية
// //  3. لو مفيش نت → ارجع cache
// // ════════════════════════════════════════════════════

// import 'package:dartz/dartz.dart';
// import '../../core/network/network_checker.dart';
// import '../../core/utils/failures.dart';
// import '../../domain/repositories/grades_repository.dart';
// import '../datasources/local/local_datasource.dart';
// import '../datasources/remote/grades_remote_datasource.dart';
// import '../models/grade_model.dart';

// class GradesRepositoryImpl implements GradesRepository {
//   final GradesRemoteDatasource _remote;
//   final LocalDatasource _local;
//   final NetworkChecker _networkChecker;

//   GradesRepositoryImpl({
//     required GradesRemoteDatasource remote,
//     required LocalDatasource local,
//     required NetworkChecker networkChecker,
//   }) : _remote = remote,
//        _local = local,
//        _networkChecker = networkChecker;

//   @override
//   Future<Either<Failure, List<GradeModel>>> getGrades({
//     String? studentId,
//     String? subjectId,
//     bool forceRefresh = false,
//   }) async {
//     // لو مش forceRefresh → نرجع الـ cache أولاً
//     if (!forceRefresh) {
//       final cached = _local.getCachedGrades();
//       if (cached.isNotEmpty) return Right(cached);
//     }

//     // نتحقق من الإنترنت
//     if (!await _networkChecker.isConnected) {
//       final cached = _local.getCachedGrades();
//       if (cached.isNotEmpty) return Right(cached);
//       return const Left(NetworkFailure());
//     }

//     try {
//       final grades = await _remote.getGrades(
//         studentId: studentId,
//         subjectId: subjectId,
//       );
//       // نحفظ في Hive
//       await _local.cacheGrades(grades);
//       return Right(grades);
//     } on ServerFailure catch (e) {
//       return Left(e);
//     } catch (e) {
//       return Left(ServerFailure(message: e.toString()));
//     }
//   }
// }
// ════════════════════════════════════════════════════
//  grades_repository_impl.dart
// ════════════════════════════════════════════════════

import 'package:dartz/dartz.dart';
import '../../core/network/network_checker.dart';
import '../../core/utils/failures.dart';
import '../../domain/repositories/grades_repository.dart';
import '../datasources/local/local_datasource.dart';
import '../datasources/remote/grades_remote_datasource.dart';
import '../models/grade_model.dart';

class GradesRepositoryImpl implements GradesRepository {
  final GradesRemoteDatasource _remote;
  final LocalDatasource _local;
  final NetworkChecker _networkChecker;

  GradesRepositoryImpl({
    required GradesRemoteDatasource remote,
    required LocalDatasource local,
    required NetworkChecker networkChecker,
  }) : _remote = remote,
       _local = local,
       _networkChecker = networkChecker;

  @override
  Future<Either<Failure, List<GradeModel>>> getGrades({
    String? studentId,
    String? subjectId,
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh) {
      final cached = _local.getCachedGrades();
      if (cached.isNotEmpty) {
        if (subjectId != null) {
          final filtered = cached
              .where((g) => g.subjectId == subjectId)
              .toList();
          if (filtered.isNotEmpty) return Right(filtered);
        }
        return Right(cached);
      }
    }

    if (!await _networkChecker.isConnected) {
      final cached = _local.getCachedGrades();
      if (cached.isNotEmpty) {
        if (subjectId != null) {
          final filtered = cached
              .where((g) => g.subjectId == subjectId)
              .toList();
          if (filtered.isNotEmpty) return Right(filtered);
        }
        return Right(cached);
      }
      return const Left(NetworkFailure());
    }

    try {
      final grades = await _remote.getGrades(
        studentId: studentId,
        subjectId: subjectId,
      );
      await _local.cacheGrades(grades);
      return Right(grades);
    } on ServerFailure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
