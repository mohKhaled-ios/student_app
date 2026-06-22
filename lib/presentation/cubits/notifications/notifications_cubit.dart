import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../data/models/notification_model.dart';
import '../../../domain/repositories/notifications_repository.dart';

part 'notifications_state.dart';

class NotificationsCubit extends Cubit<NotificationsState> {
  final NotificationsRepository _repository;

  NotificationsCubit(this._repository) : super(NotificationsInitial());

  Future<void> loadNotifications({bool refresh = false}) async {
    emit(NotificationsLoading());
    final result = await _repository.getNotifications(forceRefresh: refresh);
    result.fold((failure) => emit(NotificationsError(failure.message)), (
      notifs,
    ) {
      final unread = notifs.where((n) => !n.isRead).length;
      emit(NotificationsLoaded(notifications: notifs, unreadCount: unread));
    });
  }

  Future<void> markAsRead(String id) async {
    await _repository.markAsRead(id);
    await loadNotifications();
  }

  Future<void> markAllAsRead() async {
    await _repository.markAllAsRead();
    await loadNotifications(refresh: true);
  }

  Future<void> deleteNotification(String id) async {
    await _repository.deleteNotification(id);
    await loadNotifications();
  }
}
