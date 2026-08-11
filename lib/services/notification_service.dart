import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/food_item.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;

  // Track already notified items today to prevent repeated duplicate popups
  final Set<String> _sentNotificationKeys = {};

  Future<void> init() async {
    if (_isInitialized) return;

    tz.initializeTimeZones();

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Handle notification click if needed
      },
    );

    // Request notification permissions for Android 13+ and Exact Alarms
    await _requestPermissions();

    _isInitialized = true;
  }

  Future<void> _requestPermissions() async {
    if (await Permission.notification.isDenied) {
      await Permission.notification.request();
    }
    if (await Permission.scheduleExactAlarm.isDenied) {
      await Permission.scheduleExactAlarm.request();
    }
  }

  Future<void> showExpiryWarningNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    await init();

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'lensa_dapur_expiry_channel',
      'Peringatan Kadaluarsa Lensa Dapur',
      channelDescription: 'Notifikasi peringatan bahan makanan di kulkas yang hampir kadaluarsa',
      importance: Importance.max,
      priority: Priority.high,
      ticker: 'Peringatan Kadaluarsa',
      icon: '@mipmap/ic_launcher',
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
    );

    await _notificationsPlugin.show(
      id,
      title,
      body,
      notificationDetails,
    );
  }

  /// Schedules an OS-level background alarm notification that will fire even when the app is closed/terminated!
  Future<void> scheduleBackgroundExpiryNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    bool repeatEvery24Hours = false,
  }) async {
    await init();

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'lensa_dapur_expiry_channel',
      'Peringatan Kadaluarsa Lensa Dapur',
      channelDescription: 'Notifikasi peringatan bahan makanan di kulkas yang hampir kadaluarsa',
      importance: Importance.max,
      priority: Priority.high,
      ticker: 'Peringatan Kadaluarsa',
      icon: '@mipmap/ic_launcher',
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
    );

    final tzScheduledDate = tz.TZDateTime.from(scheduledDate, tz.local);

    // If scheduled date is in the past, adjust to future time
    if (tzScheduledDate.isBefore(tz.TZDateTime.now(tz.local))) return;

    try {
      await _notificationsPlugin.zonedSchedule(
        id,
        title,
        body,
        tzScheduledDate,
        notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: repeatEvery24Hours ? DateTimeComponents.time : null,
      );
    } catch (_) {
      try {
        await _notificationsPlugin.zonedSchedule(
          id,
          title,
          body,
          tzScheduledDate,
          notificationDetails,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: repeatEvery24Hours ? DateTimeComponents.time : null,
        );
      } catch (_) {}
    }
  }

  /// Checks inventory items and schedules notifications.
  /// Triggers immediate warnings and registers 24-hour recurring OS alarms (works even when app is closed).
  Future<void> checkAndNotifyExpiringItems(
    List<FoodItem> items, {
    int warningDaysThreshold = 3,
  }) async {
    await init();
    final now = DateTime.now();
    final dateKey = "${now.year}-${now.month}-${now.day}";

    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      final differenceInDays = item.expireDate.difference(now).inDays;

      // 1. Immediate Notification if already expiring <= threshold
      if (differenceInDays <= warningDaysThreshold && differenceInDays >= -1) {
        final notifKey = "${item.id}_${differenceInDays}_$dateKey";
        if (!_sentNotificationKeys.contains(notifKey)) {
          _sentNotificationKeys.add(notifKey);
          final notifId = item.id.hashCode.abs();
          String message;
          if (differenceInDays <= 0) {
            message = '⚠️ BAHAN KADALUARSA HARI INI! "${item.name}" harus segera diolah atau diselamatkan!';
          } else {
            message = '⏰ PERINGATAN KADALUARSA! "${item.name}" tinggal $differenceInDays hari lagi kadaluarsa. Buka Lensa Dapur untuk ide resep AI!';
          }

          await showExpiryWarningNotification(
            id: notifId,
            title: '🚨 Lensa Dapur Expiry Alert',
            body: message,
          );
        }
      }

      // 2. Schedule Future 24-Hour Background OS Notifications (works even when app is CLOSED!)
      final notifIdBase = item.id.hashCode.abs();
      final warningDate = item.expireDate.subtract(Duration(days: warningDaysThreshold));
      final targetNotificationDate = warningDate.isBefore(now) ? now.add(const Duration(hours: 24)) : warningDate;

      String bgMessage = '⏰ PERINGATAN KADALUARSA! "${item.name}" mendekati masa kadaluarsa. Buka Lensa Dapur untuk rekomendasi resep AI!';

      await scheduleBackgroundExpiryNotification(
        id: notifIdBase + 1000,
        title: '🚨 Lensa Dapur Expiry Alert',
        body: bgMessage,
        scheduledDate: targetNotificationDate,
        repeatEvery24Hours: true, // Repeats every 24 hours automatically in Android OS
      );
    }
  }
}
