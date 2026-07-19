import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';
import 'package:medicine_reminder/core/di/service_locator.dart';
import 'package:medicine_reminder/core/services/local_storage.dart';

import '../router/app_router.dart';
import '../router/route_names.dart';
import '../theme/app_palette.dart';

@pragma('vm:entry-point')
Future<void> onBackgroundNotificationReceived(
  ReceivedNotification notification,
) async {
  // Background handler — does nothing heavy, just ensures delivery
}

class NotificationService {
  static const String _keyDoseReminders = 'notification_dose_reminders';
  static const String _keyRefillReminders = 'notification_refill_reminders';
  static const String _keyDailySummary = 'notification_daily_summary';

  static bool get doseRemindersEnabled =>
      sl<LocalStorageService>().getBool(_keyDoseReminders) ?? true;

  static bool get refillRemindersEnabled =>
      sl<LocalStorageService>().getBool(_keyRefillReminders) ?? true;

  static bool get dailySummaryEnabled =>
      sl<LocalStorageService>().getBool(_keyDailySummary) ?? false;

  static Future<void> setDoseRemindersEnabled(bool value) async {
    await sl<LocalStorageService>().setBool(_keyDoseReminders, value);
  }

  static Future<void> setRefillRemindersEnabled(bool value) async {
    await sl<LocalStorageService>().setBool(_keyRefillReminders, value);
  }

  static Future<void> setDailySummaryEnabled(bool value) async {
    await sl<LocalStorageService>().setBool(_keyDailySummary, value);
  }

  static Future<void> initialize() async {
    await AwesomeNotifications().initialize(
      null,
      [
        NotificationChannel(
          channelKey: 'daily_reminders',
          channelName: 'Daily Reminders',
          channelDescription: 'Notifications for your daily routines',
          defaultColor: AppPalette.primary500,
          ledColor: Colors.white,
          importance: NotificationImportance.High,
        ),
        NotificationChannel(
          channelKey: 'streak_alerts',
          channelName: 'Achievement Streaks',
          channelDescription: 'Alerts when you are close to a new record',
          defaultColor: Colors.redAccent,
          ledColor: Colors.white,
          importance: NotificationImportance.Default,
        ),
      ],
      debug: false,
    );

    await AwesomeNotifications().isNotificationAllowed().then((isAllowed) {
      if (!isAllowed) {
        AwesomeNotifications().requestPermissionToSendNotifications();
      }
    });

    _setupListeners();
  }

  static void _setupListeners() {
    AwesomeNotifications().setListeners(
      onActionReceivedMethod: _onActionReceived,
    );
  }

  @pragma('vm:entry-point')
  static Future<void> _onActionReceived(ReceivedAction received) async {
    AppRouter.navigatorKey.currentState?.pushNamed(RouteNames.notifications);
  }

  static Future<void> showNotification({
    required String title,
    required String body,
    String? channelKey,
    Map<String, String>? payload,
  }) async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
        channelKey: channelKey ?? 'daily_reminders',
        title: title,
        body: body,
        payload: payload,
      ),
    );
  }

  static Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
    Map<String, String>? payload,
  }) async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: id,
        channelKey: 'daily_reminders',
        title: title,
        body: body,
        notificationLayout: NotificationLayout.Default,
        payload: payload,
      ),
      schedule: NotificationCalendar(
        hour: hour,
        minute: minute,
        second: 0,
        millisecond: 0,
        repeats: true,
      ),
    );
  }

  static Future<void> cancelAll() async {
    await AwesomeNotifications().cancelAll();
  }

  static Future<void> cancel(int id) async {
    await AwesomeNotifications().cancel(id);
  }
}