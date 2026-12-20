import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:noq/core/api/api_exception.dart';
import 'package:noq/features/notifications/bloc/notifications_event.dart';
import 'package:noq/features/notifications/bloc/notifications_state.dart';
import 'package:noq/features/notifications/bloc/unread_badge_cubit.dart';
import 'package:noq/features/notifications/data/app_notification.dart';
import 'package:noq/features/notifications/repository/notifications_repository.dart';

/// The in-app notification feed. App-wide, so a push can refresh it while the screen is open.
class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  final NotificationsRepository _repository;
  final UnreadBadgeCubit _badge;

  /// Bumped on every page-1 load and reset, so a slower older response can't
  /// overwrite or append to a newer list.
  int _generation = 0;

  NotificationsBloc(this._repository, this._badge) : super(const NotificationsState()) {
    on<NotificationsStarted>((_, emit) => _loadFirstPage(emit));
    on<NotificationsRefreshed>((_, emit) => _loadFirstPage(emit));
    on<NotificationsPushReceived>(_onPushReceived);
    on<NotificationsNextPageRequested>(_onNextPage, transformer: droppable());
    on<NotificationsMarkAllRead>(_onMarkAllRead);
    on<NotificationsReset>(_onReset);
  }

  Future<void> _loadFirstPage(Emitter<NotificationsState> emit) async {
    final generation = ++_generation;
    emit(state.copyWith(status: NotificationsStatus.loading, message: ''));

    try {
      final page = await _repository.getNotifications();
      if (generation != _generation) return;
      emit(
        NotificationsState(
          status: NotificationsStatus.success,
          items: _dedupe(page.items),
          page: page.meta.page,
          totalPages: page.meta.totalPages,
        ),
      );
      _badge.set(page.unreadCount);
    } catch (e) {
      if (generation != _generation) return;
      emit(
        state.copyWith(
          // With rows already on screen, keep showing them and only surface the message.
          status: state.items.isEmpty ? NotificationsStatus.failure : NotificationsStatus.success,
          message: _messageOf(e),
        ),
      );
    }
  }

  Future<void> _onPushReceived(
    NotificationsPushReceived event,
    Emitter<NotificationsState> emit,
  ) async {
    if (state.status != NotificationsStatus.success) return;
    final generation = ++_generation;
    try {
      final page = await _repository.getNotifications();
      if (generation != _generation) return;
      emit(
        NotificationsState(
          status: NotificationsStatus.success,
          items: _dedupe(page.items),
          page: page.meta.page,
          totalPages: page.meta.totalPages,
        ),
      );
      _badge.set(page.unreadCount);
    } catch (e) {
      debugPrint('Silent feed refresh skipped: $e');
    }
  }

  Future<void> _onNextPage(
    NotificationsNextPageRequested event,
    Emitter<NotificationsState> emit,
  ) async {
    if (state.status != NotificationsStatus.success ||
        state.isLoadingMore ||
        state.hasReachedEnd) {
      return;
    }

    final generation = _generation;
    emit(state.copyWith(isLoadingMore: true));

    try {
      final page = await _repository.getNotifications(page: state.page + 1);
      if (generation != _generation) return;
      final seen = state.items.map((n) => n.id).toSet();
      emit(
        state.copyWith(
          items: [...state.items, ..._dedupe(page.items).where((n) => !seen.contains(n.id))],
          page: page.meta.page,
          totalPages: page.meta.totalPages,
          isLoadingMore: false,
        ),
      );
      _badge.set(page.unreadCount);
    } catch (e) {
      if (generation != _generation) return;
      emit(state.copyWith(isLoadingMore: false, message: _messageOf(e)));
    }
  }

  Future<void> _onMarkAllRead(
    NotificationsMarkAllRead event,
    Emitter<NotificationsState> emit,
  ) async {
    // Background call: the rows keep their unread dots so the user can still see
    // what is new; only the bell count (shown elsewhere) is updated.
    try {
      final result = await _repository.markAllRead();
      _badge.set(result.unreadCount);
    } catch (e) {
      debugPrint('Mark all read skipped: $e');
    }
  }

  void _onReset(NotificationsReset event, Emitter<NotificationsState> emit) {
    _generation++;
    emit(const NotificationsState());
  }

  List<AppNotification> _dedupe(List<AppNotification> items) {
    final seen = <String>{};
    return items.where((n) => seen.add(n.id)).toList();
  }

  String _messageOf(Object error) => error is ApiException ? error.message : error.toString();
}
