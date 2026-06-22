part of 'attendance_cubit.dart';

abstract class AttendanceState extends Equatable {
  const AttendanceState();
  @override
  List<Object?> get props => [];
}

class AttendanceInitial extends AttendanceState {}

class AttendanceLoading extends AttendanceState {}

class AttendanceLoaded extends AttendanceState {
  final List<AttendanceModel> records;
  final Map<String, dynamic>? serverStats;

  const AttendanceLoaded({required this.records, this.serverStats});

  // حسابات من البيانات المحلية
  int get totalDays => records.length;
  int get presentDays => records.where((r) => r.isPresent).length;
  int get absentDays => records.where((r) => r.isAbsent).length;
  int get lateDays => records.where((r) => r.isLate).length;

  double get attendanceRate =>
      totalDays > 0 ? (presentDays / totalDays) * 100 : 0;

  // نسبة الغياب (تحذير لو فاقت 25%)
  double get absenceRate => totalDays > 0 ? (absentDays / totalDays) * 100 : 0;

  bool get isAtRisk => absenceRate >= 20;

  @override
  List<Object?> get props => [records, serverStats];
}

class AttendanceError extends AttendanceState {
  final String message;
  const AttendanceError(this.message);
  @override
  List<Object?> get props => [message];
}
