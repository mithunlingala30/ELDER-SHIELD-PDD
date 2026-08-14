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

  static const String keySmsSyncEnabled = 'sms_sync_enabled';
  static const String keySmsPromptShown = 'sms_sync_prompt_shown';

  String _syncKey() {
    final uid = AuthService().currentUser?.uid;
    return uid != null ? 'sms_sync_enabled_$uid' : keySmsSyncEnabled;
  }

  String _promptKey() {
    final uid = AuthService().currentUser?.uid;
    return uid != null ? 'sms_sync_prompt_shown_$uid' : keySmsPromptShown;
  }

  bool get isMonitoringActive => _isMonitoring;

  /// Checks if the elder has granted permission & enabled SMS sync
  Future<bool> isSyncEnabled() async {
    if (kIsWeb) return false;
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_syncKey()) ?? false;
  }

  /// Checks if the permission prompt has already been shown to this user
  Future<bool> isPromptShown() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_promptKey()) ?? false;
  }

  /// Sets whether the prompt has been shown
  Future<void> setPromptShown(bool shown) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_promptKey(), shown);
  }

  /// Prompts for runtime permission, enables sync, syncs all existing SMS, and starts live monitoring
  Future<bool> requestAndEnable(NotificationProvider notificationProvider) async {
    if (kIsWeb) return false;

    // Request permissions
    final smsStatus = await Permission.sms.request();
    await Permission.notification.request();

    if (!smsStatus.isGranted) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_syncKey(), false);
      return false;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_syncKey(), true);
    await prefs.setBool(_promptKey(), true);

    // Initial batch sync of messages to Firestore so guardian can see all history
    await syncAllSmsToFirestore();

    // Start real-time monitoring for future messages
    await _startMonitoringLoop(notificationProvider);
    return true;
  }

  /// Disables SMS sync and stops background monitoring
  Future<void> disableSync() async {
    stopMonitoring();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_syncKey(), false);
  }

  /// Cleans up state when the user logs out so next login prompts sync permission again
  Future<void> onUserLogout() async {
    stopMonitoring();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_syncKey());
    await prefs.remove(_promptKey());
    await prefs.remove(keySmsSyncEnabled);
    await prefs.remove(keySmsPromptShown);
  }

  /// Starts monitoring only if previously enabled by the user
  Future<void> startMonitoringAfterLogin(NotificationProvider notificationProvider) async {
    if (kIsWeb) return;
    final enabled = await isSyncEnabled();
    if (!enabled) return;

    final smsStatus = await Permission.sms.status;
    if (!smsStatus.isGranted) return;

    await _startMonitoringLoop(notificationProvider);
  }

  /// Legacy helper
  Future<void> startMonitoring(NotificationProvider notificationProvider) async {
    await startMonitoringAfterLogin(notificationProvider);
  }

  Future<void> _startMonitoringLoop(NotificationProvider notificationProvider) async {
    if (_isMonitoring) return;
    _isMonitoring = true;

    final prefs = await SharedPreferences.getInstance();
    final fiveMinutesAgo = DateTime.now().millisecondsSinceEpoch - (5 * 60 * 1000);
    _lastProcessedTimestamp = prefs.getInt('last_processed_sms_timestamp') ?? fiveMinutesAgo;

    // Check immediately
    await _checkNewSms(notificationProvider);

    // Check every 3 seconds for incoming SMS
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) async {
      await _checkNewSms(notificationProvider);
    });
  }

  /// Syncs all device SMS directly to Firestore for guardian visibility
  Future<void> syncAllSmsToFirestore() async {
    if (kIsWeb) return;
    final enabled = await isSyncEnabled();
    if (!enabled) return;
    final user = AuthService().currentUser;
    if (user == null) return;

    try {
      final messages = await _query.querySms(
        kinds: [SmsQueryKind.inbox],
        count: 200,
      );

      if (messages.isEmpty) return;

      final db = FirebaseFirestore.instance;
      final col = db.collection('users').doc(user.uid).collection('alerts');

      // Process in chunks of 400 (Firestore batch limit is 500)
      for (int i = 0; i < messages.length; i += 400) {
        final chunk = messages.sublist(i, (i + 400).clamp(0, messages.length));
        final batch = db.batch();
        for (final m in chunk) {
          final sender = (m.address != null && m.address!.isNotEmpty)
              ? m.address!
              : (m.sender != null && m.sender!.isNotEmpty ? m.sender! : 'Unknown');
          final body = m.body ?? '';
          if (body.isEmpty) continue;

          final score = SmsService.calculateRiskScore(sender, body);
          final risk = score >= 70 ? 'HIGH' : score >= 40 ? 'SUSPICIOUS' : 'SAFE';
          final docId = 'sms_${user.uid}_${m.id ?? (m.date?.millisecondsSinceEpoch ?? DateTime.now().millisecondsSinceEpoch)}';
          
          batch.set(col.doc(docId), {
            'elderId': user.uid,
            'sender': sender,
            'body': body,
            'timestamp': m.date ?? FieldValue.serverTimestamp(),
            'riskLevel': risk,
            'riskScore': score,
            'type': 'SMS',
            'status': risk == 'SAFE' ? 'SAFE' : 'UNREAD',
          }, SetOptions(merge: true));
        }
        await batch.commit();
      }
    } catch (_) {}
  }

  Future<void> _checkNewSms(NotificationProvider notificationProvider) async {
    try {
      final messages = await _query.querySms(
        kinds: [SmsQueryKind.inbox],
        count: 25,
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
        final sender = (m.address != null && m.address!.isNotEmpty)
            ? m.address!
            : (m.sender != null && m.sender!.isNotEmpty ? m.sender! : 'Unknown Sender');
        final body = m.body ?? '';

        if (body.isEmpty) continue;

        // Perform risk analysis
        final analysis = await SmsService.scanSms(
          sender: sender,
          message: body,
          elderUid: user?.uid ?? 'unknown',
        );

        final String riskLevel = (analysis['risk_level'] as String?)?.toUpperCase() ?? 'SAFE';

        // Trigger top-bar mobile status bar notification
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
    _timer = null;
    _isMonitoring = false;
  }
}

