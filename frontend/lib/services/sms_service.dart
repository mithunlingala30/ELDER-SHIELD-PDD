import 'dart:convert';
import 'package:http/http.dart' as http;

class SmsService {
  // Replace with your backend URL after deployment
  static const String _baseUrl = 'https://elder-api.onrender.com/';

  /// Sends SMS to backend for fraud analysis.
  /// Returns a map with risk_score, risk_level, flags, recommendation.
  static Future<Map<String, dynamic>> scanSms({
    required String sender,
    required String message,
    required String elderUid,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/sms/scan'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'sender': sender,
          'message': message,
          'elder_uid': elderUid,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return _localFallback(sender, message);
      }
    } catch (_) {
      // If backend is unreachable, run local fallback
      return _localFallback(sender, message);
    }
  }

  /// Local keyword-based fallback when backend is offline
  static Map<String, dynamic> _localFallback(String sender, String message) {
    final msg = message.toLowerCase();
    int score = 0;
    final flags = <String>[];

    const otpWords = ['otp', 'share otp', 'send otp', 'enter otp'];
    const prizeWords = ['won', 'prize', 'lucky', 'claim', 'congratulations', '₹'];
    const bankWords = ['blocked', 'suspended', 'kyc', 'verify account'];
    const urgencyWords = ['immediately', 'urgent', 'within 24', 'last warning'];

    for (final w in otpWords) {
      if (msg.contains(w)) { score += 40; flags.add('OTP THEFT ATTEMPT'); break; }
    }
    for (final w in prizeWords) {
      if (msg.contains(w)) { score += 25; flags.add('PRIZE SCAM PATTERN'); break; }
    }
    for (final w in bankWords) {
      if (msg.contains(w)) { score += 30; flags.add('BANK IMPERSONATION'); break; }
    }
    for (final w in urgencyWords) {
      if (msg.contains(w)) { score += 15; flags.add('URGENCY PRESSURE'); break; }
    }
    if (msg.contains('http://')) { score += 20; flags.add('INSECURE LINK'); }

    score = score.clamp(0, 100);
    final level = score >= 70 ? 'HIGH' : score >= 40 ? 'SUSPICIOUS' : 'SAFE';

    return {
      'risk_score': score,
      'risk_level': level,
      'flags': flags,
      'recommendation': level == 'HIGH'
          ? 'Do NOT share OTP or click any link.'
          : level == 'SUSPICIOUS'
              ? 'Be careful with this message.'
              : 'This message appears safe.',
      'offline': true,
    };
  }

  /// Scan a URL for phishing
  static Future<Map<String, dynamic>> scanLink({
    required String url,
    required String elderUid,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/links/scan'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'url': url, 'elder_uid': elderUid}),
      );
      if (response.statusCode == 200) return jsonDecode(response.body);
    } catch (_) {}

    // Local fallback
    final suspicious = ['bit.ly', 'tinyurl', 'cutt.ly', 'ow.ly', 'http://'];
    final isDangerous = suspicious.any((s) => url.contains(s));
    return {
      'risk_level': isDangerous ? 'DANGEROUS' : 'SAFE',
      'message': isDangerous
          ? 'This link looks suspicious. Do not open it.'
          : 'This link appears safe.',
      'offline': true,
    };
  }

  /// Trigger SOS alert
  static Future<bool> triggerSos({
    required String elderUid,
    double? latitude,
    double? longitude,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/sos/trigger'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'elder_uid': elderUid,
          if (latitude != null) 'latitude': latitude,
          if (longitude != null) 'longitude': longitude,
        }),
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
