// import 'package:dartz/dartz.dart';
// import '../../core/network/network_checker.dart';
// import '../../core/utils/failures.dart';
// import '../../domain/repositories/exams_repository.dart';
// import '../datasources/local/local_datasource.dart';
// import '../datasources/remote/exams_remote_datasource.dart';
// import '../models/exam_model.dart';

// class ExamsRepositoryImpl implements ExamsRepository {
//   final ExamsRemoteDatasource _remote;
//   final LocalDatasource _local;
//   final NetworkChecker _networkChecker;

//   ExamsRepositoryImpl({
//     required ExamsRemoteDatasource remote,
//     required LocalDatasource local,
//     required NetworkChecker networkChecker,
//   }) : _remote = remote,
//        _local = local,
//        _networkChecker = networkChecker;

//   @override
//   Future<Either<Failure, List<ExamModel>>> getExams({
//     String? classId,
//     String? subjectId,
//     bool forceRefresh = false,
//   }) async {
//     if (!forceRefresh) {
//       final cached = _local.getCachedExams();
//       if (cached.isNotEmpty) {
//         // ✅ طباعة الـ cache للتشخيص
//         print('📦 Cache has ${cached.length} exams:');
//         for (final e in cached) {
//           print(
//             '   - ${e.title} | date: ${e.date} | isUpcoming: ${e.isUpcoming} | daysLeft: ${e.daysLeft}',
//           );
//         }

//         if (subjectId != null) {
//           final filtered = cached
//               .where((e) => e.subjectId == subjectId)
//               .toList();
//           if (filtered.isNotEmpty) return Right(filtered);
//         }
//         return Right(cached);
//       }
//     }

//     if (!await _networkChecker.isConnected) {
//       final cached = _local.getCachedExams();
//       if (cached.isNotEmpty) {
//         if (subjectId != null) {
//           final filtered = cached
//               .where((e) => e.subjectId == subjectId)
//               .toList();
//           if (filtered.isNotEmpty) return Right(filtered);
//         }
//         return Right(cached);
//       }
//       return const Left(NetworkFailure());
//     }

//     try {
//       final exams = await _remote.getExams(classId: null, subjectId: subjectId);

//       // ✅ طباعة الـ API response للتشخيص
//       print('🌐 API returned ${exams.length} exams:');
//       final now = DateTime.now();
//       final today = DateTime(now.year, now.month, now.day);
//       for (final e in exams) {
//         print(
//           '   - ${e.title} | date: ${e.date} | today: $today | isUpcoming: ${e.isUpcoming}',
//         );
//       }

//       // ✅ امسح الـ cache القديم قبل ما تحفظ الجديد
//       await _local.clearExamsCache();
//       await _local.cacheExams(exams);
//       return Right(exams);
//     } on ServerFailure catch (e) {
//       return Left(e);
//     } catch (e) {
//       return Left(ServerFailure(message: e.toString()));
//     }
//   }
// }
import 'package:dartz/dartz.dart';
import '../../core/network/network_checker.dart';
import '../../core/utils/failures.dart';
import '../../domain/repositories/exams_repository.dart';
import '../datasources/local/local_datasource.dart';
import '../datasources/remote/exams_remote_datasource.dart';
import '../models/exam_model.dart';

class ExamsRepositoryImpl implements ExamsRepository {
  final ExamsRemoteDatasource _remote;
  final LocalDatasource _local;
  final NetworkChecker _networkChecker;

  // ✅ فلاج عشان نمسح الكاش القديم مرة واحدة بس عند أول تشغيل
  static bool _cacheInvalidated = false;

  ExamsRepositoryImpl({
    required ExamsRemoteDatasource remote,
    required LocalDatasource local,
    required NetworkChecker networkChecker,
  }) : _remote = remote,
       _local = local,
       _networkChecker = networkChecker;

  @override
  Future<Either<Failure, List<ExamModel>>> getExams({
    String? classId,
    String? subjectId,
    bool forceRefresh = false,
  }) async {
    // ✅ أول مرة يشتغل التطبيق: امسح الكاش القديم تلقائياً
    if (!_cacheInvalidated) {
      _cacheInvalidated = true;
      await _local.clearExamsCache();
      print('🗑️ Cleared old exams cache on first run');
    }

    if (!forceRefresh) {
      final cached = _local.getCachedExams();
      if (cached.isNotEmpty) {
        print('📦 Using cache: ${cached.length} exams');
        if (subjectId != null) {
          final filtered = cached
              .where((e) => e.subjectId == subjectId)
              .toList();
          if (filtered.isNotEmpty) return Right(filtered);
        }
        return Right(cached);
      }
    }

    if (!await _networkChecker.isConnected) {
      final cached = _local.getCachedExams();
      if (cached.isNotEmpty) {
        if (subjectId != null) {
          final filtered = cached
              .where((e) => e.subjectId == subjectId)
              .toList();
          if (filtered.isNotEmpty) return Right(filtered);
        }
        return Right(cached);
      }
      return const Left(NetworkFailure());
    }

    try {
      final exams = await _remote.getExams(classId: null, subjectId: subjectId);

      // ✅ تشخيص
      print('🌐 API returned ${exams.length} exams:');
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      for (final e in exams) {
        print(
          '   📅 ${e.title} | date: ${e.date} | isUpcoming: ${e.isUpcoming} | daysLeft: ${e.daysLeft}',
        );
      }

      await _local.cacheExams(exams);
      return Right(exams);
    } on ServerFailure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
