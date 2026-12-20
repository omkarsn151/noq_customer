import 'package:flutter/material.dart';
import 'package:noq/features/bookings/data/booking_tone.dart';
import 'package:noq/features/notifications/data/app_notification.dart';
import 'package:noq/features/notifications/presentation/widgets/notification_tile.dart';
import 'package:sizer/sizer.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// Placeholder feed shaped like the loaded one while the first page loads.
class NotificationsLoadingWidget extends StatelessWidget {
  const NotificationsLoadingWidget({super.key});

  static final _placeholder = AppNotification(
    id: 'placeholder',
    type: 'placeholder',
    title: 'Notification title here',
    body: 'A notification body placeholder that runs onto a second line of text.',
    tone: BookingTone.info,
    isRead: true,
    createdAt: DateTime(2000),
  );

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(5.w, 1.h, 5.w, 2.h),
        itemCount: 8,
        separatorBuilder: (_, _) => SizedBox(height: 1.5.h),
        itemBuilder: (_, _) => NotificationTile(notification: _placeholder),
      ),
    );
  }
}
