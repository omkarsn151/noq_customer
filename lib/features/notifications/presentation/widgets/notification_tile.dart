import 'package:flutter/material.dart';
import 'package:noq/core/utils/app_colors.dart';
import 'package:noq/features/bookings/presentation/widgets/booking_status_label.dart';
import 'package:noq/features/notifications/data/app_notification.dart';
import 'package:noq/features/notifications/presentation/notification_time.dart';
import 'package:sizer/sizer.dart';

/// One feed row. Title and body are printed as the server wrote them.
class NotificationTile extends StatelessWidget {
  static const unreadDotKey = Key('notification-unread-dot');

  final AppNotification notification;
  final VoidCallback? onTap;

  const NotificationTile({super.key, required this.notification, this.onTap});

  /// The tone decides the colour; the type only refines the icon. Unknown types
  /// keep the tone's icon, so a type added later never breaks the row.
  static IconData _iconFor(AppNotification n, IconData toneIcon) {
    final type = n.type;
    if (type == 'booking_completed' || type == 'review_left') return Icons.star_rounded;
    if (type.startsWith('account_')) return Icons.person_rounded;
    if (type.contains('reschedul') || type.contains('moved')) return Icons.event_repeat_rounded;
    return toneIcon;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final (toneIcon, color) = BookingStatusLabel.styleOf(notification.tone);
    final unread = !notification.isRead;

    return Material(
      color: unread ? AppColors.primaryLight : AppColors.background,
      borderRadius: BorderRadius.circular(3.w),
      child: InkWell(
        borderRadius: BorderRadius.circular(3.w),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(3.5.w),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 10.w,
                height: 10.w,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(_iconFor(notification, toneIcon), color: color, size: 16.sp),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        SizedBox(width: 2.w),
                        Text(
                          formatNotificationTime(notification.createdAt),
                          style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
                        ),
                        if (unread) ...[
                          SizedBox(width: 1.5.w),
                          Container(
                            key: unreadDotKey,
                            width: 2.w,
                            height: 2.w,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: 0.5.h),
                    Text(
                      notification.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
