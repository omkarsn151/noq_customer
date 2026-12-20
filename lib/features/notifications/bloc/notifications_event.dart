import 'package:equatable/equatable.dart';

abstract class NotificationsEvent extends Equatable {
  const NotificationsEvent();

  @override
  List<Object?> get props => [];
}

/// The notification screen opened: loads page 1 (shimmer only when nothing is loaded yet).
class NotificationsStarted extends NotificationsEvent {
  const NotificationsStarted();
}

/// Pull to refresh or retry: reloads page 1 and replaces the list.
class NotificationsRefreshed extends NotificationsEvent {
  const NotificationsRefreshed();
}

/// Infinite scroll: appends the next page while there is one.
class NotificationsNextPageRequested extends NotificationsEvent {
  const NotificationsNextPageRequested();
}

/// Marks one notification read (a row tap or a push tap). The row may not be loaded.
class NotificationMarkedRead extends NotificationsEvent {
  final String id;

  const NotificationMarkedRead(this.id);

  @override
  List<Object?> get props => [id];
}

/// "Mark all read".
class NotificationsMarkAllRead extends NotificationsEvent {
  const NotificationsMarkAllRead();
}

/// A push arrived. Silently reloads page 1 if the feed is already loaded;
/// rows are never built from the push payload.
class NotificationsPushReceived extends NotificationsEvent {
  const NotificationsPushReceived();
}

/// Forget everything, e.g. on logout, so the next account never sees this feed.
class NotificationsReset extends NotificationsEvent {
  const NotificationsReset();
}
