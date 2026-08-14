import 'package:flutter/material.dart';
import 'package:flutter_sms_inbox/flutter_sms_inbox.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../services/sms_service.dart';

class SmsDetailScreen extends StatelessWidget {
  final SmsMessage message;
  final int? riskScore;
  const SmsDetailScreen({super.key, required this.message, this.riskScore});

  String _senderOf(SmsMessage m) {
    if (m.address != null && m.address!.isNotEmpty) return m.address!;
    if (m.sender != null && m.sender!.isNotEmpty) return m.sender!;
    return 'Unknown Sender';
  }

  int _getScore(String sender, String body) {
    return SmsService.calculateRiskScore(sender, body);
  }

  RiskLevel _getRisk(int score) {
    if (score >= 70) return RiskLevel.high;
    if (score >= 40) return RiskLevel.suspicious;
    return RiskLevel.safe;
  }

  List<String> _getFlags(String body) {
    final b = body.toLowerCase();
    List<String> flags = [];
    if (b.contains('otp')) flags.add('⚠ OTP THEFT ATTEMPT');
    if (b.contains('blocked') || b.contains('account') || b.contains('kyc')) flags.add('⚠ BANK IMPERSONATION');
    if (b.contains('immediately') || b.contains('now') || b.contains('urgent') || b.contains('today') || b.contains('hours') || b.contains('hrs')) flags.add('⚠ URGENCY PRESSURE');
    if (b.contains('http') || b.contains('click') || b.contains('link') || b.contains('.in') || b.contains('.com') || b.contains('www.')) flags.add('⚠ SUSPICIOUS LINK');
    if (b.contains('won') || b.contains('prize') || b.contains('winner') || b.contains('congratulations') || b.contains('reward')) flags.add('⚠ REWARD / PRIZE');
    if (flags.isEmpty) flags.add('✅ NO IMMEDIATE THREATS');
    return flags;
  }

  @override
  Widget build(BuildContext context) {
    final sender = _senderOf(message);
    final body = message.body ?? '';
    final score = riskScore ?? _getScore(sender, body);
    final risk = _getRisk(score);
    final flags = _getFlags(body);
    Color statusColor = risk == RiskLevel.high ? AppColors.red : risk == RiskLevel.suspicious ? AppColors.amber : AppColors.green;
    Color statusBg = risk == RiskLevel.high ? AppColors.redDark : risk == RiskLevel.suspicious ? AppColors.amberDark : AppColors.greenDark;

    return Scaffold(
      backgroundColor: AppColors.bg2,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.textWhite), onPressed: () => Navigator.pop(context)),
                Text('SMS ANALYSIS', style: AppTextStyles.orbitron(18, weight: FontWeight.w700)),
              ]),
              const SizedBox(height: 16),

              // Threat header card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: statusColor.withOpacity(0.5)),
                  boxShadow: [BoxShadow(color: statusColor.withOpacity(0.2), blurRadius: 20)],
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(risk == RiskLevel.high ? 'THREAT DETECTED' : risk == RiskLevel.suspicious ? 'SUSPICIOUS ACTIVITY' : 'SYSTEM SECURE', 
                    style: AppTextStyles.orbitron(12, color: statusColor)),
                  const SizedBox(height: 6),
                  Text(sender, style: AppTextStyles.mono(20, color: AppColors.textWhite)),
                  Text('${message.date != null ? message.date.toString().substring(0, 16) : "Today"}', style: AppTextStyles.mono(11, color: AppColors.textMuted)),
                ]),
              ),
              const SizedBox(height: 16),

              // Full SMS
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.bg1,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.cyan.withOpacity(0.3)),
                ),
                child: Text(
                  message.body ?? "No content",
                  style: AppTextStyles.mono(14, color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: 24),

              // Risk Score
              Center(child: RiskScoreCircle(score: score, size: 140)),
              const SizedBox(height: 24),

              // Threat flags
              Text('THREAT FLAGS', style: AppTextStyles.orbitron(12, color: AppColors.textSecondary)),
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 8, children: flags.map((f) => _FlagChip(f, color: statusColor)).toList()),
              const SizedBox(height: 20),

              // AI analysis
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.bg4,
                  borderRadius: BorderRadius.circular(12),
                  border: Border(left: BorderSide(color: statusColor, width: 3)),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('WHY THIS IS RATED ${risk.toString().split('.').last.toUpperCase()}', style: AppTextStyles.orbitron(11, color: statusColor)),
                  const SizedBox(height: 8),
                  Text(
                    risk == RiskLevel.high 
                      ? 'This message contains strong indicators of a scam, such as asking for sensitive information (OTP) or account blocking threats. Legitimate banks will never ask for such details via SMS.'
                      : risk == RiskLevel.suspicious
                        ? 'The presence of links or urgency keywords makes this message suspicious. Avoid clicking any links from unknown senders.'
                        : 'No malicious patterns were detected in this message. However, always remain cautious when sharing any information.',
                    style: AppTextStyles.body(13, color: AppColors.textSecondary)),
                ]),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _FlagChip extends StatelessWidget {
  final String label;
  final Color color;
  const _FlagChip(this.label, {required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(label, style: AppTextStyles.orbitron(10, color: color)),
    );
  }
}
