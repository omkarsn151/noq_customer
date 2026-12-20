/// Turns the server's notification `route` into a route this app has.
///
/// | Server                  | App                       |
/// |-------------------------|---------------------------|
/// | `/bookings/{bookingId}` | `/booking-details/{id}`   |
/// | `/home`                 | `/home`                   |
/// | `/profile`              | `/profile`                |
/// | anything else           | `/notifications`          |
///
/// `entity_type == 'booking'` + `entity_id` is used when `route` gives nothing usable.
/// Never throws: an app shipped today will meet routes added next year.
library;

const kNotificationsFallbackRoute = '/notifications';

const _shellTabRoutes = {'/home', '/bookings', '/cart', '/profile'};

String mapNotificationRoute({String? route, String? entityType, String? entityId}) {
  try {
    // A path, not a URL: split it directly (Uri.parse would read "//bookings" as a host).
    final path = (route ?? '').split(RegExp('[?#]')).first;
    final segments = path.split('/').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();

    if (segments.length == 2 && segments.first == 'bookings') {
      return '/booking-details/${Uri.encodeComponent(segments.last)}';
    }
    if (segments.length == 1 && (segments.first == 'home' || segments.first == 'profile')) {
      return '/${segments.first}';
    }

    final id = entityId?.trim() ?? '';
    if (entityType == 'booking' && id.isNotEmpty) {
      return '/booking-details/${Uri.encodeComponent(id)}';
    }
  } catch (_) {
    // Fall through to the safe landing place.
  }
  return kNotificationsFallbackRoute;
}

/// Bottom-nav tabs: switched to with `go`, never stacked with `push`.
bool isShellTabRoute(String path) => _shellTabRoutes.contains(path);
