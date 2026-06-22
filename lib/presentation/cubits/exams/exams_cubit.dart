import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../data/models/exam_model.dart';
import '../../../domain/repositories/exams_repository.dart';

part 'exams_state.dart';

class ExamsCubit extends Cubit<ExamsState> {
  final ExamsRepository _repository;

  ExamsCubit(this._repository) : super(ExamsInitial());

  Future<void> loadExams({
    String? classId,
    String? subjectId,
    bool refresh = false,
  }) async {
    emit(ExamsLoading());

    // ✅ IMPORTANT: بتمرر null عشان يجيب كل الامتحانات
    final result = await _repository.getExams(
      classId: null, // ✅ مش بنصفى
      subjectId: subjectId,
      forceRefresh: refresh,
    );

    result.fold(
      (failure) => emit(ExamsError(failure.message)),
      (exams) => emit(ExamsLoaded(exams)),
    );
  }
}
