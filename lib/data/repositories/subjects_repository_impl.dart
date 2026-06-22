import 'package:dartz/dartz.dart';
import '../../core/network/network_checker.dart';
import '../../core/utils/failures.dart';
import '../../domain/repositories/subjects_repository.dart';
import '../datasources/local/local_datasource.dart';
import '../datasources/remote/subjects_remote_datasource.dart';
import '../models/subject_model.dart';

class SubjectsRepositoryImpl implements SubjectsRepository {
  final SubjectsRemoteDatasource _remote;
  final LocalDatasource _local;
  final NetworkChecker _networkChecker;

  SubjectsRepositoryImpl({
    required SubjectsRemoteDatasource remote,
    required LocalDatasource local,
    required NetworkChecker networkChecker,
  }) : _remote = remote,
       _local = local,
       _networkChecker = networkChecker;

  @override
  Future<Either<Failure, List<SubjectModel>>> getSubjects({
    String? classId,
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh) {
      final cached = _local.getCachedSubjects();
      if (cached.isNotEmpty) return Right(cached);
    }

    if (!await _networkChecker.isConnected) {
      final cached = _local.getCachedSubjects();
      if (cached.isNotEmpty) return Right(cached);
      return const Left(NetworkFailure());
    }

    try {
      final subjects = await _remote.getSubjects(classId: classId);
      await _local.cacheSubjects(subjects);
      return Right(subjects);
    } on ServerFailure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
