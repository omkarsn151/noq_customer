import 'package:flutter/material.dart';
import 'package:noq/core/common/app_alert_dialog.dart';
import 'package:noq/core/services/notifications/notification_permission.dart';
import 'package:noq/core/services/notifications/push_token_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _softPromptShownKey = 'notif_soft_prompt_shown';

/// Asks the OS for permission and, if a token is now available, registers this device.
/// Refusal is a normal outcome and is not reported.
Future<void> enableNotifications() async {
  await requestNotificationPermission();
  await PushTokenService().registerCurrentDevice();
}

/// After a booking, explain why notifications help and ask once per install.
/// Skips the dialog when permission is already granted (e.g. Android below 13).
Future<void> maybeAskAfterBooking(BuildContext context) async {
  try {
    if (await isNotificationPermissionGranted()) {
      await PushTokenService().registerCurrentDevice();
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_softPromptShownKey) ?? false) return;
    await prefs.setBool(_softPromptShownKey, true);

    if (!context.mounted) return;
    final wantsNotifications = await AppAlertDialog.show(
      context,
      icon: Icons.notifications_active_rounded,
      title: 'Stay updated',
      message: 'Get notified when the shop confirms your booking?',
      primaryLabel: 'Notify me',
      secondaryLabel: 'Not now',
    );

    if (wantsNotifications) await enableNotifications();
  } catch (e) {
    debugPrint('Notification opt-in skipped: $e');
  }
}
