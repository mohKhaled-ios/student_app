// ════════════════════════════════════════════════════
//  notifications_remote_datasource.dart
//  مأخوذ من notificationController.js:
//  GET    /api/notifications          → array
//  GET    /api/notifications/unread-count → { count }
//  PUT    /api/notifications/read-all
//  PUT    /api/notifications/:id/read
//  DELETE /api/notifications/:id
//  DELETE /api/notifications           → clear all
// ════════════════════════════════════════════════════

import 'package:dio/dio.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/utils/failures.dart';
import '../../models/notification_model.dart';

abstract class NotificationsRemoteDatasource {
  Future<List<NotificationModel>> getNotifications();
  Future<int> getUnreadCount();
  Future<void> markAsRead(String id);
  Future<void> markAllAsRead();
  Future<void> deleteNotification(String id);
  Future<void> clearAll();
}

class NotificationsRemoteDatasourceImpl
    implements NotificationsRemoteDatasource {
  final DioClient _client;

  NotificationsRemoteDatasourceImpl(this._client);

  @override
  Future<List<NotificationModel>> getNotifications() async {
    try {
      final response = await _client.get(ApiEndpoints.notifications);
      final List<dynamic> data = response.data as List<dynamic>;
      return data
          .map(
            (json) => NotificationModel.fromJson(json as Map<String, dynamic>),
          )
          .toList();
    } on DioException catch (e) {
      final message = e.response?.data?['message'] ?? 'خطأ في جلب الإشعارات';
      throw ServerFailure(message: message, statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<int> getUnreadCount() async {
    try {
      final response = await _client.get(ApiEndpoints.unreadCount);
      return response.data['count'] as int? ?? 0;
    } catch (_) {
      return 0;
    }
  }

  @override
  Future<void> markAsRead(String id) async {
    try {
      await _client.put(ApiEndpoints.markRead(id));
    } on DioException catch (e) {
      throw ServerFailure(
        message: e.response?.data?['message'] ?? 'خطأ',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<void> markAllAsRead() async {
    try {
      await _client.put(ApiEndpoints.readAll);
    } on DioException catch (e) {
      throw ServerFailure(
        message: e.response?.data?['message'] ?? 'خطأ',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<void> deleteNotification(String id) async {
    try {
      await _client.delete(ApiEndpoints.notifById(id));
    } on DioException catch (e) {
      throw ServerFailure(
        message: e.response?.data?['message'] ?? 'خطأ',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<void> clearAll() async {
    try {
      await _client.delete(ApiEndpoints.notifications);
    } on DioException catch (e) {
      throw ServerFailure(
        message: e.response?.data?['message'] ?? 'خطأ',
        statusCode: e.response?.statusCode,
      );
    }
  }
}
