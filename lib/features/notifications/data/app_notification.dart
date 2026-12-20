import 'package:equatable/equatable.dart';
import 'package:noq/features/bookings/data/booking_tone.dart';
import 'package:noq/features/notifications/data/notification_link.dart';

/// One row of the in-app notification feed.
///
/// [title] already contains its emoji and [body] is written for display: print them as is.
/// Notifications are history — never rewrite them from live booking data.
class AppNotification extends Equatable {
  final String id;

  /// Stable machine type (e.g. `booking_approved`). Unknown values are kept as is.
  final String type;
  final String title;
  final String body;

  /// Colour family for the row. Unknown values fall back to [BookingTone.info].
  final BookingTone tone;
  final bool isRead;

  /// Local time.
  final DateTime? readAt;

  /// Local time. The server sends UTC.
  final DateTime createdAt;
  final NotificationLink? link;

  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.tone,
    required this.isRead,
    required this.createdAt,
    this.readAt,
    this.link,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final link = json['link'];
    return AppNotification(
      id: json['id'] as String? ?? '',
      type: json['type'] as String? ?? '',
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      tone: BookingTone.fromString(json['tone'] as String?),
      isRead: json['is_read'] as bool? ?? false,
      readAt: _parseLocal(json['read_at']),
      createdAt: _parseLocal(json['created_at']) ?? DateTime.now(),
      link: link is Map<String, dynamic> ? NotificationLink.fromJson(link) : null,
    );
  }

  AppNotification copyWith({bool? isRead, DateTime? readAt}) {
    return AppNotification(
      id: id,
      type: type,
      title: title,
      body: body,
      tone: tone,
      isRead: isRead ?? this.isRead,
      readAt: readAt ?? this.readAt,
      createdAt: createdAt,
      link: link,
    );
  }

  static DateTime? _parseLocal(Object? value) =>
      value is String ? DateTime.tryParse(value)?.toLocal() : null;

  @override
  List<Object?> get props => [id, type, title, body, tone, isRead, readAt, createdAt, link];
}
