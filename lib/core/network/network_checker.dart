// // ════════════════════════════════════════════════════
// //  dio_client.dart
// //  الـ HTTP Client للتواصل مع الـ Backend
// //  - بيضيف Authorization: Bearer <token> تلقائياً في كل request
// //  - مأخوذ من authMiddleware.js في الـ Backend
// // ════════════════════════════════════════════════════

// import 'package:dio/dio.dart';
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// import '../constants/app_constants.dart';

// class DioClient {
//   late final Dio _dio;
//   final FlutterSecureStorage _storage;

//   DioClient(this._storage) {
//     _dio = Dio(
//       BaseOptions(
//         baseUrl: AppConstants.baseUrl,
//         connectTimeout: const Duration(seconds: 15),
//         receiveTimeout: const Duration(seconds: 15),
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//         },
//       ),
//     );

//     // ─── Interceptor يضيف JWT Token في كل request ───
//     _dio.interceptors.add(
//       InterceptorsWrapper(
//         onRequest: (options, handler) async {
//           // نقرأ الـ Token من Secure Storage ونضيفه في الـ Header
//           final token = await _storage.read(key: AppConstants.tokenKey);
//           if (token != null && token.isNotEmpty) {
//             options.headers['Authorization'] = 'Bearer $token';
//           }
//           return handler.next(options);
//         },
//         onError: (DioException error, handler) {
//           // لو الـ Token منتهي (401) ممكن نعمل logout هنا
//           return handler.next(error);
//         },
//       ),
//     );
//   }

//   // ─── HTTP Methods ───
//   Future<Response> get(
//     String path, {
//     Map<String, dynamic>? queryParameters,
//   }) =>
//       _dio.get(path, queryParameters: queryParameters);

//   Future<Response> post(String path, {dynamic data}) =>
//       _dio.post(path, data: data);

//   Future<Response> put(String path, {dynamic data}) =>
//       _dio.put(path, data: data);

//   Future<Response> delete(String path) => _dio.delete(path);

//   Future<Response> patch(String path, {dynamic data}) =>
//       _dio.patch(path, data: data);
// }

// ════════════════════════════════════════════════════
//  network_checker.dart
//  التحقق من حالة الاتصال بالإنترنت
//  يستخدم Connectivity package
// ════════════════════════════════════════════════════

import 'package:connectivity_plus/connectivity_plus.dart';

abstract class NetworkChecker {
  Future<bool> get isConnected;
}

class NetworkCheckerImpl implements NetworkChecker {
  final Connectivity _connectivity;

  NetworkCheckerImpl(this._connectivity);

  @override
  Future<bool> get isConnected async {
    final result = await _connectivity.checkConnectivity();
    return result != ConnectivityResult.none;
  }
}
