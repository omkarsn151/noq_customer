/// Relative times and day sections for the feed, computed on the device from local
/// times (the server deliberately sends no labels: they change while the screen is open).
library;

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// "just now", "5m", "2h", "Yesterday", "26 Nov", or "26 Nov 2025" for another year.
String formatNotificationTime(DateTime time, {DateTime? now}) {
  final current = now ?? DateTime.now();
  final local = time.toLocal();
  final age = current.difference(local);

  if (age.inMinutes < 1) return 'just now';
  if (age.inMinutes < 60) return '${age.inMinutes}m';
  if (age.inHours < 24) return '${age.inHours}h';
  if (_daysBetween(local, current) == 1) return 'Yesterday';

  final date = '${local.day} ${_months[local.month - 1]}';
  return local.year == current.year ? date : '$date ${local.year}';
}

/// The section header a notification falls under: "Today", "Yesterday" or "Earlier".
String notificationSection(DateTime time, {DateTime? now}) {
  return switch (_daysBetween(time.toLocal(), now ?? DateTime.now())) {
    <= 0 => 'Today',
    1 => 'Yesterday',
    _ => 'Earlier',
  };
}

/// Whole calendar days from [from] to [to], ignoring the time of day.
int _daysBetween(DateTime from, DateTime to) {
  final start = DateTime.utc(from.year, from.month, from.day);
  final end = DateTime.utc(to.year, to.month, to.day);
  return end.difference(start).inDays;
}
