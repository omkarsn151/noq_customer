import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:noq/core/common/app_appbar.dart';
import 'package:noq/core/common/app_snackbar.dart';
import 'package:noq/core/services/notifications/notification_opt_in.dart';
import 'package:noq/core/services/notifications/notification_permission.dart';
import 'package:noq/core/utils/app_colors.dart';
import 'package:noq/features/notifications/bloc/notifications_bloc.dart';
import 'package:noq/features/notifications/bloc/notifications_event.dart';
import 'package:noq/features/notifications/bloc/notifications_state.dart';
import 'package:noq/features/notifications/bloc/unread_badge_cubit.dart';
import 'package:noq/features/notifications/data/app_notification.dart';
import 'package:noq/features/notifications/presentation/notification_navigation.dart';
import 'package:noq/features/notifications/presentation/notification_time.dart';
import 'package:noq/features/notifications/presentation/widgets/notification_tile.dart';
import 'package:noq/features/notifications/presentation/widgets/notifications_loading_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    // One call: the list response also carries the unread count for the bell.
    context.read<NotificationsBloc>().add(const NotificationsStarted());
  }

  void _refresh() => context.read<NotificationsBloc>().add(const NotificationsRefreshed());

  void _onTap(AppNotification notification) {
    context.read<NotificationsBloc>().add(NotificationMarkedRead(notification.id));
    openNotificationLink(notification.link);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppAppBar(title: 'Notifications', actions: const [_MarkAllReadButton()]),
      body: BlocConsumer<NotificationsBloc, NotificationsState>(
        // Errors while rows are on screen (refresh or next page) are a snackbar, not a page.
        listenWhen: (previous, current) =>
            current.message.isNotEmpty &&
            current.message != previous.message &&
            current.items.isNotEmpty,
        listener: (context, state) => AppSnackbar.error(context, state.message),
        builder: (context, state) {
          switch (state.status) {
            case NotificationsStatus.initial:
            case NotificationsStatus.loading:
              return const NotificationsLoadingWidget();
            case NotificationsStatus.failure:
              return _NotificationsMessage(message: state.message, onRetry: _refresh);
            case NotificationsStatus.success:
              if (state.items.isEmpty) return _NotificationsEmpty(onRefresh: _refresh);
              return _NotificationsList(state: state, onRefresh: _refresh, onTap: _onTap);
          }
        },
      ),
    );
  }
}

class _MarkAllReadButton extends StatelessWidget {
  const _MarkAllReadButton();

  @override
  Widget build(BuildContext context) {
    final badge = context.watch<UnreadBadgeCubit>().state;
    final hasUnreadRow = context.select<NotificationsBloc, bool>(
      (bloc) => bloc.state.items.any((n) => !n.isRead),
    );
    final enabled = badge > 0 || hasUnreadRow;

    return Padding(
      padding: EdgeInsets.only(right: 2.w),
      child: TextButton(
        onPressed: enabled
            ? () => context.read<NotificationsBloc>().add(const NotificationsMarkAllRead())
            : null,
        child: Text(
          'Mark all read',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: enabled ? AppColors.primary : AppColors.border,
                fontWeight: FontWeight.w600,
              ),
        ),
      ),
    );
  }
}

class _NotificationsList extends StatelessWidget {
  /// How close to the bottom of the list the next page starts loading.
  static const double _loadMoreThreshold = 300;

  final NotificationsState state;
  final VoidCallback onRefresh;
  final ValueChanged<AppNotification> onTap;

  const _NotificationsList({required this.state, required this.onRefresh, required this.onTap});

  bool _onScroll(BuildContext context, ScrollNotification notification) {
    final position = notification.metrics;
    if (position.axis != Axis.vertical) return false;

    if (!state.hasReachedEnd &&
        !state.isLoadingMore &&
        position.pixels >= position.maxScrollExtent - _loadMoreThreshold) {
      context.read<NotificationsBloc>().add(const NotificationsNextPageRequested());
    }
    return false;
  }

  /// Rows interleaved with "Today" / "Yesterday" / "Earlier" headers, computed now.
  List<Object> _entries() {
    final now = DateTime.now();
    final entries = <Object>[];
    String? currentSection;
    for (final notification in state.items) {
      final section = notificationSection(notification.createdAt, now: now);
      if (section != currentSection) {
        entries.add(section);
        currentSection = section;
      }
      entries.add(notification);
    }
    return entries;
  }

