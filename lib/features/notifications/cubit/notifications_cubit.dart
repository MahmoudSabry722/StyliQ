import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/notifications_repository.dart';
import '../models/app_notification.dart';

enum NotificationsStatus { initial, loading, ready, error }

class NotificationsState extends Equatable {
  const NotificationsState({
    this.status = NotificationsStatus.initial,
    this.items = const [],
    this.filter = 'all',
    this.errorMessage,
  });

  final NotificationsStatus status;
  final List<AppNotification> items;
  final String filter;
  final String? errorMessage;

  int get unreadCount => items.where((n) => !n.isRead).length;

  List<AppNotification> get filteredItems {
    if (filter == 'all') return items;
    return items.where((n) => n.category == filter).toList(growable: false);
  }

  NotificationsState copyWith({
    NotificationsStatus? status,
    List<AppNotification>? items,
    String? filter,
    String? errorMessage,
    bool clearError = false,
  }) {
    return NotificationsState(
      status: status ?? this.status,
      items: items ?? this.items,
      filter: filter ?? this.filter,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, items, filter, errorMessage];
}

class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit(
    this._repo, {
    NotificationsState? initialState,
  }) : super(initialState ?? const NotificationsState());

  final NotificationsRepository _repo;

  Future<void> load({bool force = false}) async {
    if (!force &&
        (state.status == NotificationsStatus.ready ||
            state.status == NotificationsStatus.loading)) {
      return;
    }
    emit(state.copyWith(status: NotificationsStatus.loading, clearError: true));
    try {
      final items = await _repo.getNotifications();
      emit(state.copyWith(status: NotificationsStatus.ready, items: items));
    } catch (e) {
      emit(state.copyWith(
        status: NotificationsStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  void setFilter(String filter) {
    emit(state.copyWith(filter: filter));
  }

  Future<void> markAllAsRead() async {
    final updated =
        state.items.map((n) => n.copyWith(isRead: true)).toList(growable: false);
    emit(state.copyWith(items: updated));
    await _repo.markAllAsRead();
  }

  Future<void> markAsRead(int id) async {
    final updated = state.items
        .map((n) => n.id == id ? n.copyWith(isRead: true) : n)
        .toList(growable: false);
    emit(state.copyWith(items: updated));
    await _repo.markAsRead(id);
  }
}
