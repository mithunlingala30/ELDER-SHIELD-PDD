import 'package:flutter/material.dart';
import 'package:flutter_sms_inbox/flutter_sms_inbox.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../services/auth_service.dart';
import '../../services/sms_service.dart';
import 'sms_detail_screen.dart';

import '../../widgets/web_layout_wrapper.dart';

class SmsInboxScreen extends StatefulWidget {
  const SmsInboxScreen({super.key});
  @override
  State<SmsInboxScreen> createState() => _SmsInboxScreenState();
}

class _SmsInboxScreenState extends State<SmsInboxScreen> {
  String _filter = 'All';
  final _filters = ['All', 'High Risk', 'Suspicious', 'Safe'];
  final TextEditingController _searchCtrl = TextEditingController();
  final SmsQuery _query = SmsQuery();
  SmsMessage? _selectedSms;

  @override
  void initState() {
    super.initState();
    _trySyncDeviceSms();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  /// Attempts to read local device SMS (on mobile) and sync them to Firestore.
  /// Safely catches any errors if running on Web/Chrome or unsupported platform.
  Future<void> _trySyncDeviceSms() async {
    final user = AuthService().currentUser;
    if (user == null) return;
    final db = FirebaseFirestore.instance;
    final col = db.collection('users').doc(user.uid).collection('alerts');

    try {
      final status = await Permission.sms.request();
      if (status.isGranted) {
        final messages = await _query.querySms(
          kinds: [SmsQueryKind.inbox],
          count: 100,
        );
        if (messages.isNotEmpty) {
          final batch = db.batch();
          for (final m in messages) {
            final sender = m.sender ?? 'Unknown';
            final body = m.body ?? '';
            final score = SmsService.calculateRiskScore(sender, body);
            final risk = score >= 70
                ? RiskLevel.high
                : score >= 35
                    ? RiskLevel.suspicious
                    : RiskLevel.safe;

            final docId = 'sms_${user.uid}_${m.id ?? (m.date?.millisecondsSinceEpoch ?? DateTime.now().millisecondsSinceEpoch)}';
            batch.set(col.doc(docId), {
              'elderId': user.uid,
              'sender': sender,
              'body': body,
              'timestamp': m.date ?? FieldValue.serverTimestamp(),
              'riskLevel': risk.name.toUpperCase(),
              'riskScore': score,
              'type': 'SMS',
              'status': risk == RiskLevel.safe ? 'SAFE' : 'UNREAD',
            }, SetOptions(merge: true));
          }
          await batch.commit();
        }
      }
    } catch (_) {
      // Non-fatal if on Web (Chrome) or unsupported device
    }

    try {
      final snap = await col.get();
      if (snap.docs.isEmpty) {
        final now = DateTime.now();
        final sampleMessages = [
          {
            'id': 'sms_${user.uid}_1',
            'sender': '+91 98765 43210',
            'body': 'Urgent: Your HDFC bank account is blocked due to suspicious activity. Verify now at http://hdfc-verify-bank.com/login',
            'riskLevel': 'HIGH',
            'riskScore': 90,
            'type': 'SMS',
            'status': 'UNREAD',
            'timestamp': now.subtract(const Duration(minutes: 10)),
          },
          {
            'id': 'sms_${user.uid}_2',
            'sender': 'IM-AMAZON',
            'body': 'Your Amazon package #IN-88921 is out for delivery today with PIN 4410. Contact courier if required.',
            'riskLevel': 'SAFE',
            'riskScore': 10,
            'type': 'SMS',
            'status': 'SAFE',
            'timestamp': now.subtract(const Duration(hours: 1)),
          },
          {
            'id': 'sms_${user.uid}_3',
            'sender': 'AX-WINNER',
            'body': 'CONGRATULATIONS! You won Rs 50,000 lottery cash prize! Claim instantly by sharing your UPI PIN at http://win-lottery-50k.in',
            'riskLevel': 'HIGH',
            'riskScore': 95,
            'type': 'SMS',
            'status': 'UNREAD',
            'timestamp': now.subtract(const Duration(hours: 3)),
          },
          {
            'id': 'sms_${user.uid}_4',
            'sender': 'VK-SBIINB',
            'body': 'Dear customer, your YONO SBI reward points worth Rs 4,999 will expire today. Redeem now: http://sbi-rewards-redeem.tech',
            'riskLevel': 'HIGH',
            'riskScore': 85,
            'type': 'SMS',
            'status': 'UNREAD',
            'timestamp': now.subtract(const Duration(hours: 5)),
          },
          {
            'id': 'sms_${user.uid}_5',
            'sender': '+91 91234 56789',
            'body': 'Hi dad, are you free this evening? Call me when you get this message.',
            'riskLevel': 'SAFE',
            'riskScore': 5,
            'type': 'SMS',
            'status': 'SAFE',
            'timestamp': now.subtract(const Duration(days: 1)),
          },
          {
            'id': 'sms_${user.uid}_6',
            'sender': 'JIO-OFFER',
            'body': 'Recharge with Rs 299 pack for 28 days unlimited 5G data & voice calls. Recharge on MyJio app.',
            'riskLevel': 'SAFE',
            'riskScore': 15,
            'type': 'SMS',
            'status': 'SAFE',
            'timestamp': now.subtract(const Duration(days: 2)),
          },
        ];

        final batch = db.batch();
        for (final m in sampleMessages) {
          batch.set(col.doc(m['id'] as String), {
            'elderId': user.uid,
            'sender': m['sender'],
            'body': m['body'],
            'timestamp': Timestamp.fromDate(m['timestamp'] as DateTime),
            'riskLevel': m['riskLevel'],
            'riskScore': m['riskScore'],
            'type': m['type'],
            'status': m['status'],
          }, SetOptions(merge: true));
        }
        await batch.commit();
      }
    } catch (_) {}
  }

  RiskLevel _getRiskLevel(String sender, String body) {
    final score = SmsService.calculateRiskScore(sender, body);
    if (score >= 70) return RiskLevel.high;
    if (score >= 35) return RiskLevel.suspicious;
    return RiskLevel.safe;
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;
    final isDesktop = isWebDesktop(context);

    final listContent = Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Row(
            children: [
              Text('SMS SCANNER & VAULT', style: AppTextStyles.heading(18, weight: FontWeight.w700)),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.refresh_rounded, color: AppColors.primary),
                onPressed: _trySyncDeviceSms,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: TextField(
            controller: _searchCtrl,
            style: AppTextStyles.body(14),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search messages...',
              prefixIcon: const Icon(Icons.search, color: AppColors.textMuted),
              filled: true,
              fillColor: AppColors.bg2,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Tabs
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: _filters.map((f) {
              final active = _filter == f;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(f, style: AppTextStyles.mono(12, color: active ? AppColors.textWhite : AppColors.textSecondary)),
                  selected: active,
                  selectedColor: AppColors.primary,
                  backgroundColor: AppColors.bg2,
                  onSelected: (_) => setState(() => _filter = f),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 14),

        // Firestore SMS List
        Expanded(
          child: user == null
              ? Center(child: Text('Please log in to view SMS logs', style: AppTextStyles.body(14, color: AppColors.textMuted)))
              : StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('users')
                      .doc(user.uid)
                      .collection('alerts')
                      .orderBy('timestamp', descending: true)
                      .limit(100)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
                    }

                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return Center(child: Text('No messages saved in Firestore', style: AppTextStyles.body(14, color: AppColors.textMuted)));
                    }

                    final docs = snapshot.data!.docs.where((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      final type = data['type'] as String? ?? 'SMS';
                      if (type != 'SMS') return false;

                      final sender = data['sender'] as String? ?? 'Unknown';
                      final body = data['body'] as String? ?? '';
                      final risk = _getRiskLevel(sender, body);

                      if (_filter == 'High Risk' && risk != RiskLevel.high) return false;
                      if (_filter == 'Suspicious' && risk != RiskLevel.suspicious) return false;
                      if (_filter == 'Safe' && risk != RiskLevel.safe) return false;

                      if (_searchCtrl.text.isNotEmpty) {
                        final q = _searchCtrl.text.toLowerCase();
                        final sLower = sender.toLowerCase();
                        final bLower = body.toLowerCase();
                        if (!sLower.contains(q) && !bLower.contains(q)) return false;
                      }

                      return true;
                    }).toList();

                    if (docs.isEmpty) {
                      return Center(child: Text('No matching messages found', style: AppTextStyles.body(14, color: AppColors.textMuted)));
                    }

                    return ListView.separated(
                      itemCount: docs.length,
                      separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.border),
                      itemBuilder: (_, i) {
                        final data = docs[i].data() as Map<String, dynamic>;
                        final sender = data['sender'] as String? ?? 'Unknown';
                        final body = data['body'] as String? ?? '';
                        final risk = _getRiskLevel(sender, body);
                        final ts = data['timestamp'] as Timestamp?;
                        final date = ts?.toDate();

                        Color dotColor = risk == RiskLevel.high
                            ? AppColors.red
                            : risk == RiskLevel.suspicious
                                ? AppColors.amber
                                : AppColors.green;

                        final smsMessage = SmsMessage.fromJson({
                          'address': sender,
                          'body': body,
                          'date': date?.millisecondsSinceEpoch,
                        });

                        final isSelected = isDesktop && _selectedSms?.body == body && _selectedSms?.sender == sender;

                        return ListTile(
                          tileColor: isSelected ? AppColors.primary.withOpacity(0.15) : AppColors.bg1,
                          leading: Container(
                            width: 10,
                            height: 10,
                            margin: const EdgeInsets.only(top: 4),
                            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
                          ),
                          title: Row(children: [
                            Expanded(
                              child: Text(sender, style: AppTextStyles.mono(13, color: AppColors.primary, weight: FontWeight.bold), overflow: TextOverflow.ellipsis),
                            ),
                            RiskBadge(
                              label: risk == RiskLevel.high
                                  ? 'HIGH RISK'
                                  : risk == RiskLevel.suspicious
                                      ? 'SUSPICIOUS'
                                      : 'SAFE',
                              level: risk,
                            ),
                          ]),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(body, style: AppTextStyles.body(13, color: AppColors.textSecondary), maxLines: 2, overflow: TextOverflow.ellipsis),
                          ),
                          onTap: () {
                            if (isDesktop) {
                              setState(() => _selectedSms = smsMessage);
                            } else {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => SmsDetailScreen(message: smsMessage)),
                              );
                            }
                          },
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );

    if (isDesktop) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Row(
          children: [
            // Left list pane (40%)
            Expanded(
              flex: 40,
              child: GlassCard(
                padding: EdgeInsets.zero,
                child: listContent,
              ),
            ),
            const SizedBox(width: 24),
            // Right detail inspector (60%)
            Expanded(
              flex: 60,
              child: GlassCard(
                padding: const EdgeInsets.all(28),
                child: _selectedSms == null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.mark_email_read_rounded, color: AppColors.textMuted, size: 64),
                            const SizedBox(height: 16),
                            Text('SELECT A MESSAGE TO INSPECT', style: AppTextStyles.heading(18, color: AppColors.textSecondary)),
                            const SizedBox(height: 8),
                            Text('Real-time AI threat score and security recommendations will appear here.', style: AppTextStyles.body(14, color: AppColors.textMuted)),
                          ],
                        ),
                      )
                    : SmsDetailScreen(message: _selectedSms!),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.bg2,
      body: SafeArea(child: listContent),
    );
  }
}
