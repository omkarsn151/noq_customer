import 'package:flutter/foundation.dart';
import 'package:noq/core/router/app_router.dart';
import 'package:noq/core/services/notifications/notification_route_mapper.dart';
import 'package:noq/features/notifications/data/notification_link.dart';

/// Screens a deep link must not stack on top of: back from the target would return here.
const _entryRoutes = {'/', '/splash', '/welcome', '/login', '/otp', '/register'};

/// Opens an app route produced by [mapNotificationRoute]. Needs no BuildContext, so push
/// taps can use it. Bottom-nav tabs are switched to; other screens are pushed so back works.
void openAppRoute(String route) {
  try {
    final router = AppRouter.router;
    if (isShellTabRoute(route)) {
      router.go(route);
      return;
    }

    final current = router.routerDelegate.currentConfiguration.uri.path;
    if (_entryRoutes.contains(current)) {
      // Land on home first, so back from the target goes home rather than to splash or login.
      router.go('/home');
    }
    router.push(route);
  } catch (e) {
    debugPrint('Notification navigation failed: $e');
  }
}

/// Opens what a feed row points at.
void openNotificationLink(NotificationLink? link) {
  openAppRoute(
    mapNotificationRoute(
      route: link?.route,
      entityType: link?.entityType,
      entityId: link?.entityId,
    ),
  );
}
