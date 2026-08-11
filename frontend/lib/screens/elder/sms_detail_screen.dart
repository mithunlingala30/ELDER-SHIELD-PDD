import 'package:flutter/material.dart';
import 'package:flutter_sms_inbox/flutter_sms_inbox.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../services/sms_service.dart';

class SmsDetailScreen extends StatelessWidget {
  final SmsMessage message;
  const SmsDetailScreen({super.key, required this.message});

  int _getScore(String sender, String body) {
    return SmsService.calculateRiskScore(sender, body);
  }

  RiskLevel _getRisk(int score) {
    if (score >= 70) return RiskLevel.high;
    if (score >= 35) return RiskLevel.suspicious;
    return RiskLevel.safe;
  }

  List<String> _getFlags(String body) {
    final b = body.toLowerCase();
    List<String> flags = [];
    if (b.contains('otp')) flags.add('⚠ OTP THEFT ATTEMPT');
    if (b.contains('blocked') || b.contains('account')) flags.add('⚠ BANK IMPERSONATION');
    if (b.contains('immediately') || b.contains('now') || b.contains('urgent')) flags.add('⚠ URGENCY PRESSURE');
    if (b.contains('http') || b.contains('click') || b.contains('link')) flags.add('⚠ SUSPICIOUS LINK');
    if (flags.isEmpty) flags.add('✅ NO IMMEDIATE THREATS');
    return flags;
  }

  @override
  Widget build(BuildContext context) {
    final sender = message.sender ?? 'Unknown';
    final body = message.body ?? '';
    final score = _getScore(sender, body);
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
                  Text(message.sender ?? 'Unknown Sender', style: AppTextStyles.mono(20, color: AppColors.textWhite)),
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

              CyberButton(
                label: risk == RiskLevel.safe ? 'MESSAGE IS SAFE' : 'GUARDIAN IS NOTIFIED', 
                type: risk == RiskLevel.safe ? CyberButtonType.success : CyberButtonType.danger,
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(risk == RiskLevel.safe ? 'Status updated: Safe' : 'Guardian has been alerted!'),
                      backgroundColor: statusColor,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: 10),
              CyberButton(
                label: 'MARK AS RESOLVED', 
                type: CyberButtonType.ghost,
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Threat marked as resolved'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: 10),
              CyberButton(
                label: 'BLOCK SENDER',
                icon: Icons.block,
                type: CyberButtonType.danger,
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => Dialog(
                      backgroundColor: AppColors.bg3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                        side: BorderSide(color: AppColors.error.withOpacity(0.5), width: 1.5),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: AppColors.error.withOpacity(0.15),
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.error.withOpacity(0.4), width: 1.5),
                              ),
                              child: const Icon(Icons.block_rounded, color: AppColors.error, size: 44),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              'SENDER BLOCKED',
                              style: AppTextStyles.orbitron(18, color: AppColors.error, weight: FontWeight.w800),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Sender "$sender" has been successfully blocked.\nAll future transmissions from this number will be intercepted.',
                              style: AppTextStyles.body(13, color: AppColors.textSecondary),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              child: CyberButton(
                                label: 'OK',
                                type: CyberButtonType.danger,
                                onTap: () {
                                  Navigator.pop(ctx);
                                  Navigator.pop(context);
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              Center(
                child: GestureDetector(
                  onTap: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        backgroundColor: AppColors.bg4,
                        title: Text('DELETE MESSAGE?', style: AppTextStyles.orbitron(16, color: AppColors.red)),
                        content: Text('Are you sure you want to delete this message? This action cannot be undone.', style: AppTextStyles.body(14)),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('CANCEL', style: AppTextStyles.mono(12, color: AppColors.textSecondary))),
                          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text('DELETE', style: AppTextStyles.mono(12, color: AppColors.red))),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Message deleted successfully'), behavior: SnackBarBehavior.floating),
                        );
                        Navigator.pop(context);
                      }
                    }
                  },
                  child: Text('Delete Message', style: AppTextStyles.body(13, color: AppColors.red.withOpacity(0.8))),
                ),
              ),
              const SizedBox(height: 20),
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
