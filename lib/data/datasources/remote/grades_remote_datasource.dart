// // ════════════════════════════════════════════════════
// //  grades_remote_datasource.dart
// //  التواصل مع /api/grades
// //  مأخوذ من gradeController.js:
// //  GET /api/grades?studentId=xxx → Array of grades
// //  كل grade فيها: { studentId, examId, subjectId, marksObtained, totalMarks, grade, comments }
// // ════════════════════════════════════════════════════

// import 'package:dio/dio.dart';
// import '../../../core/network/dio_client.dart';
// import '../../../core/constants/api_endpoints.dart';
// import '../../../core/utils/failures.dart';
// import '../../models/grade_model.dart';

// abstract class GradesRemoteDatasource {
//   Future<List<GradeModel>> getGrades({
//     String? studentId,
//     String? subjectId,
//     String? examId,
//   });
// }

// class GradesRemoteDatasourceImpl implements GradesRemoteDatasource {
//   final DioClient _client;

//   GradesRemoteDatasourceImpl(this._client);

//   @override
//   Future<List<GradeModel>> getGrades({
//     String? studentId,
//     String? subjectId,
//     String? examId,
//   }) async {
//     try {
//       // نبني الـ query parameters
//       final Map<String, dynamic> queryParams = {};
//       if (studentId != null) queryParams['studentId'] = studentId;
//       if (subjectId != null) queryParams['subjectId'] = subjectId;
//       if (examId != null) queryParams['examId'] = examId;

//       // GET /api/grades?studentId=xxx
//       final response = await _client.get(
//         ApiEndpoints.grades,
//         queryParameters: queryParams.isNotEmpty ? queryParams : null,
//       );

//       // Backend بيرجع Array مباشرةً
//       final List<dynamic> data = response.data as List<dynamic>;

//       return data
//           .map((json) => GradeModel.fromJson(json as Map<String, dynamic>))
//           .toList();
//     } on DioException catch (e) {
//       final message = e.response?.data?['message'] ?? 'خطأ في جلب الدرجات';
//       throw ServerFailure(message: message, statusCode: e.response?.statusCode);
//     }
//   }
// }
// ════════════════════════════════════════════════════
//  grades_remote_datasource.dart
// ════════════════════════════════════════════════════

import 'package:dio/dio.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/utils/failures.dart';
import '../../models/grade_model.dart';

abstract class GradesRemoteDatasource {
  Future<List<GradeModel>> getGrades({
    String? studentId,
    String? subjectId,
    String? examId,
  });
}

class GradesRemoteDatasourceImpl implements GradesRemoteDatasource {
  final DioClient _client;

  GradesRemoteDatasourceImpl(this._client);

  @override
  Future<List<GradeModel>> getGrades({
    String? studentId,
    String? subjectId,
    String? examId,
  }) async {
    try {
      final Map<String, dynamic> queryParams = {};
      if (studentId != null) queryParams['studentId'] = studentId;
      if (subjectId != null) queryParams['subjectId'] = subjectId;
      if (examId != null) queryParams['examId'] = examId;

      final response = await _client.get(
        ApiEndpoints.grades,
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      final List<dynamic> data = response.data as List<dynamic>;
      return data
          .map((json) => GradeModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      final message = e.response?.data?['message'] ?? 'خطأ في جلب الدرجات';
      throw ServerFailure(
        message: message,
        statusCode: e.response?.statusCode,
      );
    }
  }
}