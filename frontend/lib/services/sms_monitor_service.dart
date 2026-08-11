import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_sms_inbox/flutter_sms_inbox.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'auth_service.dart';
import 'sms_service.dart';
import 'notification_service.dart';

class SmsMonitorService {
  static final SmsMonitorService _instance = SmsMonitorService._internal();
  factory SmsMonitorService() => _instance;
  SmsMonitorService._internal();

  Timer? _timer;
  bool _isMonitoring = false;
  int _lastProcessedTimestamp = 0;
  final SmsQuery _query = SmsQuery();

  /// Starts listening for incoming SMS messages.
  /// When a new SMS is received on the phone, a mobile top-bar notification is posted instantly.
  Future<void> startMonitoring(NotificationProvider notificationProvider) async {
    if (_isMonitoring) return;
    if (kIsWeb) return; // Background SMS monitoring is for mobile Android/iOS

    // Request permissions
    final smsStatus = await Permission.sms.request();
    await Permission.notification.request();

    if (!smsStatus.isGranted) return;

    _isMonitoring = true;

    // Load last timestamp from SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    _lastProcessedTimestamp = prefs.getInt('last_processed_sms_timestamp') ??
        DateTime.now().millisecondsSinceEpoch;

    // Save current timestamp if first run so we monitor fresh incoming messages
    if (!prefs.containsKey('last_processed_sms_timestamp')) {
      await prefs.setInt('last_processed_sms_timestamp', _lastProcessedTimestamp);
    }

    // Check every 4 seconds for new SMS arrival
    _timer = Timer.periodic(const Duration(seconds: 4), (_) async {
      await _checkNewSms(notificationProvider);
    });
  }

  Future<void> _checkNewSms(NotificationProvider notificationProvider) async {
    try {
      final messages = await _query.querySms(
        kinds: [SmsQueryKind.inbox],
        count: 5,
      );

      if (messages.isEmpty) return;

      int maxSeenTimestamp = _lastProcessedTimestamp;
      final newMessages = <SmsMessage>[];

      for (final m in messages) {
        final smsTime = m.date?.millisecondsSinceEpoch ?? 0;
        if (smsTime > _lastProcessedTimestamp) {
          newMessages.add(m);
          if (smsTime > maxSeenTimestamp) {
            maxSeenTimestamp = smsTime;
          }
        }
      }

      if (newMessages.isEmpty) return;

      // Process new incoming SMS (oldest to newest)
      newMessages.sort((a, b) =>
          (a.date?.millisecondsSinceEpoch ?? 0).compareTo(b.date?.millisecondsSinceEpoch ?? 0));

      final user = AuthService().currentUser;

      for (final m in newMessages) {
        final sender = m.sender ?? 'Unknown Sender';
        final body = m.body ?? '';

        if (body.isEmpty) continue;

        // Perform risk analysis
        final analysis = await SmsService.scanSms(
          sender: sender,
          message: body,
          elderUid: user?.uid ?? 'unknown',
        );

        final String riskLevel = (analysis['risk_level'] as String?)?.toUpperCase() ?? 'SAFE';

        // Trigger top-bar mobile status bar notification!
        await notificationProvider.showSmsNotification(
          sender: sender,
          body: body,
          riskLevel: riskLevel,
        );

        final int riskScore = (analysis['risk_score'] as num?)?.toInt() ??
            SmsService.calculateRiskScore(sender, body);

        // Sync alert to Firestore if logged in
        if (user != null) {
          try {
            final docId = 'sms_${user.uid}_${m.id ?? (m.date?.millisecondsSinceEpoch ?? DateTime.now().millisecondsSinceEpoch)}';
            await FirebaseFirestore.instance
                .collection('users')
                .doc(user.uid)
                .collection('alerts')
                .doc(docId)
                .set({
              'elderId': user.uid,
              'sender': sender,
              'body': body,
              'timestamp': m.date ?? FieldValue.serverTimestamp(),
              'riskLevel': riskLevel,
              'riskScore': riskScore,
              'type': 'SMS',
              'status': riskLevel == 'SAFE' ? 'SAFE' : 'UNREAD',
            }, SetOptions(merge: true));
          } catch (_) {}
        }
      }

      // Update last processed timestamp
      _lastProcessedTimestamp = maxSeenTimestamp;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('last_processed_sms_timestamp', maxSeenTimestamp);
    } catch (_) {}
  }

  void stopMonitoring() {
    _timer?.cancel();
    _isMonitoring = false;
  }
}
