import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../../core/utils/dates.dart';
import '../../core/utils/money.dart';
import '../models/app_models.dart';

class NotificationService {
  NotificationService._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const String _channelId = 'subscription_reminders_v1';
  static const String _channelName = 'Напоминания о подписках';
  static const String _channelDescription =
      'Напоминания о будущих списаниях подписок';
  static const String _payloadPrefix = 'subscription_reminder|';

  static bool _initialized = false;

  static const AndroidNotificationDetails _androidDetails =
      AndroidNotificationDetails(
    _channelId,
    _channelName,
    channelDescription: _channelDescription,
    importance: Importance.high,
    priority: Priority.high,
  );

  static const DarwinNotificationDetails _darwinDetails =
      DarwinNotificationDetails(
    presentAlert: true,
    presentBadge: true,
    presentSound: true,
  );

  static const NotificationDetails _notificationDetails = NotificationDetails(
    android: _androidDetails,
    iOS: _darwinDetails,
  );

  static Future<void> init({String? initialTimezone}) async {
    if (_initialized) {
      if (initialTimezone != null) {
        setTimezone(initialTimezone);
      }
      return;
    }

    tz.initializeTimeZones();
    setTimezone(initialTimezone ?? UserSettings.defaults.timezone);

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );

    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (response) {
        debugPrint('Notification tapped: ${response.payload}');
      },
    );

    _initialized = true;
  }

  static void setTimezone(String timezone) {
    try {
      tz.setLocalLocation(tz.getLocation(timezone));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation(UserSettings.defaults.timezone));
    }
  }

  static Future<bool> requestPermissions() async {
    await init();

    final androidGranted = await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    final iosGranted = await _plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );

    return androidGranted ?? iosGranted ?? true;
  }

  static Future<void> showTestNotification() async {
    await init();

    await _plugin.show(
      id: DateTime.now().millisecondsSinceEpoch.remainder(2147483647),
      title: 'Уведомления работают',
      body: 'Теперь приложение сможет напоминать о списаниях подписок.',
      notificationDetails: _notificationDetails,
      payload: 'test_notification',
    );
  }

  static Future<int> pendingSubscriptionReminderCount() async {
    await init();

    final pending = await _plugin.pendingNotificationRequests();
    return pending
        .where((item) => item.payload?.startsWith(_payloadPrefix) ?? false)
        .length;
  }

  static Future<void> cancelSubscriptionReminders() async {
    await init();

    final pending = await _plugin.pendingNotificationRequests();

    for (final item in pending) {
      if (item.payload?.startsWith(_payloadPrefix) ?? false) {
        await _plugin.cancel(id: item.id);
      }
    }
  }

  static Future<int> scheduleSubscriptionReminders({
    required List<Subscription> subscriptions,
    required UserSettings settings,
  }) async {
    await init(initialTimezone: settings.timezone);
    await cancelSubscriptionReminders();

    final offsets = _enabledReminderOffsets(settings);
    if (offsets.isEmpty) return 0;

    var scheduledCount = 0;
    final activeSubscriptions = subscriptions.where((item) => item.isActive);

    for (final subscription in activeSubscriptions) {
      if (!subscription.nextPaymentDate.isAfter(DateTime.now())) {
        continue;
      }

      for (final daysBefore in offsets) {
        final scheduledDate = _reminderDate(
          paymentDate: subscription.nextPaymentDate,
          daysBefore: daysBefore,
        );

        if (scheduledDate == null) continue;

        await _plugin.zonedSchedule(
          id: _notificationId(subscription.id, daysBefore),
          title: 'Скоро списание',
          body: _notificationBody(subscription, daysBefore),
          scheduledDate: scheduledDate,
          notificationDetails: _notificationDetails,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: '$_payloadPrefix${subscription.id}|$daysBefore',
        );

        scheduledCount += 1;
      }
    }

    return scheduledCount;
  }

  static List<int> _enabledReminderOffsets(UserSettings settings) {
    final result = <int>[];

    if (settings.notify7Days) result.add(7);
    if (settings.notify3Days) result.add(3);
    if (settings.notify1Day) result.add(1);

    return result;
  }

  static tz.TZDateTime? _reminderDate({
    required DateTime paymentDate,
    required int daysBefore,
  }) {
    final localPaymentDate = DateTime(
      paymentDate.year,
      paymentDate.month,
      paymentDate.day,
    );

    final reminderDay = localPaymentDate.subtract(Duration(days: daysBefore));

    var scheduledDate = tz.TZDateTime(
      tz.local,
      reminderDay.year,
      reminderDay.month,
      reminderDay.day,
      9,
    );

    final now = tz.TZDateTime.now(tz.local);

    if (scheduledDate.isBefore(now)) {
      final isReminderDueToday = scheduledDate.year == now.year &&
          scheduledDate.month == now.month &&
          scheduledDate.day == now.day;

      if (!isReminderDueToday) return null;

      scheduledDate = now.add(const Duration(seconds: 10));
    }

    return scheduledDate;
  }

  static String _notificationBody(Subscription subscription, int daysBefore) {
    String daysLabel;
    if (daysBefore == 1) {
      daysLabel = 'завтра';
    } else if (daysBefore == 3) {
      daysLabel = 'через 3 дня';
    } else if (daysBefore == 7) {
      daysLabel = 'через 7 дней';
    } else {
      daysLabel = 'через $daysBefore дн.';
    }

    return '$daysLabel списание ${subscription.title}: '
        '${rub(subscription.price)} · ${formatDate(subscription.nextPaymentDate)}';
  }

  static int _notificationId(String subscriptionId, int daysBefore) {
    final raw = '$_channelId|$subscriptionId|$daysBefore'.hashCode;
    return raw.abs() % 2147483647;
  }
}
