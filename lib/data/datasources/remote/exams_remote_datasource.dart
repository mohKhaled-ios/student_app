// // ════════════════════════════════════════════════════
// //  exams_remote_datasource.dart
// //  مأخوذ من examController.js:
// //  GET /api/exams?classId=xxx → Array of exams
// //  كل exam: { title, subjectId, classId, date, duration, totalMarks }
// // ════════════════════════════════════════════════════

// import 'package:dio/dio.dart';
// import '../../../core/network/dio_client.dart';
// import '../../../core/constants/api_endpoints.dart';
// import '../../../core/utils/failures.dart';
// import '../../models/exam_model.dart';

// abstract class ExamsRemoteDatasource {
//   Future<List<ExamModel>> getExams({String? classId, String? subjectId});
// }

// class ExamsRemoteDatasourceImpl implements ExamsRemoteDatasource {
//   final DioClient _client;

//   ExamsRemoteDatasourceImpl(this._client);

//   @override
//   Future<List<ExamModel>> getExams({String? classId, String? subjectId}) async {
//     try {
//       final Map<String, dynamic> params = {};
//       if (classId != null) params['classId'] = classId;
//       if (subjectId != null) params['subjectId'] = subjectId;

//       final response = await _client.get(
//         ApiEndpoints.exams,
//         queryParameters: params.isNotEmpty ? params : null,
//       );

//       final List<dynamic> data = response.data as List<dynamic>;
//       return data
//           .map((json) => ExamModel.fromJson(json as Map<String, dynamic>))
//           .toList();
//     } on DioException catch (e) {
//       final message = e.response?.data?['message'] ?? 'خطأ في جلب الامتحانات';
//       throw ServerFailure(message: message, statusCode: e.response?.statusCode);
//     }
//   }
// }
// ════════════════════════════════════════════════════
//  exams_remote_datasource.dart
// ════════════════════════════════════════════════════

import 'package:dio/dio.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/utils/failures.dart';
import '../../models/exam_model.dart';

abstract class ExamsRemoteDatasource {
  Future<List<ExamModel>> getExams({String? classId, String? subjectId});
}

class ExamsRemoteDatasourceImpl implements ExamsRemoteDatasource {
  final DioClient _client;

  ExamsRemoteDatasourceImpl(this._client);

  @override
  Future<List<ExamModel>> getExams({String? classId, String? subjectId}) async {
    try {
      final Map<String, dynamic> params = {};
      if (classId != null) params['classId'] = classId;
      if (subjectId != null) params['subjectId'] = subjectId;

      final response = await _client.get(
        ApiEndpoints.exams,
        queryParameters: params.isNotEmpty ? params : null,
      );

      final List<dynamic> data = response.data as List<dynamic>;
      return data
          .map((json) => ExamModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      final message = e.response?.data?['message'] ?? 'خطأ في جلب الامتحانات';
      throw ServerFailure(message: message, statusCode: e.response?.statusCode);
    }
  }
}
