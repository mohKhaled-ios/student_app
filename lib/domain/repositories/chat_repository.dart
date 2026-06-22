import 'package:dartz/dartz.dart';
import '../../core/utils/failures.dart';
import '../../data/models/message_model.dart';

abstract class ChatRepository {
  Future<Either<Failure, List<MessageModel>>> getMessages({
    required String receiverId,
  });

  Future<Either<Failure, MessageModel>> sendMessage({
    required String receiverId,
    required String message,
  });

  Future<Either<Failure, void>> markAsRead({required String senderId});
}
