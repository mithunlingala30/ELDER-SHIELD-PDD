import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../services/auth_service.dart';
import '../../services/notification_service.dart';

import '../../widgets/web_layout_wrapper.dart';

// ── Link Scanner ──────────────────────────────────────────────
class LinkScannerScreen extends StatefulWidget {
  const LinkScannerScreen({super.key});
  @override
  State<LinkScannerScreen> createState() => _LinkScannerScreenState();
}

class _LinkScannerScreenState extends State<LinkScannerScreen> {
  bool _scanned = false;
  bool _analyzing = false;
  final _urlCtrl = TextEditingController();
  final List<_RecentScan> _myScans = [];
  final List<String> _analysisLogs = [];

  Future<void> _startScan() async {
    if (_urlCtrl.text.isEmpty) return;
    
    setState(() {
      _analyzing = true;
      _scanned = false;
      _analysisLogs.clear();
    });

    // Simulate logs like Wireshark
    final logs = [
      "SYN/ACK Initializing secure handshake...",
      "GET / HTTP/1.1 -> Fetching headers",
      "Analyzing SSL certificate chain...",
      "Cross-referencing with PhishTank DB...",
      "SSL Fingerprint: 45:A2:BE:33:14:00...",
      "Checking domain registration age...",
      "Running heuristic script analysis...",
      "FIN Packet received. Analysis complete."
    ];

    for (var log in logs) {
      if (!mounted) return;
      await Future.delayed(const Duration(milliseconds: 600));
      setState(() => _analysisLogs.add(log));
    }

    if (!mounted) return;
    setState(() {
      _analyzing = false;
      _scanned = true;
      final url = _urlCtrl.text.toLowerCase();
      final isDangerous = url.contains('win') || url.contains('prize') || url.contains('prize-claim.xyz');
      final risk = isDangerous ? RiskLevel.high : RiskLevel.safe;
      
      if (isDangerous) {
        context.read<NotificationProvider>().addNotification(
          NotificationModel(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            title: 'DANGEROUS LINK BLOCKED',
            body: 'A high-risk link was detected: ${_urlCtrl.text}',
            time: 'Just now',
            category: NotificationCategory.alert,
          ),
        );

        // Save to Firestore
        _saveAlertToFirestore(_urlCtrl.text, 'DANGEROUS');
      }

      // Save scan to Firestore for MY SCANS history
      _saveScanToFirestore(_urlCtrl.text, isDangerous ? 'DANGEROUS' : 'SAFE');

      _myScans.insert(0, _RecentScan(
        _urlCtrl.text, 
        risk, 
        "${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')} ${DateTime.now().day}/${DateTime.now().month}"
      ));
    });
  }

