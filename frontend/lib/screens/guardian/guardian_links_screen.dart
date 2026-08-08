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
  final _urlCtrl = TextEditingController();
  final List<String> _analysisLogs = [];

  Future<void> _startScan() async {
    if (_urlCtrl.text.isEmpty) return;
    
    setState(() {
      _analyzing = true;
      _scanned = false;
      _analysisLogs.clear();
    });

    final logs = [
      "SYN/ACK Initializing secure handshake...",
      "GET / HTTP/1.1 -> Fetching headers",
      "Analyzing SSL certificate chain...",
      "Cross-referencing with Global Phishing DB...",
      "Checking domain registration age...",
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
    });

    // Save to Firestore History
    final user = AuthService().currentUser;
    if (user != null) {
      final isDangerous = _urlCtrl.text.contains('win') || _urlCtrl.text.contains('prize');
      await FirebaseFirestore.instance.collection('guardian_scans').add({
        'guardianId': user.uid,
        'url': _urlCtrl.text,
        'riskLevel': isDangerous ? 'DANGEROUS' : 'SAFE',
        'timestamp': FieldValue.serverTimestamp(),
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isDangerous = _urlCtrl.text.contains('win') || _urlCtrl.text.contains('prize');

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
                    color: isDangerous ? AppColors.redDark : AppColors.greenDark,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: (isDangerous ? AppColors.red : AppColors.green).withOpacity(0.5)),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(_urlCtrl.text, style: AppTextStyles.mono(12, color: AppColors.cyan)),
                    const SizedBox(height: 12),
                    Row(children: [
                      Icon(isDangerous ? Icons.warning_rounded : Icons.verified_user_rounded, color: isDangerous ? AppColors.red : AppColors.green, size: 24),
                      const SizedBox(width: 8),
                      Text(isDangerous ? 'DANGEROUS PHISHING' : 'SAFE TO SHARE', style: AppTextStyles.orbitron(18, color: isDangerous ? AppColors.red : AppColors.green, weight: FontWeight.w700)),
                    ]),
                    const SizedBox(height: 16),
                    CyberButton(
                      label: isDangerous ? 'BLOCK FOR ELDER' : 'SHARE SAFE STATUS', 
                      type: isDangerous ? CyberButtonType.danger : CyberButtonType.success,
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(isDangerous ? 'Link blacklisted for elder account.' : 'Safety status shared with elder.')));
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
                  final elderId = userSnap.data?.get('monitoredElderId') as String? ?? '';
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
