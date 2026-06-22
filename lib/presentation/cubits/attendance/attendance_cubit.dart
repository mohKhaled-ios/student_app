// ════════════════════════════════════════════════════
//  attendance_cubit.dart
//  يحمّل سجل الحضور ويحسب الإحصائيات
// ════════════════════════════════════════════════════

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../data/models/attendance_model.dart';
import '../../../domain/repositories/attendance_repository.dart';

part 'attendance_state.dart';

class AttendanceCubit extends Cubit<AttendanceState> {
  final AttendanceRepository _repository;

  AttendanceCubit(this._repository) : super(AttendanceInitial());

  Future<void> loadAttendance({String? studentId, bool refresh = false}) async {
    emit(AttendanceLoading());

    final result = await _repository.getAttendance(
      studentId: studentId,
      forceRefresh: refresh,
    );

    result.fold(
      (failure) => emit(AttendanceError(failure.message)),
      (records) => emit(AttendanceLoaded(records: records)),
    );
  }

  // تحميل إحصائيات الشهر الحالي
  Future<void> loadStats(String studentId) async {
    final now = DateTime.now();
    final result = await _repository.getAttendanceStats(
      studentId: studentId,
      month: now.month,
      year: now.year,
    );
    result.fold((_) {}, (stats) {
      final current = state;
      if (current is AttendanceLoaded) {
        emit(AttendanceLoaded(records: current.records, serverStats: stats));
      }
    });
  }
}
