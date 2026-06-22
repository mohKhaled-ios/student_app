// // ════════════════════════════════════════════════════
// //  grades_cubit.dart
// //  يحمّل الدرجات ويحسب المتوسط والـ GPA
// // ════════════════════════════════════════════════════

// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:equatable/equatable.dart';
// import '../../../data/models/grade_model.dart';
// import '../../../domain/repositories/grades_repository.dart';

// part 'grades_state.dart';

// class GradesCubit extends Cubit<GradesState> {
//   final GradesRepository _repository;

//   GradesCubit(this._repository) : super(GradesInitial());

//   Future<void> loadGrades({String? studentId, bool refresh = false}) async {
//     emit(GradesLoading());

//     final result = await _repository.getGrades(
//       studentId: studentId,
//       forceRefresh: refresh,
//     );

//     result.fold((failure) => emit(GradesError(failure.message)), (grades) {
//       // حساب المتوسط العام
//       final average = grades.isEmpty
//           ? 0.0
//           : grades.map((g) => g.percentage).reduce((a, b) => a + b) /
//                 grades.length;

//       emit(GradesLoaded(grades: grades, average: average));
//     });
//   }
// }
// ════════════════════════════════════════════════════
//  grades_cubit.dart - مع دعم subjectId
// ════════════════════════════════════════════════════

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../data/models/grade_model.dart';
import '../../../domain/repositories/grades_repository.dart';

part 'grades_state.dart';

class GradesCubit extends Cubit<GradesState> {
  final GradesRepository _repository;

  GradesCubit(this._repository) : super(GradesInitial());

  Future<void> loadGrades({
    String? studentId,
    String? subjectId,
    bool refresh = false,
  }) async {
    emit(GradesLoading());

    final result = await _repository.getGrades(
      studentId: studentId,
      subjectId: subjectId,
      forceRefresh: refresh,
    );

    result.fold(
      (failure) => emit(GradesError(failure.message)),
      (grades) {
        final average = grades.isEmpty
            ? 0.0
            : grades
                    .map((g) => g.percentage)
                    .reduce((a, b) => a + b) /
                grades.length;

        emit(GradesLoaded(grades: grades, average: average));
      },
    );
  }
}