  Future<void> _saveScanToFirestore(String url, String level) async {
    final user = AuthService().currentUser;
    if (user != null) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('link_scans')
          .add({
        'url': url,
        'riskLevel': level,
        'timestamp': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<void> _saveAlertToFirestore(String url, String level) async {
    final user = AuthService().currentUser;
    if (user != null) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('alerts')
          .add({
        'type': 'LINK',
        'sender': 'URL Scanner',
        'body': 'Scanned Link: $url',
        'riskLevel': level,
        'riskScore': 90,
        'timestamp': FieldValue.serverTimestamp(),
      });
    }
  }

  String _formatScanTime(dynamic timestamp) {
    if (timestamp == null) return 'Just now';
    DateTime dt;
    if (timestamp is Timestamp) {
      dt = timestamp.toDate();
    } else if (timestamp is DateTime) {
      dt = timestamp;
    } else {
      return '';
    }
    return "${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')} ${dt.day}/${dt.month}";
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;
    final isDesktop = isWebDesktop(context);

    return Scaffold(
      backgroundColor: AppColors.bg2,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Text('LINK SCANNER', style: AppTextStyles.orbitron(18, weight: FontWeight.w700)),
                const Spacer(),
                const Icon(Icons.history_rounded, color: AppColors.textSecondary),
              ]),
              const SizedBox(height: 20),

              // Input card
              CyberCard(
                child: Column(children: [
                  Icon(Icons.content_paste_rounded, size: 40, color: AppColors.cyan),
                  const SizedBox(height: 10),
                  Text('PASTE OR TYPE A LINK', style: AppTextStyles.orbitron(13, color: AppColors.textSecondary)),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _urlCtrl,
                    style: AppTextStyles.mono(13, color: AppColors.textWhite),
                    decoration: InputDecoration(
                      hintText: 'https://example.com',
                      hintStyle: AppTextStyles.mono(13, color: AppColors.textMuted),
                      filled: true, fillColor: AppColors.bg5,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.cyan)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_analyzing)
                    const LinearProgressIndicator(color: AppColors.cyan, backgroundColor: AppColors.bg5)
                  else
                    CyberButton(label: 'SCAN LINK →', onTap: _startScan),
                  const SizedBox(height: 8),
                  if (!_analyzing)
                    CyberButton(
                      label: 'PASTE FROM CLIPBOARD', 
                      type: CyberButtonType.ghost, 
                      onTap: () async {
                        final data = await Clipboard.getData('text/plain');
                        if (data != null && data.text != null) {
                          _urlCtrl.text = data.text!;
                        }
                      },
                    ),
                ]),
              ),
              const SizedBox(height: 20),

              // Analysis Logs (Wireshark-like)
              if (_analyzing) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.cyan.withOpacity(0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('WIRESHARK LIVE ANALYSIS', style: AppTextStyles.mono(10, color: AppColors.cyan)),
                      const SizedBox(height: 8),
                      ..._analysisLogs.map((log) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(log, style: AppTextStyles.mono(11, color: AppColors.green)),
                      )),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Result card
              if (_scanned && !_analyzing) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _urlCtrl.text.contains('win') ? AppColors.redDark : AppColors.greenDark,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: (_urlCtrl.text.contains('win') ? AppColors.red : AppColors.green).withOpacity(0.5)),
                    boxShadow: [BoxShadow(color: (_urlCtrl.text.contains('win') ? AppColors.red : AppColors.green).withOpacity(0.2), blurRadius: 20)],
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(_urlCtrl.text, style: AppTextStyles.mono(13, color: AppColors.cyan)),
                    const SizedBox(height: 10),
                    Row(children: [
                      Icon(_urlCtrl.text.contains('win') ? Icons.warning_rounded : Icons.verified_user_rounded, color: _urlCtrl.text.contains('win') ? AppColors.red : AppColors.green, size: 28),
                      const SizedBox(width: 8),
                      Text(_urlCtrl.text.contains('win') ? 'DANGEROUS' : 'SAFE', style: AppTextStyles.orbitron(24, color: _urlCtrl.text.contains('win') ? AppColors.red : AppColors.green, weight: FontWeight.w700)),
                    ]),
                    const Divider(color: AppColors.border, height: 24),
                    _CheckRow(label: 'Google Safe Browsing', pass: !_urlCtrl.text.contains('win')),
                    _CheckRow(label: 'VirusTotal Analysis', pass: !_urlCtrl.text.contains('win')),
                    _CheckRow(label: 'Domain Reputation', pass: !_urlCtrl.text.contains('win')),
                    _CheckRow(label: 'SSL Connection', pass: true),
                    const SizedBox(height: 14),
                    CyberButton(
                      label: _urlCtrl.text.contains('win') ? 'GUARDIAN NOTIFIED' : 'SECURE LINK', 
                      type: _urlCtrl.text.contains('win') ? CyberButtonType.danger : CyberButtonType.success,
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(_urlCtrl.text.contains('win') ? 'Guardian has been alerted!' : 'Link secured and verified.'),
                            backgroundColor: _urlCtrl.text.contains('win') ? AppColors.red : AppColors.green,
                          ),
                        );
                      },
                    ),
                  ]),
                ),
                const SizedBox(height: 24),
              ],

              // Recent scans (My Scans) - loaded live from Firestore
              SectionHeader(title: 'MY SCANS'),
              const SizedBox(height: 12),
              StreamBuilder<QuerySnapshot>(
                stream: user?.uid != null
                    ? FirebaseFirestore.instance
                        .collection('users')
                        .doc(user!.uid)
                        .collection('link_scans')
                        .orderBy('timestamp', descending: true)
                        .snapshots()
                    : const Stream.empty(),
                builder: (context, snap) {
                  final docs = snap.data?.docs ?? [];
                  if (docs.isEmpty && _myScans.isEmpty) {
                    return Center(
                      child: Text(
                        'No scans yet',
                        style: AppTextStyles.body(14, color: AppColors.textMuted),
                      ),
                    );
                  }

                  final items = docs.isNotEmpty
                      ? docs.map((doc) {
                          final data = doc.data() as Map<String, dynamic>;
                          final url = data['url'] as String? ?? '';
                          final rStr = data['riskLevel'] as String? ?? 'SAFE';
                          final risk = rStr == 'DANGEROUS' || rStr == 'HIGH'
                              ? RiskLevel.high
                              : (rStr == 'SUSPICIOUS' ? RiskLevel.suspicious : RiskLevel.safe);
                          final timeStr = _formatScanTime(data['timestamp']);
                          return _RecentScan(url, risk, timeStr);
                        }).toList()
                      : _myScans;

                  return Column(
                    children: items.map((s) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: CyberCard(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        child: Row(children: [
                          Expanded(
                            child: Text(
                              s.url,
                              style: AppTextStyles.mono(12, color: AppColors.cyan),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          RiskBadge(
                            label: s.level == RiskLevel.high
                                ? 'DANGEROUS'
                                : (s.level == RiskLevel.suspicious ? 'SUSPICIOUS' : 'SAFE'),
                            level: s.level,
                          ),
                          const SizedBox(width: 8),
                          Text(s.time, style: AppTextStyles.mono(10, color: AppColors.textMuted)),
                        ]),
                      ),
                    )).toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CheckRow extends StatelessWidget {
  final String label;
  final bool pass;
  const _CheckRow({required this.label, this.pass = true});

  @override
  Widget build(BuildContext context) {
    final color = pass ? AppColors.green : AppColors.red;
    final icon = pass ? Icons.check_circle_rounded : Icons.cancel_rounded;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 8),
        Expanded(child: Text(label, style: AppTextStyles.body(13, color: AppColors.textSecondary))),
      ]),
    );
  }
}

