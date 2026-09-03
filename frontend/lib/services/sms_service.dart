import 'dart:convert';
import 'package:http/http.dart' as http;

class SmsService {
  // Live Render backend URL for predictions and ML scanning
  static const String _baseUrl = 'https://my-backend-s9nw.onrender.com';

  /// Calculates a deterministic risk score (0–100) for a given SMS message.
  /// Mirrors the backend sms.py scoring exactly so mobile and web always show the same score.
  static int calculateRiskScore(String sender, String body) {
    final msg = body.toLowerCase();
    final senderUpper = sender.toUpperCase();
    int score = 0;

    // OTP theft — +45 (matches backend)
    const otpWords = [
      'share otp', 'send otp', 'otp to verify', 'otp to restore',
      'otp to activate', 'share your otp', 'enter otp',
      'verify otp', 'provide otp', 'give otp', 'submit otp',
      'otp immediately', 'otp now', 'otp to unblock', 'otp to unlock',
      'otp to continue',
    ];
    for (final w in otpWords) {
      if (msg.contains(w)) { score += 45; break; }
    }

    // Bank impersonation — +35 (matches backend)
    const bankWords = [
      'account blocked', 'account suspended', 'account will be blocked',
      'account will be suspended', 'kyc expired', 'kyc expiry',
      'kyc update', 'kyc verification', 'verify account',
      'update aadhar', 'link aadhar', 'click to unblock',
      'account permanently', 'permanently blocked', 'permanently suspended',
      'sbi account', 'hdfc account', 'icici account', 'axis account',
      'your bank account', 'banking account', 'net banking',
      'debit card blocked', 'credit card blocked', 'card blocked',
      'account will be closed', 'bank account blocked',
    ];
    for (final w in bankWords) {
      if (msg.contains(w)) { score += 35; break; }
    }

    // Urgency pressure — +20 for 2+, +12 for 1 (matches backend)
    const urgencyWords = [
      'immediately', 'urgent', 'within 24 hours', 'within 24 hrs',
      'or your account', 'will be blocked', 'action required',
      'last warning', 'final warning', 'expires today',
      'act now', 'do not ignore', 'asap', 'right now',
      'within 2 hours', 'within 1 hour', 'before midnight',
      'limited time', 'expires soon', 'time sensitive',
    ];
    final urgencyCount = urgencyWords.where((w) => msg.contains(w)).length;
    if (urgencyCount >= 2) {
      score += 20;
    } else if (urgencyCount == 1) {
      score += 12;
    }

    // Fraud call number — +20 (matches backend)
    const callFraudWords = [
      'call us at', 'call now', 'call immediately',
      'call 080', 'call 090', 'call 070', 'call 1800',
      'helpline', 'call our', 'ring us', 'call back',
      'contact us at', 'call this number',
    ];
    for (final w in callFraudWords) {
      if (msg.contains(w)) { score += 20; break; }
    }

    // Phishing link — +20 (matches backend)
    const linkWords = [
      'bit.ly', 'tinyurl', 'cutt.ly', 'ow.ly', 'rb.gy',
      'click here', 'visit now', 'http://', 'https://', 'tap here',
      'open link', 'follow link', 'verify link', 'www.', '.in/', '.com/', '.org/',
    ];
    for (final w in linkWords) {
      if (msg.contains(w)) { score += 20; break; }
    }

    // Prize scam — +25 (matches backend)
    const prizeWords = [
      'you have won', 'you won', 'winner', 'congratulations',
      'claim prize', 'claim your prize', 'free gift',
      'lucky draw', 'selected', 'reward', 'cash prize',
      '₹50,000', '₹1,00,000', '₹25,000', 'lakh prize',
      'lottery', 'jackpot', 'bumper prize',
    ];
    for (final w in prizeWords) {
      if (msg.contains(w)) { score += 25; break; }
    }

    // Personal info request — +15 (matches backend)
    const personalInfoWords = [
      'share your', 'send your', 'provide your',
      'account number', 'card number', 'cvv',
      'pin number', 'password', 'username',
      'aadhar number', 'pan number', 'date of birth',
      'mother name', 'father name',
    ];
    for (final w in personalInfoWords) {
      if (msg.contains(w)) { score += 15; break; }
    }

    // Spoofed bank sender — +10 if also high risk (matches backend)
    const spoofedBankSenders = [
      'VM-SBI', 'VM-HDFC', 'VM-ICICI', 'VM-AXIS',
      'TM-SBI', 'TM-HDFC', 'BK-SBI', 'BK-HDFC',
    ];
    final isSpoofed = spoofedBankSenders.any((s) => senderUpper.startsWith(s));
    if (isSpoofed && score > 30) score += 10;

    // Unknown numeric sender — +8 (matches backend)
    const trustedPrefixes = ['AD-', 'BZ-', 'JD-', 'CP-', 'AM-'];
    final isTrusted = trustedPrefixes.any((p) => senderUpper.startsWith(p));
    final isNumeric = RegExp(r'^\+?[0-9 ]+$').hasMatch(sender);
    if (!isTrusted && !isSpoofed && isNumeric) score += 8;

    return score.clamp(0, 100);
  }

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
    const prizeWords = [
      'won',
      'prize',
      'lucky',
      'claim',
      'congratulations',
      '₹'
    ];
    const bankWords = ['blocked', 'suspended', 'kyc', 'verify account'];
    const urgencyWords = ['immediately', 'urgent', 'within 24', 'last warning'];

    for (final w in otpWords) {
      if (msg.contains(w)) {
        score += 40;
        flags.add('OTP THEFT ATTEMPT');
        break;
      }
    }
    for (final w in prizeWords) {
      if (msg.contains(w)) {
        score += 25;
        flags.add('PRIZE SCAM PATTERN');
        break;
      }
    }
    for (final w in bankWords) {
      if (msg.contains(w)) {
        score += 30;
        flags.add('BANK IMPERSONATION');
        break;
      }
    }
    for (final w in urgencyWords) {
      if (msg.contains(w)) {
        score += 15;
        flags.add('URGENCY PRESSURE');
        break;
      }
    }
    if (msg.contains('http://')) {
      score += 20;
      flags.add('INSECURE LINK');
    }

    score = score.clamp(0, 100);
    final level = score >= 70
        ? 'HIGH'
        : score >= 40
            ? 'SUSPICIOUS'
            : 'SAFE';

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
