import 'package:equatable/equatable.dart';
import 'package:noq/features/notifications/data/app_notification.dart';

enum NotificationsStatus { initial, loading, success, failure }

class NotificationsState extends Equatable {
  final NotificationsStatus status;
  final List<AppNotification> items;

  /// The last page loaded.
  final int page;
  final int totalPages;

  /// True while the next page is being appended.
  final bool isLoadingMore;

  /// The last error, for display. Empty when there is none.
  final String message;

  const NotificationsState({
    this.status = NotificationsStatus.initial,
    this.items = const [],
    this.page = 1,
    this.totalPages = 0,
    this.isLoadingMore = false,
    this.message = '',
  });

  bool get hasReachedEnd => page >= totalPages;

  /// Loaded successfully and there is nothing to show.
  bool get isEmpty => status == NotificationsStatus.success && items.isEmpty;

  NotificationsState copyWith({
    NotificationsStatus? status,
    List<AppNotification>? items,
    int? page,
    int? totalPages,
    bool? isLoadingMore,
    String? message,
  }) {
    return NotificationsState(
      status: status ?? this.status,
      items: items ?? this.items,
      page: page ?? this.page,
      totalPages: totalPages ?? this.totalPages,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      message: message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [status, items, page, totalPages, isLoadingMore, message];
}
