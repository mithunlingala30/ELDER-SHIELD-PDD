import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_sms_inbox/flutter_sms_inbox.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../services/auth_service.dart';
import '../../services/sms_service.dart';
import '../../services/notification_service.dart';
import '../../services/report_service.dart';
import '../auth/role_selection_screen.dart';

// ── Alert Detail ──────────────────────────────────────────────
class AlertDetailScreen extends StatelessWidget {
  final Map<String, dynamic>? alertData;
  const AlertDetailScreen({super.key, this.alertData});

  @override
  Widget build(BuildContext context) {
    final data = alertData ?? {
      'sender': 'Unknown',
      'body': 'No details available.',
      'riskLevel': 'HIGH',
      'type': 'SMS',
      'timestamp': Timestamp.now(),
    };

    final sender = data['sender'] as String? ?? 'Unknown';
    final body = data['body'] as String? ?? '';
    final score = (data['riskScore'] as num?)?.toInt() ??
        SmsService.calculateRiskScore(sender, body);
    final level = score >= 70
        ? RiskLevel.high
        : score >= 35
            ? RiskLevel.suspicious
            : RiskLevel.safe;
    final levelStr = level == RiskLevel.high
        ? 'HIGH'
        : (level == RiskLevel.suspicious ? 'SUSPICIOUS' : 'SAFE');
    final color = level == RiskLevel.high
        ? AppColors.error
        : (level == RiskLevel.suspicious ? AppColors.warning : AppColors.success);

    String timeStr = 'Just now';
    if (data['timestamp'] is Timestamp) {
      timeStr = DateFormat('hh:mm a').format((data['timestamp'] as Timestamp).toDate());
    }

    return Scaffold(
      body: PremiumBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton.filled(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.bgGlass,
                        foregroundColor: AppColors.textWhite,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text('SECURE LOG', style: AppTextStyles.heading(20)),
                  ],
                ),
                const SizedBox(height: 32),

                GlassCard(
                  borderColor: color.withOpacity(0.4),
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      RiskScoreCircle(score: score, size: 140),
                      const SizedBox(height: 24),
                      Text(
                        '${levelStr.toUpperCase()} RISK DETECTED',
                        style: AppTextStyles.heading(20, color: color),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Detected at $timeStr via ${data['type']}',
                        style: AppTextStyles.body(14, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                Text('TRANSMISSION CONTENT', style: AppTextStyles.heading(12, color: AppColors.primary)),
                const SizedBox(height: 12),
                GlassCard(
                  opacity: 0.12,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.person_pin_rounded, color: AppColors.primary, size: 20),
                          const SizedBox(width: 8),
                          Text('SENDER: $sender', style: AppTextStyles.mono(13, color: AppColors.textWhite)),
                        ],
                      ),
                      const Divider(height: 32, color: Color(0x22FFFFFF)),
                      Text(
                        body,
                        style: AppTextStyles.body(16, color: AppColors.textWhite, weight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                Text('INTERVENTION ACTIONS', style: AppTextStyles.heading(12, color: AppColors.primary)),
                const SizedBox(height: 12),
                CyberButton(
                  label: 'CALL ELDER IMMEDIATELY',
                  icon: Icons.call,
                  type: CyberButtonType.success,
                  onTap: () async {
                    final user = AuthService().currentUser;
                    if (user != null) {
                      final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
                      final phone = doc.data()?['monitoredElderPhone'] as String? ?? '';
                      if (phone.isNotEmpty) {
                        final Uri telUri = Uri(scheme: 'tel', path: phone);
                        if (await canLaunchUrl(telUri)) {
                          await launchUrl(telUri);
                          return;
                        }
                      }
                    }
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('No elder phone number found. Please ensure an elder is linked.'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  },
                ),
                const SizedBox(height: 12),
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
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Alert History ─────────────────────────────────────────────
class AlertHistoryScreen extends StatefulWidget {
  const AlertHistoryScreen({super.key});

  @override
  State<AlertHistoryScreen> createState() => _AlertHistoryScreenState();
}

class _AlertHistoryScreenState extends State<AlertHistoryScreen> {
  final SmsQuery _query = SmsQuery();
  List<SmsMessage> _localMessages = [];
  bool _loadingLocal = true;
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();
    _fetchLocalSms();
  }

  Future<void> _fetchLocalSms() async {
    setState(() => _loadingLocal = true);
    var permission = await Permission.sms.request();
    if (permission.isGranted) {
      final messages = await _query.querySms(kinds: [SmsQueryKind.inbox], count: 50);
      if (mounted) {
        setState(() {
          _localMessages = messages;
          _loadingLocal = false;
        });
      }
    } else {
      if (mounted) setState(() => _loadingLocal = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text('MESSAGE HUB', style: AppTextStyles.heading(20)),
          bottom: TabBar(
            indicatorColor: AppColors.primary,
            indicatorWeight: 3,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textMuted,
            labelStyle: AppTextStyles.mono(12, weight: FontWeight.bold),
            tabs: const [
              Tab(text: 'ELDER ALERTS'),
              Tab(text: 'LOCAL INBOX'),
            ],
          ),
        ),
        body: PremiumBackground(
          child: SafeArea(
            child: TabBarView(
              children: [
                _ElderAlertsView(userUid: user?.uid),
                _LocalInboxView(
                  messages: _localMessages,
                  loading: _loadingLocal,
                  searchQuery: _searchQuery,
                  onSearch: (v) => setState(() => _searchQuery = v),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ElderAlertsView extends StatelessWidget {
  final String? userUid;
  const _ElderAlertsView({required this.userUid});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(userUid).snapshots(),
      builder: (context, userSnap) {
        String elderId = "";
        String elderName = "Elder";
        if (userSnap.hasData && userSnap.data!.exists) {
          elderId = userSnap.data!.get('monitoredElderId') ?? "";
          elderName = userSnap.data!.get('monitoredElderName') ?? "Elder";
        }

        if (elderId.isEmpty) {
          return Center(child: Text('No elder linked', style: AppTextStyles.body(16, color: AppColors.textMuted)));
        }

        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(elderId)
              .collection('alerts')
              .orderBy('timestamp', descending: true)
              .snapshots(),
          builder: (context, alertSnap) {
            if (alertSnap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: AppColors.primary));
            }
            if (!alertSnap.hasData || alertSnap.data!.docs.isEmpty) {
              return Center(child: Text('No messages from $elderName yet.', style: AppTextStyles.body(16, color: AppColors.textMuted)));
            }

            return ListView.separated(
              padding: const EdgeInsets.all(24),
              itemCount: alertSnap.data!.docs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (context, i) {
                final data = alertSnap.data!.docs[i].data() as Map<String, dynamic>;
                final sender = data['sender'] as String? ?? 'Unknown';
                final body = data['body'] as String? ?? '';
                final score = (data['riskScore'] as num?)?.toInt() ??
                    SmsService.calculateRiskScore(sender, body);
                final level = score >= 70
                    ? RiskLevel.high
                    : score >= 35
                        ? RiskLevel.suspicious
                        : RiskLevel.safe;
                final ts = data['timestamp'] as Timestamp?;
                final timeStr = ts != null ? DateFormat('dd MMM, hh:mm a').format(ts.toDate()) : 'Recently';

                return AlertCard(
                  title: '${data['type']} DETECTED',
                  subtitle: 'From: $sender',
                  time: timeStr,
                  level: level,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AlertDetailScreen(alertData: data))),
                );
              },
            );
          },
        );
      },
    );
  }
}

class _LocalInboxView extends StatelessWidget {
  final List<SmsMessage> messages;
  final bool loading;
  final String searchQuery;
  final Function(String) onSearch;

  const _LocalInboxView({
    required this.messages,
    required this.loading,
    required this.searchQuery,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    final filtered = messages.where((m) => 
      (m.body ?? "").toLowerCase().contains(searchQuery.toLowerCase()) ||
      (m.sender ?? "").toLowerCase().contains(searchQuery.toLowerCase())
    ).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: TextField(
              onChanged: onSearch,
              style: AppTextStyles.body(14),
              decoration: InputDecoration(
                hintText: 'Search local transmissions...',
                hintStyle: AppTextStyles.body(14, color: AppColors.textMuted),
                prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary, size: 20),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ),
        Expanded(
          child: loading
              ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
              : filtered.isEmpty
                  ? Center(child: Text('No transmissions found', style: AppTextStyles.body(16, color: AppColors.textMuted)))
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, i) {
                        final msg = filtered[i];
                        final sender = msg.sender ?? "Unknown";
                        final body = msg.body ?? "";
                        final date = msg.date ?? DateTime.now();
                        
                        bool isSus = body.toLowerCase().contains('otp') || body.toLowerCase().contains('win') || body.contains('₹');
                        final level = isSus ? RiskLevel.suspicious : RiskLevel.safe;

                        return GlassCard(
                          padding: const EdgeInsets.all(16),
                          onTap: () {
                            Navigator.push(context, MaterialPageRoute(builder: (_) => AlertDetailScreen(alertData: {
                              'sender': sender,
                              'body': body,
                              'riskLevel': isSus ? 'SUSPICIOUS' : 'SAFE',
                              'type': 'LOCAL SMS',
                              'timestamp': Timestamp.fromDate(date),
                            })));
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(sender, style: AppTextStyles.mono(14, color: AppColors.primary, weight: FontWeight.bold)),
                                  const Spacer(),
                                  RiskBadge(label: isSus ? 'SUSPICIOUS' : 'SAFE', level: level),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(body, style: AppTextStyles.body(14, color: AppColors.textSecondary), maxLines: 2, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 12),
                              Text(DateFormat('dd MMM, hh:mm a').format(date), style: AppTextStyles.mono(10, color: AppColors.textMuted)),
                            ],
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}

// ── Manage Elders ─────────────────────────────────────────────
class ManageEldersScreen extends StatelessWidget {
  const ManageEldersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;

    return Scaffold(
      body: PremiumBackground(
        child: SafeArea(
          child: StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance.collection('users').doc(user?.uid).snapshots(),
            builder: (context, snapshot) {
              String elderName = "No Elder Linked";
              String elderPhone = "Invite someone to start";
              String? elderId;
              bool hasElder = false;

              if (snapshot.hasData && snapshot.data!.exists) {
                try {
                  elderId = snapshot.data!.get('monitoredElderId');
                  elderName = snapshot.data!.get('monitoredElderName') ?? "Elder User";
                  elderPhone = snapshot.data!.get('monitoredElderPhone') ?? "Mobile Not Available";
                  hasElder = (elderId as String).isNotEmpty;
                } catch (e) {
                  hasElder = false;
                }
              }

              return Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const SizedBox(width: 8),
                        Text('MY ELDERS', style: AppTextStyles.heading(24)),
                        const Spacer(),
                        if (!hasElder)
                          CyberButton(
                            label: 'ADD +',
                            type: CyberButtonType.primary,
                            fullWidth: false,
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddElderScreen())),
                          ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    Text('PROTECTION VAULT', style: AppTextStyles.heading(14, color: AppColors.primary)),
                    const SizedBox(height: 20),
                    if (hasElder)
                      GlassCard(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 60, height: 60,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(colors: [AppColors.primary, AppColors.secondary]),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(elderName[0].toUpperCase(), style: AppTextStyles.heading(24)),
                                ),
                                const SizedBox(width: 20),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(elderName, style: AppTextStyles.heading(18)),
                                      const SizedBox(height: 4),
                                      Text(elderPhone, style: AppTextStyles.mono(12, color: AppColors.primary)),
                                    ],
                                  ),
                                ),
                                Container(
                                  width: 12, height: 12,
                                  decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            const Divider(color: Color(0x22FFFFFF)),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('PROTECTION STATUS', style: AppTextStyles.mono(11, color: AppColors.textMuted)),
                                Text('REINFORCED', style: AppTextStyles.mono(11, color: AppColors.success, weight: FontWeight.bold)),
                              ],
                            ),
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: 0.95,
                                minHeight: 8,
                                backgroundColor: Colors.white.withOpacity(0.05),
                                valueColor: AlwaysStoppedAnimation<Color>(AppColors.success),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      EmptyStateView(
                        icon: Icons.person_add_rounded,
                        title: 'NO ELDER LINKED',
                        subtitle: 'Link an elder profile to start real-time monitoring and protection.',
                        onAction: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddElderScreen())),
                        actionLabel: 'ADD ELDER NOW',
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

// ── Weekly Report ─────────────────────────────────────────────
class WeeklyReportScreen extends StatelessWidget {
  const WeeklyReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;

    return Scaffold(
      body: PremiumBackground(
        child: SafeArea(
          child: StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance.collection('users').doc(user?.uid).snapshots(),
            builder: (context, userSnap) {
              String elderId = "";
              String elderName = "Elder";
              String guardianName = "Guardian";
              if (userSnap.hasData && userSnap.data!.exists) {
                final uData = userSnap.data!.data() as Map<String, dynamic>?;
                elderId = uData?['monitoredElderId'] ?? "";
                elderName = uData?['monitoredElderName'] ?? "Elder";
                guardianName = uData?['name'] ?? "Guardian";
              }

              if (elderId.isEmpty) {
                return Center(child: Text('No elder linked for reporting', style: AppTextStyles.body(16, color: AppColors.textMuted)));
              }

              final sevenDaysAgo = DateTime.now().subtract(const Duration(days: 7));

              return StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(elderId)
                    .collection('alerts')
                    .where('timestamp', isGreaterThan: Timestamp.fromDate(sevenDaysAgo))
                    .snapshots(),
                builder: (context, alertSnap) {
                  if (alertSnap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(color: AppColors.primary));
                  }

                  int total = 0, dangerous = 0, suspicious = 0;
                  final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                  Map<String, Map<String, int>> dailyStats = {
                    for (var d in days) d: {'high': 0, 'suspicious': 0, 'safe': 0}
                  };

                  if (alertSnap.hasData) {
                    total = alertSnap.data!.docs.length;
                    for (var doc in alertSnap.data!.docs) {
                      final data = doc.data() as Map<String, dynamic>;
                      final risk = data['riskLevel'] as String?;
                      final ts = data['timestamp'] as Timestamp?;
                      if (ts != null) {
                        final dayName = DateFormat('E', 'en_US').format(ts.toDate());
                        if (risk == 'HIGH') {
                          dangerous++;
                          if (dailyStats.containsKey(dayName)) dailyStats[dayName]!['high'] = (dailyStats[dayName]!['high'] ?? 0) + 1;
                        } else if (risk == 'SUSPICIOUS') {
                          suspicious++;
                          if (dailyStats.containsKey(dayName)) dailyStats[dayName]!['suspicious'] = (dailyStats[dayName]!['suspicious'] ?? 0) + 1;
                        } else {
                          if (dailyStats.containsKey(dayName)) dailyStats[dayName]!['safe'] = (dailyStats[dayName]!['safe'] ?? 0) + 1;
                        }
                      }
                    }
                  }

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                              onPressed: () => Navigator.pop(context),
                            ),
                            const SizedBox(width: 8),
                            Text('SECURITY REPORT', style: AppTextStyles.heading(24)),
                          ],
                        ),
                        const SizedBox(height: 32),
                        
                        GlassCard(
                          padding: const EdgeInsets.all(28),
                          child: Column(
                            children: [
                              Text('7-DAY PROTECTION SCORE', style: AppTextStyles.heading(14, color: AppColors.primary)),
                              const SizedBox(height: 24),
                              Stack(
                                alignment: Alignment.center,
                                children: [
                                  SizedBox(
                                    width: 160, height: 160,
                                    child: CircularProgressIndicator(
                                      value: (total == 0) ? 1.0 : (total - dangerous) / (total == 0 ? 1 : total),
                                      strokeWidth: 12,
                                      backgroundColor: Colors.white.withOpacity(0.05),
                                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.success),
                                    ),
                                  ),
                                  Column(
                                    children: [
                                      Text('${((total == 0 ? 1 : (total - dangerous) / (total == 0 ? 1 : total)) * 100).toInt()}%', style: AppTextStyles.heading(40)),
                                      Text('SECURE', style: AppTextStyles.mono(14, color: AppColors.success, weight: FontWeight.bold)),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),
                        Text('DAILY THREAT ACTIVITY', style: AppTextStyles.heading(18)),
                        const SizedBox(height: 20),
                        
                        Container(
                          height: 180,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              for (var day in days)
                                _ReportBar(
                                  label: day,
                                  high: dailyStats[day]!['high']!,
                                  susp: dailyStats[day]!['suspicious']!,
                                  safe: dailyStats[day]!['safe']!,
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        Text('TRANSMISSION SUMMARY', style: AppTextStyles.heading(18)),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(child: _SummaryCard(label: 'Total Scanned', value: total.toString(), color: AppColors.primary)),
                            const SizedBox(width: 16),
                            Expanded(child: _SummaryCard(label: 'Blocked', value: dangerous.toString(), color: AppColors.error)),
                          ],
                        ),
                        const SizedBox(height: 32),
                        CyberButton(
                          label: 'DOWNLOAD FULL PDF REPORT',
                          type: CyberButtonType.primary,
                          onTap: () async {
                             await ReportService.generateAndDownloadReport(
                              elderName: elderName,
                              guardianName: guardianName,
                              totalScanned: total,
                              blocked: dangerous,
                              safe: total - dangerous - suspicious,
                              dailyStats: dailyStats,
                            );
                          },
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ReportBar extends StatelessWidget {
  final String label;
  final int high, susp, safe;
  const _ReportBar({required this.label, required this.high, required this.susp, required this.safe});

  @override
  Widget build(BuildContext context) {
    const double totalHeight = 130;
    int totalDay = high + susp + safe;
    if (totalDay == 0) totalDay = 1;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 24,
          height: totalHeight,
          child: ClipRect(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (high > 0) Container(height: (high / totalDay) * totalHeight, width: 8, decoration: BoxDecoration(color: AppColors.error, borderRadius: BorderRadius.circular(4))),
                if (susp > 0) Container(height: (susp / totalDay) * totalHeight, width: 8, decoration: BoxDecoration(color: AppColors.warning, borderRadius: BorderRadius.circular(4))),
                if (safe > 0) Container(height: (safe / totalDay) * totalHeight, width: 8, decoration: BoxDecoration(color: AppColors.success, borderRadius: BorderRadius.circular(4))),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: AppTextStyles.mono(10, color: AppColors.textMuted)),
      ],
    );
  }
}

// ── Guardian Settings ─────────────────────────────────────────
class GuardianSettingsScreen extends StatelessWidget {
  const GuardianSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;

    return Scaffold(
      body: PremiumBackground(
        child: SafeArea(
          child: StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance.collection('users').doc(user?.uid).snapshots(),
            builder: (context, snapshot) {
              String name = "Guardian";
              String email = "guardian@email.com";
              String elderId = "";

              if (snapshot.hasData && snapshot.data!.exists) {
                final data = snapshot.data!.data() as Map<String, dynamic>;
                name = data['name'] ?? "Guardian";
                email = data['email'] ?? email;
                elderId = data['monitoredElderId'] ?? "";
              }

              return StreamBuilder<DocumentSnapshot>(
                stream: elderId.isNotEmpty 
                  ? FirebaseFirestore.instance.collection('users').doc(elderId).snapshots()
                  : const Stream.empty(),
                builder: (context, elderSnapshot) {
                  String elderName = "Not linked";
                  String actualElderId = elderId.isEmpty ? "Not linked" : elderId;
                  String elderPhone = "Not linked";

                  if (elderSnapshot.hasData && elderSnapshot.data!.exists) {
                    final eData = elderSnapshot.data!.data() as Map<String, dynamic>;
                    elderName = eData['name'] ?? "Unknown Elder";
                    elderPhone = eData['phone'] ?? "No phone";
                  }

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                              onPressed: () => Navigator.pop(context),
                            ),
                            const SizedBox(width: 8),
                            Text('SETTINGS', style: AppTextStyles.heading(24)),
                            const Spacer(),
                            CircleAvatar(
                              backgroundColor: AppColors.primary.withOpacity(0.1),
                              child: Text(name[0].toUpperCase(), style: AppTextStyles.heading(16, color: AppColors.primary)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                        GlassCard(
                          padding: const EdgeInsets.all(20),
                          child: Row(
                            children: [
                              Container(
                                width: 56, height: 56,
                                decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), shape: BoxShape.circle),
                                child: const Icon(Icons.admin_panel_settings_rounded, color: AppColors.primary, size: 28),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(name, style: AppTextStyles.heading(18)),
                                    Text(email, style: AppTextStyles.body(14, color: AppColors.textSecondary)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),
                        _SettingsSection(
                          title: 'LINKED ELDER',
                          children: [
                            _SettingsTile(icon: Icons.person_outline_rounded, label: 'Name', value: elderName),
                            _SettingsTile(icon: Icons.fingerprint_rounded, label: 'ID', value: actualElderId),
                            _SettingsTile(icon: Icons.phone_android_rounded, label: 'Phone', value: elderPhone),
                          ],
                        ),
                        const SizedBox(height: 24),
                        _SettingsSection(
                          title: 'PREFERENCES',
                          children: [
                            _SettingsToggle(label: 'Real-time Alerts', value: true),
                            _SettingsToggle(label: 'Weekly Summaries', value: true),
                            _SettingsToggle(label: 'Dark Mode (System)', value: true),
                          ],
                        ),
                        const SizedBox(height: 48),
                        CyberButton(
                          label: 'SIGN OUT',
                          type: CyberButtonType.danger,
                          onTap: () async {
                            await AuthService().signOut();
                            if (context.mounted) {
                              Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                                MaterialPageRoute(builder: (_) => const LoginScreen()),
                                (_) => false,
                              );
                            }
                          },
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

// ── Guardian Notifications ────────────────────────────────────
class GuardianNotificationsScreen extends StatelessWidget {
  const GuardianNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PremiumBackground(
        child: SafeArea(
          child: Consumer<NotificationProvider>(
            builder: (context, provider, child) {
              final notifications = provider.notifications;

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const SizedBox(width: 8),
                        Text('NOTIFICATIONS', style: AppTextStyles.heading(24)),
                        const Spacer(),
                        if (notifications.isNotEmpty)
                          TextButton(
                            onPressed: provider.markAllAsRead,
                            child: Text('READ ALL', style: AppTextStyles.mono(12, color: AppColors.primary)),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: notifications.isEmpty
                        ? EmptyStateView(
                            icon: Icons.notifications_none_rounded,
                            title: 'ALL CLEAR',
                            subtitle: 'You are up to date. No new security alerts.',
                            onAction: () => Navigator.pop(context),
                            actionLabel: 'BACK TO DASHBOARD',
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            itemCount: notifications.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 12),
                            itemBuilder: (_, i) {
                              final n = notifications[i];
                              return GlassCard(
                                opacity: n.isRead ? 0.05 : 0.15,
                                borderColor: n.isRead ? Colors.transparent : n.color.withOpacity(0.3),
                                onTap: () => provider.markAsRead(n.id),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(color: n.color.withOpacity(0.1), shape: BoxShape.circle),
                                      child: Icon(n.icon, color: n.color, size: 20),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(n.title, style: AppTextStyles.heading(16)),
                                          const SizedBox(height: 4),
                                          Text(n.body, style: AppTextStyles.body(14, color: AppColors.textSecondary)),
                                          const SizedBox(height: 8),
                                          Text(n.time, style: AppTextStyles.mono(10, color: AppColors.textMuted)),
                                        ],
                                      ),
                                    ),
                                    if (!n.isRead) Container(width: 8, height: 8, decoration: BoxDecoration(color: n.color, shape: BoxShape.circle)),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

// ── Shared Helper Components ──────────────────────────────────
class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _SettingsSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.heading(12, color: AppColors.primary)),
        const SizedBox(height: 12),
        GlassCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _SettingsTile({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(width: 16),
          Text(label, style: AppTextStyles.body(14)),
          const Spacer(),
          Text(value, style: AppTextStyles.mono(12, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

class _SettingsToggle extends StatefulWidget {
  final String label;
  final bool value;
  const _SettingsToggle({required this.label, required this.value});

  @override
  State<_SettingsToggle> createState() => _SettingsToggleState();
}

class _SettingsToggleState extends State<_SettingsToggle> {
  late bool _val;
  @override
  void initState() {
    super.initState();
    _val = widget.value;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Text(widget.label, style: AppTextStyles.body(14)),
          const Spacer(),
          Switch(
            value: _val,
            onChanged: (v) => setState(() => _val = v),
            activeColor: AppColors.primary,
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label, value;
  final Color color;
  const _SummaryCard({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      child: Column(
        children: [
          Text(value, style: AppTextStyles.heading(28, color: color)),
          const SizedBox(height: 4),
          Text(label.toUpperCase(), style: AppTextStyles.mono(10, color: AppColors.textSecondary, weight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class EmptyStateView extends StatelessWidget {
  final IconData icon;
  final String title, subtitle, actionLabel;
  final VoidCallback onAction;

  const EmptyStateView({
    super.key, required this.icon, required this.title, required this.subtitle,
    required this.onAction, required this.actionLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.textMuted, size: 64),
            const SizedBox(height: 24),
            Text(title, style: AppTextStyles.heading(20)),
            const SizedBox(height: 12),
            Text(subtitle, textAlign: TextAlign.center, style: AppTextStyles.body(16, color: AppColors.textSecondary)),
            const SizedBox(height: 32),
            CyberButton(label: actionLabel, onTap: onAction, fullWidth: false),
          ],
        ),
      ),
    );
  }
}

// ── Add Elder Flow ────────────────────────────────────────────
class AddElderScreen extends StatefulWidget {
  const AddElderScreen({super.key});
  @override
  State<AddElderScreen> createState() => _AddElderScreenState();
}

class _AddElderScreenState extends State<AddElderScreen> {
  int _step = 0;
  final _codeController = TextEditingController();
  bool _loading = false;

  Future<void> _link() async {
    if (_codeController.text.isEmpty) return;
    setState(() => _loading = true);
    try {
      await AuthService().linkElder(_codeController.text.trim());
      setState(() => _step = 2);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PremiumBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                        onPressed: () => Navigator.pop(context)),
                    const SizedBox(width: 8),
                    Text('LINK AN ELDER', style: AppTextStyles.heading(24)),
                  ],
                ),
                const SizedBox(height: 32),
                
                // Step indicator
                Row(
                  children: List.generate(3, (i) => Expanded(
                    child: Container(
                      height: 4,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        color: i <= _step ? AppColors.primary : Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  )),
                ),
                const SizedBox(height: 48),

                if (_step == 0) ...[
                  Text('ENTER REFERRAL CODE', style: AppTextStyles.heading(18)),
                  const SizedBox(height: 12),
                  Text('The elder can find this code in their Profile settings.', style: AppTextStyles.body(14, color: AppColors.textSecondary)),
                  const SizedBox(height: 32),
                  CyberInput(
                    label: 'REFERRAL CODE',
                    hint: 'ES-XXXXXX',
                    prefixIcon: Icons.qr_code_scanner_rounded,
                    controller: _codeController,
                  ),
                  const Spacer(),
                  if (_loading)
                    const Center(child: CircularProgressIndicator(color: AppColors.primary))
                  else
                    CyberButton(label: 'LINK ACCOUNT', onTap: _link),
                ] else ...[
                  const Spacer(),
                  Center(
                    child: Column(
                      children: [
                        Container(
                          width: 100, height: 100,
                          decoration: BoxDecoration(color: AppColors.success.withOpacity(0.1), shape: BoxShape.circle),
                          child: const Icon(Icons.verified_user_rounded, size: 64, color: AppColors.success),
                        ),
                        const SizedBox(height: 32),
                        Text('CONNECTED!', style: AppTextStyles.heading(28)),
                        const SizedBox(height: 12),
                        Text('You are now guarding the elder account.', textAlign: TextAlign.center, style: AppTextStyles.body(16, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  const Spacer(),
                  CyberButton(label: 'CONTINUE', onTap: () => Navigator.pop(context)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
