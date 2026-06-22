import 'package:dartz/dartz.dart';
import '../../core/utils/failures.dart';
import '../../data/models/subject_model.dart';

abstract class SubjectsRepository {
  Future<Either<Failure, List<SubjectModel>>> getSubjects({
    String? classId,
    bool forceRefresh,
  });
}
