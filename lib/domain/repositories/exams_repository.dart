// import 'package:dartz/dartz.dart';
// import '../../core/utils/failures.dart';
// import '../../data/models/exam_model.dart';

// abstract class ExamsRepository {
//   Future<Either<Failure, List<ExamModel>>> getExams({
//     String? classId,
//     bool forceRefresh,
//   });
// }
// ════════════════════════════════════════════════════
//  exams_repository.dart
// ════════════════════════════════════════════════════

import 'package:dartz/dartz.dart';
import '../../core/utils/failures.dart';
import '../../data/models/exam_model.dart';

abstract class ExamsRepository {
  Future<Either<Failure, List<ExamModel>>> getExams({
    String? classId,
    String? subjectId,
    bool forceRefresh,
  });
}
