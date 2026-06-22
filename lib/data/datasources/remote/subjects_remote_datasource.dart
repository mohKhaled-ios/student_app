// ════════════════════════════════════════════════════
//  subjects_remote_datasource.dart
//  مأخوذ من subjectController.js:
//  GET /api/subjects?classId=xxx → Array of subjects
//  كل subject: { name, code, description, teacherId, classId }
// ════════════════════════════════════════════════════

import 'package:dio/dio.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/utils/failures.dart';
import '../../models/subject_model.dart';

abstract class SubjectsRemoteDatasource {
  Future<List<SubjectModel>> getSubjects({String? classId});
}

class SubjectsRemoteDatasourceImpl implements SubjectsRemoteDatasource {
  final DioClient _client;

  SubjectsRemoteDatasourceImpl(this._client);

  @override
  Future<List<SubjectModel>> getSubjects({String? classId}) async {
    try {
      final Map<String, dynamic> params = {};
      if (classId != null) params['classId'] = classId;

      final response = await _client.get(
        ApiEndpoints.subjects,
        queryParameters: params.isNotEmpty ? params : null,
      );

      final List<dynamic> data = response.data as List<dynamic>;

      // نعطي كل subject index لتحديد اللون
      return data
          .asMap()
          .entries
          .map(
            (entry) => SubjectModel.fromJson(
              entry.value as Map<String, dynamic>,
              entry.key,
            ),
          )
          .toList();
    } on DioException catch (e) {
      final message =
          e.response?.data?['message'] ?? 'خطأ في جلب المواد الدراسية';
      throw ServerFailure(message: message, statusCode: e.response?.statusCode);
    }
  }
}
