import 'package:dartz/dartz.dart';
import '../../core/utils/failures.dart';
import '../../data/models/attendance_model.dart';

abstract class AttendanceRepository {
  Future<Either<Failure, List<AttendanceModel>>> getAttendance({
    String? studentId,
    bool forceRefresh,
  });

  Future<Either<Failure, Map<String, dynamic>>> getAttendanceStats({
    required String studentId,
    required int month,
    required int year,
  });
}
