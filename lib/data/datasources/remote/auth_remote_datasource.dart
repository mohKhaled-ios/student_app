// ════════════════════════════════════════════════════
//  auth_remote_datasource.dart
//  التواصل مع /api/auth
//  مأخوذ من authController.js في الـ Backend:
//  POST /api/auth/login → { token, user: { id, name, email, role, profileImage } }
//  GET  /api/auth/me    → user object
// ════════════════════════════════════════════════════

import 'package:dio/dio.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/utils/failures.dart';
import '../../models/user_model.dart';

abstract class AuthRemoteDatasource {
  Future<UserModel> login({required String email, required String password});
  Future<UserModel> getMe();
}

class AuthRemoteDatasourceImpl implements AuthRemoteDatasource {
  final DioClient _client;

  AuthRemoteDatasourceImpl(this._client);

  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      // POST /api/auth/login
      // Backend بيرجع: { token, user: { id, name, email, role, profileImage } }
      final response = await _client.post(
        ApiEndpoints.login,
        data: {'email': email, 'password': password},
      );

      final token = response.data['token'] as String;
      final userJson = response.data['user'] as Map<String, dynamic>;

      return UserModel.fromJson(userJson, token);
    } on DioException catch (e) {
      // Backend بيرجع: { message: 'البريد الإلكتروني أو كلمة المرور غير صحيحة' }
      final message = e.response?.data?['message'] ?? 'خطأ في تسجيل الدخول';
      throw ServerFailure(message: message, statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<UserModel> getMe() async {
    try {
      // GET /api/auth/me
      final response = await _client.get(ApiEndpoints.getMe);
      // بيرجع user object مباشرةً
      return UserModel.fromJson(
        response.data as Map<String, dynamic>,
        '', // token مش موجود هنا
      );
    } on DioException catch (e) {
      final message = e.response?.data?['message'] ?? 'خطأ في جلب البيانات';
      throw ServerFailure(message: message, statusCode: e.response?.statusCode);
    }
  }
}
