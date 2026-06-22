import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:student_app/presentation/cubits/chat/chat_state.dart';
import '../../../data/models/message_model.dart';
import '../../../domain/repositories/chat_repository.dart';

class ChatCubit extends Cubit<ChatState> {
  final ChatRepository _repository;
  String? _currentReceiverId;

  ChatCubit(this._repository) : super(ChatInitial());

  Future<void> loadMessages(String receiverId) async {
    _currentReceiverId = receiverId;
    emit(ChatLoading());
    final result = await _repository.getMessages(receiverId: receiverId);
    result.fold(
      (failure) => emit(ChatError(failure.message)),
      (messages) => emit(ChatLoaded(messages)),
    );
    // نحدد الرسائل كمقروءة
    await _repository.markAsRead(senderId: receiverId);
  }

  Future<void> sendMessage(String message) async {
    if (_currentReceiverId == null) return;
    emit(ChatSending());
    final result = await _repository.sendMessage(
      receiverId: _currentReceiverId!,
      message: message,
    );
    result.fold(
      (failure) => emit(ChatError(failure.message)),
      (_) => loadMessages(_currentReceiverId!),
    );
  }

  // إضافة رسالة واردة من Socket.io مباشرةً
  void addIncomingMessage(MessageModel message) {
    final current = state;
    if (current is ChatLoaded) {
      emit(ChatLoaded([...current.messages, message]));
    }
  }
}
