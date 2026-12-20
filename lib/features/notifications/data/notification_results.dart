import 'package:noq/core/models/paginated_response.dart';
import 'package:noq/features/notifications/data/app_notification.dart';

/// One page of the feed plus the unread total for this app (across all pages).
class NotificationsPage {
  final List<AppNotification> items;
  final PageMeta meta;
  final int unreadCount;

  const NotificationsPage({
    required this.items,
    required this.meta,
    required this.unreadCount,
  });

  /// Reads the whole envelope: `{ data: [...], meta: { pagination, unread_count } }`.
  factory NotificationsPage.fromJson(Map<String, dynamic> json) {
    final page = PaginatedResponse.fromJson(json, AppNotification.fromJson);
    final meta = json['meta'] as Map<String, dynamic>? ?? const {};
    return NotificationsPage(
      items: page.items,
      meta: page.meta,
      unreadCount: (meta['unread_count'] as num? ?? 0).toInt(),
    );
  }
}

/// `PATCH …/{id}/read` result. [unreadCount] is the new badge number.
class MarkReadResult {
  final String id;
  final DateTime? readAt;
  final int unreadCount;

  const MarkReadResult({required this.id, required this.unreadCount, this.readAt});

  /// Reads the envelope's `data`.
  factory MarkReadResult.fromJson(Map<String, dynamic> json) {
    final readAt = json['read_at'];
    return MarkReadResult(
      id: json['id'] as String? ?? '',
      readAt: readAt is String ? DateTime.tryParse(readAt)?.toLocal() : null,
      unreadCount: (json['unread_count'] as num? ?? 0).toInt(),
    );
  }
}

/// `POST …/read-all` result. `marked: 0` is a normal success (everything was already read).
class ReadAllResult {
  final int marked;
  final int unreadCount;

  const ReadAllResult({required this.marked, required this.unreadCount});

  /// Reads the envelope's `data`.
  factory ReadAllResult.fromJson(Map<String, dynamic> json) {
    return ReadAllResult(
      marked: (json['marked'] as num? ?? 0).toInt(),
      unreadCount: (json['unread_count'] as num? ?? 0).toInt(),
    );
  }
}
