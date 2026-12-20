import 'package:equatable/equatable.dart';

/// Where a notification points. Any field may be missing; [route] is the server's
/// suggested destination and must be mapped to an app route before navigating.
class NotificationLink extends Equatable {
  final String? route;
  final String? entityType;
  final String? entityId;

  const NotificationLink({this.route, this.entityType, this.entityId});

  factory NotificationLink.fromJson(Map<String, dynamic> json) {
    return NotificationLink(
      route: json['route'] as String?,
      entityType: json['entity_type'] as String?,
      entityId: json['entity_id'] as String?,
    );
  }

  @override
  List<Object?> get props => [route, entityType, entityId];
}
