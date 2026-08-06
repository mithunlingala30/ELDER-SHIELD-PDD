import 'package:flutter/material.dart';
import 'package:flutter_sms_inbox/flutter_sms_inbox.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../services/auth_service.dart';
import 'sms_detail_screen.dart';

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
    try {
      final status = await Permission.sms.request();
      if (status.isGranted) {
        final messages = await _query.querySms(
          kinds: [SmsQueryKind.inbox],
          count: 100,
        );
        final user = AuthService().currentUser;
        if (user != null && messages.isNotEmpty) {
          final db = FirebaseFirestore.instance;
          final col = db.collection('users').doc(user.uid).collection('alerts');
          final batch = db.batch();

          for (final m in messages) {
            final risk = _getRisk(m.body ?? '');
            final docId = 'sms_${user.uid}_${m.id ?? (m.date?.millisecondsSinceEpoch ?? DateTime.now().millisecondsSinceEpoch)}';
            batch.set(col.doc(docId), {
              'elderId': user.uid,
              'sender': m.sender ?? 'Unknown',
              'body': m.body ?? '',
              'timestamp': m.date ?? FieldValue.serverTimestamp(),
              'riskLevel': risk.name.toUpperCase(),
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
  }

  RiskLevel _getRisk(String body) {
    final b = body.toLowerCase();
    if (b.contains('otp') || b.contains('blocked') || b.contains('win') || b.contains('prize')) {
      return RiskLevel.high;
    }
    if (b.contains('click') || b.contains('link') || b.contains('http')) {
      return RiskLevel.suspicious;
    }
    return RiskLevel.safe;
  }

  RiskLevel _parseRiskLevel(String levelStr) {
    final l = levelStr.toUpperCase();
    if (l == 'HIGH' || l == 'DANGEROUS') return RiskLevel.high;
    if (l == 'SUSPICIOUS') return RiskLevel.suspicious;
    return RiskLevel.safe;
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;

    return Scaffold(
      backgroundColor: AppColors.bg2,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: [
                  Text('SMS SCANNER', style: AppTextStyles.orbitron(18, weight: FontWeight.w700)),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.refresh_rounded, color: AppColors.cyan),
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
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: AppColors.textMuted, size: 18),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() {});
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: AppColors.bg4,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 36,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: _filters.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final active = _filters[i] == _filter;
                  return GestureDetector(
                    onTap: () => setState(() => _filter = _filters[i]),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: active ? AppColors.cyan : AppColors.bg5,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(_filters[i], style: AppTextStyles.orbitron(11, color: active ? AppColors.bg1 : AppColors.textSecondary)),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: user == null
                  ? Center(child: Text('Not logged in', style: AppTextStyles.body(14, color: AppColors.textMuted)))
                  : StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('users')
                          .doc(user.uid)
                          .collection('alerts')
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator(color: AppColors.cyan));
                        }

                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return Center(child: Text('No messages saved in Firestore', style: AppTextStyles.body(14, color: AppColors.textMuted)));
                        }

                        // Filter docs by type (SMS or default), risk level, and search text
                        final docs = snapshot.data!.docs.where((doc) {
                          final data = doc.data() as Map<String, dynamic>;
                          final type = data['type'] as String? ?? 'SMS';
                          if (type != 'SMS') return false;

                          final risk = _parseRiskLevel(data['riskLevel'] as String? ?? 'SAFE');

                          // Filter by tab
                          if (_filter == 'High Risk' && risk != RiskLevel.high) return false;
                          if (_filter == 'Suspicious' && risk != RiskLevel.suspicious) return false;
                          if (_filter == 'Safe' && risk != RiskLevel.safe) return false;

                          // Search filter
                          if (_searchCtrl.text.isNotEmpty) {
                            final q = _searchCtrl.text.toLowerCase();
                            final sender = (data['sender'] as String? ?? '').toLowerCase();
                            final body = (data['body'] as String? ?? '').toLowerCase();
                            if (!sender.contains(q) && !body.contains(q)) return false;
                          }

                          return true;
                        }).toList();

                        // Sort descending by timestamp
                        docs.sort((a, b) {
                          final aTs = (a.data() as Map<String, dynamic>)['timestamp'] as Timestamp?;
                          final bTs = (b.data() as Map<String, dynamic>)['timestamp'] as Timestamp?;
                          if (aTs == null || bTs == null) return 0;
                          return bTs.compareTo(aTs);
                        });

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
                            final risk = _parseRiskLevel(data['riskLevel'] as String? ?? 'SAFE');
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

                            return ListTile(
                              tileColor: AppColors.bg2,
                              leading: Container(
                                width: 10,
                                height: 10,
                                margin: const EdgeInsets.only(top: 4),
                                decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
                              ),
                              title: Row(children: [
                                Expanded(
                                  child: Text(sender, style: AppTextStyles.mono(13, color: AppColors.cyan), overflow: TextOverflow.ellipsis),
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
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => SmsDetailScreen(message: smsMessage)),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
