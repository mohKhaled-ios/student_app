// import 'package:dartz/dartz.dart';
// import '../../core/utils/failures.dart';
// import '../../data/models/grade_model.dart';

// abstract class GradesRepository {
//   Future<Either<Failure, List<GradeModel>>> getGrades({
//     String? studentId,
//     String? subjectId,
//     bool forceRefresh,
//   });
// }
// ════════════════════════════════════════════════════
//  grades_repository.dart
// ════════════════════════════════════════════════════

import 'package:dartz/dartz.dart';
import '../../core/utils/failures.dart';
import '../../data/models/grade_model.dart';

abstract class GradesRepository {
  Future<Either<Failure, List<GradeModel>>> getGrades({
    String? studentId,
    String? subjectId,
    bool forceRefresh,
  });
}
