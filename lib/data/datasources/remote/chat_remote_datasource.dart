// ════════════════════════════════════════════════════
//  chat_remote_datasource.dart
//  مأخوذ من chatController.js:
//  POST /api/chat/send    → { receiverId, message, messageType }
//  GET  /api/chat/messages?receiverId=xxx → Array of messages
//  POST /api/chat/read    → { senderId }
// ════════════════════════════════════════════════════

import 'package:dio/dio.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/utils/failures.dart';
import '../../models/message_model.dart';

abstract class ChatRemoteDatasource {
  Future<List<MessageModel>> getMessages({required String receiverId});
  Future<MessageModel> sendMessage({
    required String receiverId,
    required String message,
    String messageType,
  });
  Future<void> markAsRead({required String senderId});
}

class ChatRemoteDatasourceImpl implements ChatRemoteDatasource {
  final DioClient _client;

  ChatRemoteDatasourceImpl(this._client);

  @override
  Future<List<MessageModel>> getMessages({required String receiverId}) async {
    try {
      // GET /api/chat/messages?receiverId=xxx
      final response = await _client.get(
        ApiEndpoints.messages,
        queryParameters: {'receiverId': receiverId},
      );

      final List<dynamic> data = response.data as List<dynamic>;
      return data
          .map((json) => MessageModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      final message = e.response?.data?['message'] ?? 'خطأ في جلب الرسائل';
      throw ServerFailure(message: message, statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<MessageModel> sendMessage({
    required String receiverId,
    required String message,
    String messageType = 'text',
  }) async {
    try {
      // POST /api/chat/send
      final response = await _client.post(
        ApiEndpoints.sendMessage,
        data: {
          'receiverId': receiverId,
          'message': message,
          'messageType': messageType,
        },
      );
      return MessageModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      final message = e.response?.data?['message'] ?? 'خطأ في إرسال الرسالة';
      throw ServerFailure(message: message, statusCode: e.response?.statusCode);
    }
  }

  @override
  Future<void> markAsRead({required String senderId}) async {
    try {
      // POST /api/chat/read → { senderId }
      await _client.post(
        ApiEndpoints.markChatRead,
        data: {'senderId': senderId},
      );
    } catch (_) {
      // تجاهل الخطأ هنا مش مهم
    }
  }
}
