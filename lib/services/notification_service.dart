import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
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

    // Request notification permission for Android 13+
    await _requestPermissions();

    _isInitialized = true;
  }

  Future<void> _requestPermissions() async {
    if (await Permission.notification.isDenied) {
      await Permission.notification.request();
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

  /// Checks inventory items and triggers notifications for items where daysRemaining <= warningDaysThreshold.
  /// Prevents repeating duplicate notifications for items already notified today.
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

      // Notify if days remaining is <= threshold and item is not expired more than 7 days ago
      if (differenceInDays <= warningDaysThreshold && differenceInDays >= -1) {
        final notifKey = "${item.id}_${differenceInDays}_$dateKey";
        if (_sentNotificationKeys.contains(notifKey)) {
          // Already notified today for this item status, skip duplicate!
          continue;
        }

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
  }
}
