import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_sms_inbox/flutter_sms_inbox.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/sms_service.dart';
import '../../services/sms_monitor_service.dart';
import '../../services/notification_service.dart';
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
  int? _selectedScore;

  // Device SMS loaded directly from the phone — always up to date
  List<SmsMessage> _deviceMessages = [];
  bool _loading = true;
  bool _permissionDenied = false;

  @override
  void initState() {
    super.initState();
    _loadDeviceSms();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  /// Reads SMS directly from the device inbox if permission & sync are enabled.
  /// Respects user privacy consent before accessing device SMS.
  Future<void> _loadDeviceSms() async {
    if (kIsWeb) {
      // Web: fall back to Firestore only
      if (mounted) setState(() { _loading = false; });
      return;
    }

    if (mounted) setState(() { _loading = true; _permissionDenied = false; });

    try {
      final isSyncEnabled = await SmsMonitorService().isSyncEnabled();
      if (!isSyncEnabled) {
        if (mounted) setState(() { _loading = false; _permissionDenied = true; });
        return;
      }

      final status = await Permission.sms.status;
      if (!status.isGranted) {
        if (mounted) setState(() { _loading = false; _permissionDenied = true; });
        return;
      }

      final messages = await _query.querySms(
        kinds: [SmsQueryKind.inbox],
        count: 200,
      );

      if (mounted) {
        setState(() {
          _deviceMessages = messages;
          _loading = false;
        });
      }

      // Background: sync ALL to Firestore for guardian visibility
      _syncToFirestore(messages);
    } catch (_) {
      if (mounted) setState(() { _loading = false; });
    }
  }

  /// Syncs device SMS to Firestore in background (non-blocking).
  /// Respects the elder's sync preferences (only syncs if sync is enabled).
  Future<void> _syncToFirestore(List<SmsMessage> messages) async {
    final isSyncEnabled = await SmsMonitorService().isSyncEnabled();
    if (!isSyncEnabled) return; // Sync paused by elder

    final user = AuthService().currentUser;
    if (user == null) return;

    try {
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
    } catch (_) {
      // Non-fatal — elder still sees messages from device directly
    }
  }

  /// Returns the sender string from an SmsMessage, always preferring address (phone number).
  String _senderOf(SmsMessage m) =>
      (m.address != null && m.address!.isNotEmpty)
          ? m.address!
          : (m.sender != null && m.sender!.isNotEmpty ? m.sender! : 'Unknown');

  RiskLevel _getRiskLevel(String sender, String body) {
    final score = SmsService.calculateRiskScore(sender, body);
    if (score >= 70) return RiskLevel.high;
    if (score >= 40) return RiskLevel.suspicious;
    return RiskLevel.safe;
  }

  List<SmsMessage> get _filteredMessages {
    final q = _searchCtrl.text.toLowerCase();
    return _deviceMessages.where((m) {
      final sender = _senderOf(m);
      final body = m.body ?? '';
      final risk = _getRiskLevel(sender, body);

      if (_filter == 'High Risk' && risk != RiskLevel.high) return false;
      if (_filter == 'Suspicious' && risk != RiskLevel.suspicious) return false;
      if (_filter == 'Safe' && risk != RiskLevel.safe) return false;

      if (q.isNotEmpty) {
        return sender.toLowerCase().contains(q) || body.toLowerCase().contains(q);
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = isWebDesktop(context);

    // On web/desktop: fall back to Firestore stream since we can't read device SMS
    if (kIsWeb || isDesktop) {
      return _buildFirestoreView(isDesktop);
    }

    final listContent = Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Row(
            children: [
              if (Navigator.canPop(context))
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textWhite, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              Text('SMS SCANNER & VAULT', style: AppTextStyles.heading(18, weight: FontWeight.w700)),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.refresh_rounded, color: AppColors.primary),
                onPressed: _loadDeviceSms,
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

        // Filter tabs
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

        // Device SMS list — reads directly from phone, no Firestore needed
        Expanded(child: _buildDeviceSmsList()),
      ],
    );

    return Scaffold(
      backgroundColor: AppColors.bg2,
      body: SafeArea(child: listContent),
    );
  }

  Widget _buildDeviceSmsList() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }

    if (_permissionDenied) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_outline_rounded, color: AppColors.textMuted, size: 48),
            const SizedBox(height: 12),
            Text('SMS sync permission is required to scan inbox', style: AppTextStyles.body(14, color: AppColors.textMuted)),
            const SizedBox(height: 16),
            CyberButton(
              label: 'GRANT PERMISSION',
              type: CyberButtonType.primary,
              onTap: () async {
                final notifProvider = Provider.of<NotificationProvider>(context, listen: false);
                final success = await SmsMonitorService().requestAndEnable(notifProvider);
                if (success) {
                  _loadDeviceSms();
                } else if (mounted) {
                  setState(() => _permissionDenied = true);
                }
              },
            ),
          ],
        ),
      );
    }

    final messages = _filteredMessages;

    if (messages.isEmpty) {
      return Center(child: Text(
        _deviceMessages.isEmpty ? 'No messages found in your SMS inbox' : 'No matching messages',
        style: AppTextStyles.body(14, color: AppColors.textMuted),
      ));
    }

    return ListView.separated(
      itemCount: messages.length,
      separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.border),
      itemBuilder: (_, i) {
        final m = messages[i];
        final sender = _senderOf(m);
        final body = m.body ?? '';
        final risk = _getRiskLevel(sender, body);
        final score = SmsService.calculateRiskScore(sender, body);

        Color dotColor = risk == RiskLevel.high
            ? AppColors.red
            : risk == RiskLevel.suspicious
                ? AppColors.amber
                : AppColors.green;

        return ListTile(
          tileColor: AppColors.bg1,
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
              label: risk == RiskLevel.high ? 'HIGH RISK' : risk == RiskLevel.suspicious ? 'SUSPICIOUS' : 'SAFE',
              level: risk,
            ),
          ]),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(body, style: AppTextStyles.body(13, color: AppColors.textSecondary), maxLines: 2, overflow: TextOverflow.ellipsis),
          ),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => SmsDetailScreen(message: m, riskScore: score)),
          ),
        );
      },
    );
  }

  /// Fallback for web/desktop: read from Firestore stream.
  Widget _buildFirestoreView(bool isDesktop) {
    final user = AuthService().currentUser;

    final listContent = Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Row(
            children: [
              if (Navigator.canPop(context))
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textWhite, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              Text('SMS SCANNER & VAULT', style: AppTextStyles.heading(18, weight: FontWeight.w700)),
              const Spacer(),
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
        Expanded(
          child: user == null
              ? Center(child: Text('Please log in', style: AppTextStyles.body(14, color: AppColors.textMuted)))
              : StreamBuilder<QuerySnapshot>(
                  // No compound where+orderBy — avoids needing a composite index.
                  // Fetch all alerts by timestamp and filter type client-side.
                  stream: FirebaseFirestore.instance
                      .collection('users')
                      .doc(user.uid)
                      .collection('alerts')
                      .orderBy('timestamp', descending: true)
                      .limit(200)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
                    }
                    if (snapshot.hasError) {
                      return Center(child: Text('Error loading messages', style: AppTextStyles.body(14, color: AppColors.textMuted)));
                    }

                    final q = _searchCtrl.text.toLowerCase();

                    // Filter type == SMS client-side + search + risk filter
                    final docs = (snapshot.data?.docs ?? []).where((doc) {
                      final data = doc.data() as Map<String, dynamic>;

                      // Only SMS type
                      if ((data['type'] as String?) != 'SMS') return false;

                      final sender = data['sender'] as String? ?? '';
                      final body   = data['body']   as String? ?? '';

                      // Use stored riskLevel when available, fall back to calculation
                      final storedRisk = data['riskLevel'] as String?;
                      final risk = storedRisk != null
                          ? (storedRisk == 'HIGH' ? RiskLevel.high
                              : storedRisk == 'SUSPICIOUS' ? RiskLevel.suspicious
                              : RiskLevel.safe)
                          : _getRiskLevel(sender, body);

                      if (_filter == 'High Risk'  && risk != RiskLevel.high)       return false;
                      if (_filter == 'Suspicious' && risk != RiskLevel.suspicious) return false;
                      if (_filter == 'Safe'       && risk != RiskLevel.safe)       return false;
                      if (q.isNotEmpty) {
                        return sender.toLowerCase().contains(q) || body.toLowerCase().contains(q);
                      }
                      return true;
                    }).toList();

                    if (docs.isEmpty) {
                      return Center(child: Text(
                        snapshot.data?.docs.isEmpty == true
                            ? 'No messages found'
                            : 'No matching messages',
                        style: AppTextStyles.body(14, color: AppColors.textMuted),
                      ));
                    }

                    return ListView.separated(
                      itemCount: docs.length,
                      separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.border),
                      itemBuilder: (_, i) {
                        final data   = docs[i].data() as Map<String, dynamic>;
                        final sender = data['sender'] as String? ?? 'Unknown';
                        final body   = data['body']   as String? ?? '';
                        final ts     = data['timestamp'] as Timestamp?;

                        final storedRisk = data['riskLevel'] as String?;
                        final score = (data['riskScore'] as num?)?.toInt() ?? SmsService.calculateRiskScore(sender, body);
                        final risk = storedRisk != null
                            ? (storedRisk == 'HIGH' ? RiskLevel.high
                                : storedRisk == 'SUSPICIOUS' ? RiskLevel.suspicious
                                : RiskLevel.safe)
                            : (score >= 70 ? RiskLevel.high : score >= 40 ? RiskLevel.suspicious : RiskLevel.safe);

                        final smsMessage = SmsMessage.fromJson({
                          'address': sender,
                          'body': body,
                          'date': ts?.millisecondsSinceEpoch,
                        });
                        final isSelected = isDesktop &&
                            _selectedSms?.body == body &&
                            (_selectedSms?.address == sender || _selectedSms?.sender == sender);

                        final dotColor = risk == RiskLevel.high
                            ? AppColors.red
                            : risk == RiskLevel.suspicious
                                ? AppColors.amber
                                : AppColors.green;

                        return ListTile(
                          tileColor: isSelected ? AppColors.primary.withOpacity(0.15) : AppColors.bg1,
                          leading: Container(
                            width: 10, height: 10,
                            margin: const EdgeInsets.only(top: 4),
                            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
                          ),
                          title: Row(children: [
                            Expanded(child: Text(sender,
                              style: AppTextStyles.mono(13, color: AppColors.primary, weight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis)),
                            RiskBadge(
                              label: risk == RiskLevel.high ? 'HIGH RISK'
                                  : risk == RiskLevel.suspicious ? 'SUSPICIOUS' : 'SAFE',
                              level: risk,
                            ),
                          ]),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(body,
                              style: AppTextStyles.body(13, color: AppColors.textSecondary),
                              maxLines: 2, overflow: TextOverflow.ellipsis),
                          ),
                          onTap: () {
                            if (isDesktop) {
                              setState(() {
                                _selectedSms = smsMessage;
                                _selectedScore = score;
                              });
                            } else {
                              Navigator.push(context,
                                MaterialPageRoute(builder: (_) => SmsDetailScreen(message: smsMessage, riskScore: score)));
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
      return Scaffold(
        backgroundColor: AppColors.bg1,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Expanded(flex: 40, child: GlassCard(padding: EdgeInsets.zero, child: listContent)),
                const SizedBox(width: 24),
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
                        : SmsDetailScreen(message: _selectedSms!, riskScore: _selectedScore),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.bg2,
      body: SafeArea(child: listContent),
    );
  }
}
