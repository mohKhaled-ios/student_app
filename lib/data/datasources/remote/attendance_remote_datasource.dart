// ════════════════════════════════════════════════════
//  attendance_remote_datasource.dart
//  مأخوذ من attendanceController.js:
//  GET /api/attendance?studentId=xxx → Array
//  GET /api/attendance/stats?studentId=xxx&month=x&year=x
//      → { totalDays, presentDays, absentDays, lateDays, attendanceRate }
// ════════════════════════════════════════════════════

import 'package:dio/dio.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/utils/failures.dart';
import '../../models/attendance_model.dart';

abstract class AttendanceRemoteDatasource {
  Future<List<AttendanceModel>> getAttendance({String? studentId});
  Future<Map<String, dynamic>> getAttendanceStats({
    required String studentId,
    required int month,
    required int year,
  });
}

class AttendanceRemoteDatasourceImpl implements AttendanceRemoteDatasource {
  final DioClient _client;

  AttendanceRemoteDatasourceImpl(this._client);

  @override
  Future<List<AttendanceModel>> getAttendance({String? studentId}) async {
    try {
      final Map<String, dynamic> params = {};
      if (studentId != null) params['studentId'] = studentId;

      final response = await _client.get(
        ApiEndpoints.attendance,
        queryParameters: params.isNotEmpty ? params : null,
      );

      final List<dynamic> data = response.data as List<dynamic>;
      return data
          .map((json) => AttendanceModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      final message = e.response?.data?['message'] ?? 'خطأ في جلب سجل الحضور';
      throw ServerFailure(message: message, statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<Map<String, dynamic>> getAttendanceStats({
    required String studentId,
    required int month,
    required int year,
  }) async {
    try {
      // GET /api/attendance/stats?studentId=xxx&month=x&year=x
      final response = await _client.get(
        ApiEndpoints.attendanceStats,
        queryParameters: {'studentId': studentId, 'month': month, 'year': year},
      );
      // يرجع: { totalDays, presentDays, absentDays, lateDays, attendanceRate }
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      final message =
          e.response?.data?['message'] ?? 'خطأ في جلب إحصائيات الحضور';
      throw ServerFailure(message: message, statusCode: e.response?.statusCode);
    }
  }
}
