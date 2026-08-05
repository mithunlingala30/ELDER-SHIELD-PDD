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
  final SmsQuery _query = SmsQuery();
  List<SmsMessage> _messages = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchSms();
  }

  Future<void> _fetchSms() async {
    setState(() => _loading = true);
    var permission = await Permission.sms.request();
    if (permission.isGranted) {
      final messages = await _query.querySms(
        kinds: [SmsQueryKind.inbox],
        count: 50,
      );
      setState(() {
        _messages = messages;
        _loading = false;
      });

      // Save ALL messages to Firestore for guardian monitoring
      final user = AuthService().currentUser;
      if (user != null) {
        for (var m in messages) {
          _saveAlertToFirestore(user.uid, m);
        }
      }
    } else {
      setState(() => _loading = false);
    }
  }

  Future<void> _saveAlertToFirestore(String uid, SmsMessage m) async {
    final risk = _getRisk(m.body ?? '');
    final docId = 'sms_${uid}_${m.id ?? DateTime.now().millisecondsSinceEpoch}';
    
    await FirebaseFirestore.instance.collection('alerts').doc(docId).set({
      'elderId': uid,
      'sender': m.sender ?? 'Unknown',
      'body': m.body ?? '',
      'timestamp': m.date ?? FieldValue.serverTimestamp(),
      'riskLevel': risk.name.toUpperCase(),
      'type': 'SMS',
      'status': risk == RiskLevel.safe ? 'SAFE' : 'UNREAD',
    }, SetOptions(merge: true));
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

  @override
  Widget build(BuildContext context) {
    List<SmsMessage> filtered = _messages;
    if (_filter != 'All') {
      filtered = _messages.where((m) {
        final risk = _getRisk(m.body ?? '');
        if (_filter == 'High Risk') return risk == RiskLevel.high;
        if (_filter == 'Suspicious') return risk == RiskLevel.suspicious;
        if (_filter == 'Safe') return risk == RiskLevel.safe;
        return true;
      }).toList();
    }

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
                    onPressed: _fetchSms,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                style: AppTextStyles.body(14),
                decoration: InputDecoration(
                  hintText: 'Search messages...',
                  prefixIcon: const Icon(Icons.search, color: AppColors.textMuted),
                  filled: true, fillColor: AppColors.bg4,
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
              child: _loading 
                ? const Center(child: CircularProgressIndicator(color: AppColors.cyan))
                : filtered.isEmpty 
                  ? Center(child: Text('No messages found', style: AppTextStyles.body(14, color: AppColors.textMuted)))
                  : ListView.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.border),
                      itemBuilder: (_, i) {
                        final m = filtered[i];
                        final risk = _getRisk(m.body ?? '');
                        Color dotColor = risk == RiskLevel.high ? AppColors.red : risk == RiskLevel.suspicious ? AppColors.amber : AppColors.green;
                        return ListTile(
                          tileColor: AppColors.bg2,
                          leading: Container(width: 10, height: 10, margin: const EdgeInsets.only(top: 4), decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle)),
                          title: Row(children: [
                            Expanded(child: Text(m.sender ?? 'Unknown', style: AppTextStyles.mono(13, color: AppColors.cyan), overflow: TextOverflow.ellipsis)),
                            RiskBadge(label: risk == RiskLevel.high ? 'HIGH RISK' : risk == RiskLevel.suspicious ? 'SUSPICIOUS' : 'SAFE', level: risk),
                          ]),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(m.body ?? '', style: AppTextStyles.body(13, color: AppColors.textSecondary), maxLines: 2, overflow: TextOverflow.ellipsis),
                          ),
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SmsDetailScreen(message: m))),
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
