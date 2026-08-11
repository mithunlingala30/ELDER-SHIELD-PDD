import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../theme/app_theme.dart';

enum NotificationCategory { alert, tip, system }

class NotificationModel {
  final String id;
  final String title;
  final String body;
  final String time;
  final NotificationCategory category;
  bool isRead;

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    required this.category,
    this.isRead = false,
  });

  Color get color {
    switch (category) {
      case NotificationCategory.alert: return AppColors.red;
      case NotificationCategory.tip: return AppColors.cyan;
      case NotificationCategory.system: return AppColors.green;
    }
  }

  IconData get icon {
    switch (category) {
      case NotificationCategory.alert: return Icons.warning_rounded;
      case NotificationCategory.tip: return Icons.menu_book_rounded;
      case NotificationCategory.system: return Icons.shield_rounded;
    }
  }
}

class NotificationProvider extends ChangeNotifier {
  final List<NotificationModel> _notifications = [
    NotificationModel(
      id: '1',
      title: 'HIGH-RISK SMS BLOCKED',
      body: 'Scam message was flagged and blocked',
      time: '2 minutes ago',
      category: NotificationCategory.alert,
    ),
    NotificationModel(
      id: '2',
      title: 'SUSPICIOUS LINK DETECTED',
      body: 'A malicious link was flagged as phishing',
      time: '18 minutes ago',
      category: NotificationCategory.alert,
    ),
    NotificationModel(
      id: '3',
      title: 'GUARDIAN ALERT SENT',
      body: 'Your guardian was notified of a threat',
      time: '20 minutes ago',
      category: NotificationCategory.system,
    ),
    NotificationModel(
      id: '4',
      title: 'New lesson available',
      body: 'How to spot UPI scams — 4 min read',
      time: '2 hours ago',
      category: NotificationCategory.tip,
      isRead: true,
    ),
  ];

  String _filter = 'All';
  String get filter => _filter;

  List<NotificationModel> get notifications {
    if (_filter == 'All') return _notifications;
    final cat = _filter == 'Alerts' ? NotificationCategory.alert : (_filter == 'Tips' ? NotificationCategory.tip : NotificationCategory.system);
    return _notifications.where((n) => n.category == cat).toList();
  }

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  void setFilter(String filter) {
    _filter = filter;
    notifyListeners();
  }

  void markAsRead(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notifications[index].isRead = true;
      notifyListeners();
    }
  }

  void markAllAsRead() {
    for (var n in _notifications) {
      n.isRead = true;
    }
    notifyListeners();
  }

  void addNotification(NotificationModel notification) {
    _notifications.insert(0, notification);
    notifyListeners();
    _showSystemNotification(notification);
  }

  // Local Notifications Setup
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/launcher_icon');
    const DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
    );
    await _localNotifications.initialize(initializationSettings);

    // Create high priority notification channel for Android top bar / status bar
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'eldershield_sms_alerts',
      'ElderShield SMS Scanner Alerts',
      description: 'Instant mobile top-bar notifications for incoming SMS security analysis',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
      showBadge: true,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    // Request notification permission on Android 13+ / iOS
    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  Future<void> showSmsNotification({
    required String sender,
    required String body,
    required String riskLevel,
  }) async {
    final String title;
    final String notificationBody;
    final NotificationCategory category;

    if (riskLevel == 'HIGH') {
      title = '🚨 HIGH RISK SMS DETECTED';
      notificationBody = 'From $sender: "$body"\nDo NOT click links or share OTP!';
      category = NotificationCategory.alert;
    } else if (riskLevel == 'SUSPICIOUS') {
      title = '⚠️ SUSPICIOUS SMS DETECTED';
      notificationBody = 'From $sender: "$body"';
      category = NotificationCategory.alert;
    } else {
      title = '🛡️ ElderShield SMS Scan';
      notificationBody = 'New SMS from $sender scanned — Message is Safe.';
      category = NotificationCategory.system;
    }

    final model = NotificationModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      body: notificationBody,
      time: 'Just now',
      category: category,
    );

    // Add to in-app notification center
    _notifications.insert(0, model);
    notifyListeners();

    // Post to mobile top bar / status bar
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'eldershield_sms_alerts',
      'ElderShield SMS Scanner Alerts',
      channelDescription: 'Notifications for incoming SMS security analysis',
      importance: Importance.max,
      priority: Priority.high,
      ticker: 'ElderShield SMS Alert',
      visibility: NotificationVisibility.public,
      color: Colors.red,
      ledColor: Colors.red,
      ledOnMs: 1000,
      ledOffMs: 500,
      playSound: true,
      enableVibration: true,
    );
    const NotificationDetails platformDetails =
        NotificationDetails(android: androidDetails);

    await _localNotifications.show(
      model.hashCode,
      title,
      notificationBody,
      platformDetails,
    );
  }

  Future<void> _showSystemNotification(NotificationModel n) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'eldershield_alerts',
      'ElderShield Alerts',
      channelDescription: 'Notifications for security threats and alerts',
      importance: Importance.max,
      priority: Priority.high,
      visibility: NotificationVisibility.public,
      color: Colors.red,
      ledColor: Colors.red,
      ledOnMs: 1000,
      ledOffMs: 500,
    );
    const NotificationDetails platformDetails = NotificationDetails(android: androidDetails);
    
    await _localNotifications.show(
      n.hashCode,
      n.title,
      n.body,
      platformDetails,
    );
  }
}
