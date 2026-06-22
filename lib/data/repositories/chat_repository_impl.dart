import 'package:dartz/dartz.dart';
import '../../core/network/network_checker.dart';
import '../../core/utils/failures.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/local/local_datasource.dart';
import '../datasources/remote/chat_remote_datasource.dart';
import '../models/message_model.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDatasource _remote;
  final LocalDatasource _local;
  final NetworkChecker _networkChecker;

  ChatRepositoryImpl({
    required ChatRemoteDatasource remote,
    required LocalDatasource local,
    required NetworkChecker networkChecker,
  }) : _remote = remote,
       _local = local,
       _networkChecker = networkChecker;

  @override
  Future<Either<Failure, List<MessageModel>>> getMessages({
    required String receiverId,
  }) async {
    if (await _networkChecker.isConnected) {
      try {
        final messages = await _remote.getMessages(receiverId: receiverId);
        await _local.cacheMessages(messages);
        return Right(messages);
      } on ServerFailure catch (e) {
        return Left(e);
      }
    }
    // Offline → Hive
    return Right(_local.getCachedMessages(receiverId));
  }

  @override
  Future<Either<Failure, MessageModel>> sendMessage({
    required String receiverId,
    required String message,
  }) async {
    if (!await _networkChecker.isConnected) {
      return const Left(NetworkFailure());
    }

    try {
      final sent = await _remote.sendMessage(
        receiverId: receiverId,
        message: message,
      );
      await _local.cacheMessage(sent);
      return Right(sent);
    } on ServerFailure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> markAsRead({required String senderId}) async {
    if (await _networkChecker.isConnected) {
      try {
        await _remote.markAsRead(senderId: senderId);
      } catch (_) {}
    }
    return const Right(null);
  }
}