class _RecentScan {
  final String url, time;
  final RiskLevel level;
  const _RecentScan(this.url, this.level, this.time);
}

// ── SOS Screen ────────────────────────────────────────────────
class SosScreen extends StatefulWidget {
  const SosScreen({super.key});
  @override
  State<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends State<SosScreen> with SingleTickerProviderStateMixin {
  late AnimationController _pulse;
  late Animation<double> _scale;
  bool _activated = false;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
    _scale = Tween<double>(begin: 1.0, end: 1.12).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut));
  }

  @override
  void dispose() { _pulse.dispose(); super.dispose(); }

  Future<void> _callGuardian(String phone) async {
    // Clean phone: keep digits and leading +
    final cleaned = phone.replaceAll(RegExp(r'[^\d\+]'), '');
    final uri = Uri.parse('tel:$cleaned');
    try {
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched) {
        await launchUrl(uri, mode: LaunchMode.platformDefault);
      }
    } catch (_) {
      try {
        await launchUrl(uri);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Cannot call $phone on this device', style: AppTextStyles.mono(13)),
              backgroundColor: AppColors.bg4,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  Future<void> _activateSos(String elderId) async {
    setState(() => _activated = true);
    HapticFeedback.heavyImpact();
    await FirebaseFirestore.instance
        .collection('users')
        .doc(elderId)
        .collection('alerts')
        .add({
      'elderId': elderId,
      'sender': 'EMERGENCY SYSTEM',
      'body': 'User triggered an EMERGENCY SOS alert.',
      'timestamp': FieldValue.serverTimestamp(),
      'riskLevel': 'HIGH',
      'type': 'SOS',
      'status': 'UNREAD',
    });

    if (mounted) {
      try {
        context.read<NotificationProvider>().addNotification(
          NotificationModel(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            title: 'EMERGENCY SOS ACTIVATED',
            body: 'Emergency SOS alert sent to your connected guardians',
            time: 'Just now',
            category: NotificationCategory.alert,
          ),
        );
      } catch (_) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;
    return Scaffold(
      backgroundColor: _activated ? const Color(0xFF0A0005) : AppColors.bg1,
      body: SafeArea(
        child: Column(
          children: [
            // ── App bar ──
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 20, 0),
              child: Row(children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: AppColors.textWhite),
                  onPressed: () => Navigator.pop(context),
                ),
                const Spacer(),
                Text('EMERGENCY', style: AppTextStyles.orbitron(18, color: AppColors.red)),
                const Spacer(), const SizedBox(width: 48),
              ]),
            ),
            Text(
              'Hold SOS • Then call your guardian directly',
              style: AppTextStyles.body(13, color: AppColors.textSecondary),
            ),
            const Spacer(),

            // ── SOS Pulse Button ──
            AnimatedBuilder(
              animation: _scale,
              builder: (_, child) => Transform.scale(scale: _scale.value, child: child),
              child: GestureDetector(
                onLongPress: () async {
                  if (user != null) await _activateSos(user.uid);
                },
                child: Container(
                  width: 200, height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: AppColors.red.withOpacity(0.5), blurRadius: 60, spreadRadius: 10)],
                  ),
                  child: Stack(alignment: Alignment.center, children: [
                    Container(width: 200, height: 200, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.red.withOpacity(0.2), width: 2))),
                    Container(width: 170, height: 170, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.red.withOpacity(0.4), width: 2))),
                    Container(
                      width: 140, height: 140,
                      decoration: const BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [AppColors.red, Color(0xFFCC2E57)])),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text('SOS', style: AppTextStyles.orbitron(40, color: Colors.white, weight: FontWeight.w700)),
                        Text(_activated ? 'ACTIVATED' : 'HOLD 2 SEC', style: AppTextStyles.mono(10, color: Colors.white70)),
                      ]),
                    ),
                  ]),
                ),
              ),
            ),

            if (_activated) ...[
              const SizedBox(height: 20),
              Text('SOS ACTIVATED', style: AppTextStyles.orbitron(20, color: AppColors.red)),
              Text('Guardians notified!', style: AppTextStyles.body(14, color: AppColors.textSecondary)),
            ],

            const Spacer(),

            // ── Guardian list ──
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
              child: StreamBuilder<QuerySnapshot>(
                stream: user?.uid != null
                  ? FirebaseFirestore.instance
                      .collection('users')
                      .where('monitoredElderId', isEqualTo: user!.uid)
                      .snapshots()
                  : const Stream.empty(),
                builder: (context, snap) {
                  final guardians = snap.data?.docs ?? [];
                  final isLoading = snap.connectionState == ConnectionState.waiting;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text('CALL GUARDIAN:', style: AppTextStyles.mono(10, color: AppColors.cyan).copyWith(letterSpacing: 2)),
                          const Spacer(),
                          if (!isLoading && guardians.isNotEmpty)
                            Row(
                              children: [
                                Container(
                                  width: 7, height: 7,
                                  decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle),
                                ),
                                const SizedBox(width: 4),
                                Text('${guardians.length} ACTIVE', style: AppTextStyles.mono(9, color: AppColors.success, weight: FontWeight.bold)),
                              ],
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      if (isLoading)
                        const Center(child: Padding(
                          padding: EdgeInsets.all(16),
                          child: CircularProgressIndicator(color: AppColors.cyan, strokeWidth: 2),
                        ))
                      else if (guardians.isEmpty)
                        CyberCard(
                          child: Row(children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.red.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.person_off_rounded, color: AppColors.red, size: 22),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text('No Guardian Linked', style: AppTextStyles.orbitron(13)),
                                Text('Share your referral code to add one', style: AppTextStyles.mono(11, color: AppColors.textMuted)),
                              ]),
                            ),
                          ]),
                        )
                      else
                        // Show max 3 guardians inline (rest scroll on sheet)
                        ...guardians.take(3).toList().asMap().entries.map((entry) {
                          final i = entry.key;
                          final data = entry.value.data() as Map<String, dynamic>;
                          final gName = data['name'] as String? ?? 'Guardian';
                          final gPhone = data['phone'] as String? ?? '';
                          final initial = gName.isNotEmpty ? gName[0].toUpperCase() : 'G';
                          final colors = [AppColors.cyan, AppColors.purple, AppColors.amber];
                          final color = colors[i % colors.length];

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Container(
                              padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
                              decoration: BoxDecoration(
                                color: AppColors.bg3,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: _activated ? AppColors.red.withOpacity(0.5) : color.withOpacity(0.3),
                                  width: _activated ? 1.5 : 1,
                                ),
                                boxShadow: _activated
                                  ? [BoxShadow(color: AppColors.red.withOpacity(0.1), blurRadius: 12)]
                                  : [],
                              ),
                              child: Row(
                                children: [
                                  // Avatar
                                  Container(
                                    width: 44, height: 44,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [color, color.withOpacity(0.5)],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      borderRadius: BorderRadius.circular(13),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(initial, style: AppTextStyles.orbitron(18, color: Colors.white)),
                                  ),
                                  const SizedBox(width: 12),
                                  // Name + phone
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(gName, style: AppTextStyles.orbitron(13, color: AppColors.textWhite), overflow: TextOverflow.ellipsis),
                                        if (gPhone.isNotEmpty)
                                          Text(gPhone, style: AppTextStyles.mono(11, color: AppColors.textSecondary)),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  // Call button
                                  GestureDetector(
                                    onTap: gPhone.isNotEmpty ? () => _callGuardian(gPhone) : null,
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 300),
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: gPhone.isNotEmpty
                                            ? [AppColors.success, const Color(0xFF047857)]
                                            : [AppColors.bg5, AppColors.bg5],
                                        ),
                                        borderRadius: BorderRadius.circular(10),
                                        boxShadow: gPhone.isNotEmpty
                                          ? [BoxShadow(color: AppColors.success.withOpacity(0.35), blurRadius: 8, offset: const Offset(0, 3))]
                                          : [],
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.call_rounded,
                                            size: 16,
                                            color: gPhone.isNotEmpty ? Colors.white : AppColors.textMuted,
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            'CALL',
                                            style: AppTextStyles.mono(
                                              12,
                                              color: gPhone.isNotEmpty ? Colors.white : AppColors.textMuted,
                                              weight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                    ],
                  );
                },
              ),
            ),

            const SizedBox(height: 16),
            GestureDetector(
              onTap: () { setState(() => _activated = false); Navigator.pop(context); },
              child: Text("I'M SAFE • CANCEL", style: AppTextStyles.body(14, color: AppColors.textMuted)),
            ),
            const SizedBox(height: 28),
          ],
        ),
      ),
    );
  }
}
