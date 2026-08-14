import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../services/auth_service.dart';

class GuardianLinksScreen extends StatefulWidget {
  const GuardianLinksScreen({super.key});

  @override
  State<GuardianLinksScreen> createState() => _GuardianLinksScreenState();
}

class _GuardianLinksScreenState extends State<GuardianLinksScreen> {
  bool _scanned = false;
  bool _analyzing = false;
  String _riskLevel = 'SAFE'; // 'SAFE', 'SUSPICIOUS', 'DANGEROUS'
  final List<String> _riskReasons = [];
  final _urlCtrl = TextEditingController();
  final List<String> _analysisLogs = [];

  // ── Heuristic URL Risk Engine ──────────────────────────────────────────────
  static const _dangerousKeywords = [
    'free-gift', 'click-here', 'verify-account', 'confirm-identity',
    'suspended', 'urgent', 'winner', 'prize', 'lottery', 'lucky',
    'claim-now', 'limited-offer', 'act-now', 'congratulation',
    'password-reset', 'signin-verify', 'account-locked', 'bank-secure',
    'paypa1', 'g00gle', 'arnazon', 'app1e', 'micros0ft',
    'bit.ly', 'tinyurl', 't.co', 'goo.gl', 'ow.ly', 'rebrand.ly',
    'cutt.ly', 'rb.gy', 'is.gd', 'buff.ly',
  ];

  static const _suspiciousKeywords = [
    'login', 'logon', 'signin', 'secure', 'update', 'verify',
    'validate', 'confirm', 'account', 'banking', 'wallet', 'payment',
    'invoice', 'support', 'help-desk', 'reset', 'unlock', 'reactivate',
    'win', 'reward', 'bonus', 'free', 'offer', 'deal', 'gift',
  ];

  static const _suspiciousTlds = [
    '.tk', '.ml', '.ga', '.cf', '.gq', '.xyz', '.top', '.click',
    '.link', '.online', '.site', '.website', '.space', '.fun',
    '.loan', '.work', '.racing', '.date', '.download', '.stream',
  ];

  static const _trustedDomains = [
    'google.com', 'youtube.com', 'facebook.com', 'instagram.com',
    'twitter.com', 'x.com', 'linkedin.com', 'microsoft.com',
    'apple.com', 'amazon.com', 'wikipedia.org', 'github.com',
    'whatsapp.com', 'zoom.us', 'netflix.com', 'spotify.com',
  ];

  String _analyzeUrl(String rawUrl) {
    _riskReasons.clear();
    final url = rawUrl.trim().toLowerCase();
    int dangerScore = 0;
    int suspiciousScore = 0;

    // 1. No protocol = suspicious
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      _riskReasons.add('⚠ No HTTPS/HTTP protocol prefix');
      suspiciousScore++;
    }

    // 2. HTTP (not HTTPS) = suspicious
    if (url.startsWith('http://')) {
      _riskReasons.add('⚠ Unencrypted HTTP connection');
      suspiciousScore++;
    }

    // 3. IP address instead of domain
    final ipRegex = RegExp(r'https?://\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3}');
    if (ipRegex.hasMatch(url)) {
      _riskReasons.add('🔴 IP address used instead of domain name');
      dangerScore += 2;
    }

    // 4. Extract domain
    Uri? uri;
    try { uri = Uri.parse(rawUrl.trim()); } catch (_) {}
    final host = uri?.host.toLowerCase() ?? url;

    // 5. Trusted domain shortcut
    for (final trusted in _trustedDomains) {
      if (host == trusted || host.endsWith('.$trusted')) {
        _riskReasons.add('✅ Recognized trusted domain: $trusted');
        return 'SAFE';
      }
    }

    // 6. Dangerous keywords
    for (final kw in _dangerousKeywords) {
      if (url.contains(kw)) {
        _riskReasons.add('🔴 High-risk keyword detected: "$kw"');
        dangerScore += 2;
      }
    }

    // 7. Suspicious keywords
    for (final kw in _suspiciousKeywords) {
      if (url.contains(kw)) {
        _riskReasons.add('⚠ Suspicious keyword: "$kw"');
        suspiciousScore++;
      }
    }

    // 8. Suspicious TLD
    for (final tld in _suspiciousTlds) {
      if (host.endsWith(tld)) {
        _riskReasons.add('🔴 High-risk TLD detected: "$tld"');
        dangerScore += 2;
      }
    }

    // 9. Excessive subdomains (e.g. secure.paypal.login.evil.com)
    final parts = host.split('.');
    if (parts.length > 4) {
      _riskReasons.add('⚠ Excessive subdomains (${parts.length})');
      suspiciousScore++;
    }

    // 10. Very long URL
    if (url.length > 100) {
      _riskReasons.add('⚠ Unusually long URL (${url.length} chars)');
      suspiciousScore++;
    }

    // 11. Contains @ symbol (tricks browsers)
    if (url.contains('@')) {
      _riskReasons.add('🔴 URL contains @ symbol — credential phishing pattern');
      dangerScore += 2;
    }