  @override
  Widget build(BuildContext context) {
    final entries = _entries();

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async => onRefresh(),
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) => _onScroll(context, notification),
        child: ListView.builder(
          padding: EdgeInsets.fromLTRB(5.w, 1.h, 5.w, 2.h),
          physics: const AlwaysScrollableScrollPhysics(),
          // +1 for the enable-push banner, +1 for the footer loader.
          itemCount: entries.length + 1 + (state.isLoadingMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == 0) return const _EnablePushBanner();
            final entryIndex = index - 1;
            if (entryIndex >= entries.length) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 2.h),
                child: const Center(child: CircularProgressIndicator(color: AppColors.primary)),
              );
            }

            final entry = entries[entryIndex];
            if (entry is String) return _SectionHeader(entry);
            final notification = entry as AppNotification;
            return Padding(
              padding: EdgeInsets.only(bottom: 1.5.h),
              child: NotificationTile(
                notification: notification,
                onTap: () => onTap(notification),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String label;

  const _SectionHeader(this.label);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 1.h, bottom: 1.h),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

/// Offers push once, inside the feed. Hidden when permission is granted or after dismissal.
class _EnablePushBanner extends StatefulWidget {
  const _EnablePushBanner();

  @override
  State<_EnablePushBanner> createState() => _EnablePushBannerState();
}

class _EnablePushBannerState extends State<_EnablePushBanner> {
  static const _dismissedKey = 'notif_banner_dismissed';

  bool _visible = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    final prefs = await SharedPreferences.getInstance();
    final dismissed = prefs.getBool(_dismissedKey) ?? false;
    final granted = dismissed ? true : await isNotificationPermissionGranted();
    if (mounted) setState(() => _visible = !dismissed && !granted);
  }

  Future<void> _enable() async {
    await enableNotifications();
    await _check();
  }

  Future<void> _dismiss() async {
    setState(() => _visible = false);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_dismissedKey, true);
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible) return const SizedBox.shrink();
    final textTheme = Theme.of(context).textTheme;

    return Container(
      margin: EdgeInsets.only(bottom: 1.5.h),
      padding: EdgeInsets.fromLTRB(3.5.w, 1.h, 1.w, 1.h),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.borderLight),
        borderRadius: BorderRadius.circular(3.w),
      ),
      child: Row(
        children: [
          Icon(Icons.notifications_active_rounded, color: AppColors.primary, size: 18.sp),
          SizedBox(width: 3.w),
          Expanded(
            child: Text(
              'Turn on push notifications to hear about your bookings straight away.',
              style: textTheme.bodySmall?.copyWith(color: AppColors.textPrimary),
            ),
          ),
          TextButton(
            onPressed: _enable,
            child: Text(
              'Enable',
              style: textTheme.labelLarge?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          IconButton(
            onPressed: _dismiss,
            tooltip: 'Dismiss',
            icon: Icon(Icons.close_rounded, size: 16.sp, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _NotificationsEmpty extends StatelessWidget {
  final VoidCallback onRefresh;

  const _NotificationsEmpty({required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    // Kept scrollable so pull-to-refresh still works on an empty feed.
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async => onRefresh(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(5.w, 1.h, 5.w, 0),
        children: [
          // A new user who refused permission can still opt in from here.
          const _EnablePushBanner(),
          SizedBox(height: 16.h),
          Icon(Icons.notifications_none_rounded, size: 48.sp, color: AppColors.border),
          SizedBox(height: 2.h),
          Text(
            'No notifications yet',
            textAlign: TextAlign.center,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 1.h),
          Text(
            'Booking updates and account news will show up here.',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _NotificationsMessage extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _NotificationsMessage({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    // Kept scrollable so pull-to-refresh still works after a failure.
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async => onRetry(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: 20.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.w),
            child: Text(
              message.isEmpty ? 'Could not load notifications.' : message,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.textSecondary),
            ),
          ),
          SizedBox(height: 1.5.h),
          Center(child: TextButton(onPressed: onRetry, child: const Text('Retry'))),
        ],
      ),
    );
  }
}