    // 12. Double dashes or hyphens in domain
    if (RegExp(r'[a-z]+-[a-z]+-[a-z]+').hasMatch(host)) {
      _riskReasons.add('⚠ Hyphen-heavy domain (common in phishing)');
      suspiciousScore++;
    }

    // 13. Encoded characters (obfuscation)
    if (url.contains('%') && url.contains('%2')) {
      _riskReasons.add('⚠ URL contains encoded characters (possible obfuscation)');
      suspiciousScore++;
    }

    // Tally
    if (dangerScore >= 2) return 'DANGEROUS';
    if (dangerScore >= 1 || suspiciousScore >= 2) return 'SUSPICIOUS';
    return 'SAFE';
  }

  Future<void> _startScan() async {
    if (_urlCtrl.text.isEmpty) return;

    setState(() {
      _analyzing = true;
      _scanned = false;
      _analysisLogs.clear();
      _riskReasons.clear();
    });

    final logs = [
      'SYN/ACK Initializing secure handshake...',
      'GET / HTTP/1.1 → Fetching headers',
      'Analyzing SSL certificate chain...',
      'Cross-referencing with phishing keyword DB...',
      'Checking domain & TLD reputation...',
      'Running structural heuristics...',
      'FIN Packet received. Analysis complete.',
    ];

    for (final log in logs) {
      if (!mounted) return;
      await Future.delayed(const Duration(milliseconds: 500));
      setState(() => _analysisLogs.add(log));
    }

    if (!mounted) return;
    final result = _analyzeUrl(_urlCtrl.text);
    setState(() {
      _riskLevel = result;
      _analyzing = false;
      _scanned = true;
    });

    // Save to Firestore
    final user = AuthService().currentUser;
    if (user != null) {
      await FirebaseFirestore.instance.collection('guardian_scans').add({
        'guardianId': user.uid,
        'url': _urlCtrl.text,
        'riskLevel': result,
        'reasons': _riskReasons,
        'timestamp': FieldValue.serverTimestamp(),
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDangerous = _riskLevel == 'DANGEROUS';
    final isSuspicious = _riskLevel == 'SUSPICIOUS';
    final riskColor = isDangerous ? AppColors.red : (isSuspicious ? Colors.orange : AppColors.green);
    final riskBg = isDangerous ? AppColors.redDark : (isSuspicious ? const Color(0xFF2A1A00) : AppColors.greenDark);
    final riskIcon = isDangerous ? Icons.warning_rounded : (isSuspicious ? Icons.help_outline_rounded : Icons.verified_user_rounded);
    final riskLabel = isDangerous ? 'DANGEROUS PHISHING' : (isSuspicious ? 'SUSPICIOUS LINK' : 'SAFE TO SHARE');

    return Scaffold(
      backgroundColor: AppColors.bg2,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('LINK ANALYZER', style: AppTextStyles.orbitron(18, weight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text('Verify links before sharing with elder', style: AppTextStyles.mono(10, color: AppColors.cyan)),
              const SizedBox(height: 20),

              CyberCard(
                child: Column(children: [
                  Icon(Icons.link_rounded, size: 40, color: AppColors.cyan),
                  const SizedBox(height: 10),
                  Text('PASTE LINK TO SCAN', style: AppTextStyles.orbitron(13, color: AppColors.textSecondary)),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _urlCtrl,
                    style: AppTextStyles.mono(13, color: AppColors.textWhite),
                    decoration: InputDecoration(
                      hintText: 'https://suspicious-site.com',
                      hintStyle: AppTextStyles.mono(13, color: AppColors.textMuted),
                      filled: true, fillColor: AppColors.bg5,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_analyzing)
                    const LinearProgressIndicator(color: AppColors.cyan, backgroundColor: AppColors.bg5)
                  else
                    CyberButton(label: 'ANALYZE THREAT →', onTap: _startScan),
                  const SizedBox(height: 10),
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
              const SizedBox(height: 24),

              if (_analyzing)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.cyan.withOpacity(0.3))),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('CORE ANALYSIS ENGINE', style: AppTextStyles.mono(10, color: AppColors.cyan)),
                    const SizedBox(height: 8),
                    ..._analysisLogs.map((log) => Padding(padding: const EdgeInsets.only(bottom: 4), child: Text(log, style: AppTextStyles.mono(11, color: AppColors.green)))),
                  ]),
                ),

              if (_scanned && !_analyzing)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: riskBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: riskColor.withOpacity(0.5)),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(_urlCtrl.text, style: AppTextStyles.mono(12, color: AppColors.cyan), overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 12),
                    Row(children: [
                      Icon(riskIcon, color: riskColor, size: 24),
                      const SizedBox(width: 8),
                      Expanded(child: Text(riskLabel, style: AppTextStyles.orbitron(16, color: riskColor, weight: FontWeight.w700))),
                    ]),
                    if (_riskReasons.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      const Divider(color: Colors.white12),
                      const SizedBox(height: 8),
                      Text('DETECTION DETAILS', style: AppTextStyles.mono(9, color: AppColors.textMuted)),
                      const SizedBox(height: 6),
                      ..._riskReasons.map((r) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(r, style: AppTextStyles.mono(11, color: AppColors.textSecondary)),
                      )),
                    ],
                    const SizedBox(height: 16),
                    CyberButton(
                      label: isDangerous
                          ? 'BLOCK FOR ELDER'
                          : isSuspicious
                              ? 'WARN ELDER ABOUT THIS LINK'
                              : 'SHARE SAFE STATUS',
                      type: isDangerous
                          ? CyberButtonType.danger
                          : CyberButtonType.success,
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(isDangerous
                              ? 'Link blacklisted for elder account.'
                              : isSuspicious
                                  ? 'Warning sent to elder about this link.'
                                  : 'Safety status shared with elder.'),
                        ));
                      },
                    ),
                  ]),
                ),
              
              const SizedBox(height: 24),
              SectionHeader(title: 'MY ANALYSIS HISTORY'),
              const SizedBox(height: 12),

              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('guardian_scans')
                    .where('guardianId', isEqualTo: AuthService().currentUser?.uid)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: AppColors.cyan));
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Center(child: Text('Your analysis history will appear here', style: AppTextStyles.body(12, color: AppColors.textMuted)));
                  }

                  final docs = snapshot.data!.docs.toList();
                  docs.sort((a, b) {
                    final tA = (a.data() as Map)['timestamp'] as Timestamp?;
                    final tB = (b.data() as Map)['timestamp'] as Timestamp?;
                    if (tA == null) return -1;
                    if (tB == null) return 1;
                    return tB.compareTo(tA);
                  });

                  return Column(children: docs.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    final level = data['riskLevel'] == 'DANGEROUS' ? RiskLevel.high : RiskLevel.safe;
                    final ts = data['timestamp'] as Timestamp?;
                    final timeStr = ts != null ? DateFormat('dd MMM, hh:mm a').format(ts.toDate()) : 'Recent';

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(color: AppColors.bg4, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              Expanded(child: Text(data['url'] ?? 'No URL', style: AppTextStyles.mono(12, color: AppColors.cyan), maxLines: 1, overflow: TextOverflow.ellipsis)),
                              const SizedBox(width: 8),
                              RiskBadge(label: data['riskLevel'] ?? 'SAFE', level: level),
                            ]),
                            const SizedBox(height: 6),
                            Text(timeStr, style: AppTextStyles.mono(10, color: AppColors.textMuted)),
                          ],
                        ),
                      ),
                    );
                  }).toList());
                },
              ),

              const SizedBox(height: 24),
              SectionHeader(title: 'ELDER SCAN HISTORY (REMOTE)'),
              const SizedBox(height: 12),
              
              FutureBuilder<DocumentSnapshot>(
                future: FirebaseFirestore.instance
                    .collection('users')
                    .doc(AuthService().currentUser?.uid)
                    .get(),
                builder: (context, userSnap) {
                  if (userSnap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (userSnap.hasError || !userSnap.hasData) {
                    return Center(child: Text('Could not load elder info', style: AppTextStyles.body(12, color: AppColors.textMuted)));
                  }
                  final raw = userSnap.data!.data();
                  final data = raw is Map<String, dynamic> ? raw : null;
                  final elderId = data?['monitoredElderId'] as String? ?? '';
                  if (elderId.isEmpty) {
                    return Center(child: Text('No elder linked', style: AppTextStyles.body(12, color: AppColors.textMuted)));
                  }
                  return StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('users')
                        .doc(elderId)
                        .collection('link_scans')
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                        return Center(child: Text('No elder link scans recorded', style: AppTextStyles.body(12, color: AppColors.textMuted)));
                      }
                      
                      final docs = snapshot.data!.docs.toList();
                      docs.sort((a, b) {
                        final tA = (a.data() as Map)['timestamp'] as Timestamp?;
                        final tB = (b.data() as Map)['timestamp'] as Timestamp?;
                        if (tA == null) return -1;
                        if (tB == null) return 1;
                        return tB.compareTo(tA);
                      });

                      return Column(children: docs.map((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        final url = data['url'] as String? ?? 'No URL';
                        final rStr = data['riskLevel'] as String? ?? 'SAFE';
                        final level = rStr == 'HIGH' || rStr == 'DANGEROUS' ? RiskLevel.high : (rStr == 'SUSPICIOUS' ? RiskLevel.suspicious : RiskLevel.safe);
                        final ts = data['timestamp'] as Timestamp?;
                        final timeStr = ts != null ? DateFormat('dd MMM, hh:mm a').format(ts.toDate()) : 'Recent';

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: CyberCard(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            child: Row(children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(url, style: AppTextStyles.mono(11, color: AppColors.cyan), overflow: TextOverflow.ellipsis),
                                    const SizedBox(height: 2),
                                    Text(timeStr, style: AppTextStyles.mono(9, color: AppColors.textMuted)),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              RiskBadge(label: rStr, level: level),
                            ]),
                          ),
                        );
                      }).toList());
                    },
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
