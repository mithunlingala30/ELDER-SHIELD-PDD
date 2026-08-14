import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../theme/app_theme.dart';
import '../../widgets/nav_bar.dart';
import '../../services/auth_service.dart';
import '../../services/sms_service.dart';
import 'alert_detail_screen.dart';
import 'alert_history_screen.dart';
import 'manage_elders_screen.dart';
import 'guardian_notifications_screen.dart';
import 'guardian_links_screen.dart';
import 'weekly_report_screen.dart';
import 'alert_detail_screen.dart' as detail;
import '../../widgets/common_widgets.dart';

import '../../widgets/web_layout_wrapper.dart';

class GuardianHomeScreen extends StatefulWidget {
  const GuardianHomeScreen({super.key});
  @override
  State<GuardianHomeScreen> createState() => _GuardianHomeScreenState();
}

class _GuardianHomeScreenState extends State<GuardianHomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      const _DashboardTab(),
      const AlertHistoryScreen(),
      const GuardianLinksScreen(),
      const WeeklyReportScreen(),
      const detail.GuardianSettingsScreen(),
    ];
    final isDesktop = isWebDesktop(context);
    return WebLayoutWrapper(
      role: 'guardian',
      currentIndex: _tab,
      onTabSelected: (i) => setState(() => _tab = i),
      child: Scaffold(
        backgroundColor: isDesktop ? Colors.transparent : AppColors.bg2,
        body: screens[_tab],
        bottomNavigationBar: isDesktop
            ? null
            : GuardianNavBar(currentIndex: _tab, onTap: (i) => setState(() => _tab = i)),
      ),
    );
  }
}

class _DashboardTab extends StatelessWidget {
  const _DashboardTab();

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;

    return PremiumBackground(
      child: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('users').doc(user?.uid).snapshots(),
        builder: (context, userSnapshot) {
          String name = "Guardian";
          String elderName = "Unknown";
          String elderId = "";

          if (userSnapshot.hasData && userSnapshot.data!.exists) {
            final data = userSnapshot.data!.data() as Map<String, dynamic>?;
            name = data?['name'] ?? "Guardian";
            elderName = data?['monitoredElderName'] ?? "Unknown";
            elderId = data?['monitoredElderId'] ?? "";
          }

          return StreamBuilder<DocumentSnapshot>(
            stream: elderId.isNotEmpty
                ? FirebaseFirestore.instance.collection('users').doc(elderId).snapshots()
                : const Stream.empty(),
            builder: (context, elderProfileSnap) {
              String elderReferralCode = '';
              if (elderProfileSnap.hasData && elderProfileSnap.data!.exists) {
                final ep = elderProfileSnap.data!.data() as Map<String, dynamic>;
                elderReferralCode = ep['referralCode'] ?? '';
              }
              // Readable ID: referralCode if available, else first 8 chars of UID
              final elderDisplayId = elderId.isEmpty
                  ? 'No Elder Linked'
                  : elderReferralCode.isNotEmpty
                      ? elderReferralCode
                      : elderId.substring(0, 8).toUpperCase();

          return StreamBuilder<QuerySnapshot>(

            stream: elderId.isNotEmpty
                ? FirebaseFirestore.instance
                    .collection('users')
                    .doc(elderId)
                    .collection('alerts')
                    .orderBy('timestamp', descending: true)
                    .snapshots()
                : const Stream.empty(),
            builder: (context, alertSnapshot) {
              int highRiskCount = 0;
              int suspiciousCount = 0;
              int safeSideCount = 0;
              List<QueryDocumentSnapshot> alerts = [];

              if (alertSnapshot.hasData) {
                alerts = alertSnapshot.data!.docs;
                for (final doc in alerts) {
                  final data = doc.data() as Map<String, dynamic>;
                  final level = data['riskLevel'] as String? ?? 'SAFE';
                  if (level == 'HIGH') highRiskCount++;
                  else if (level == 'SUSPICIOUS') suspiciousCount++;
                  else safeSideCount++;
                }
              }

              if (isWebDesktop(context)) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('GUARDIAN COMMAND CENTER', style: AppTextStyles.mono(12, color: AppColors.primary, weight: FontWeight.bold).copyWith(letterSpacing: 2)),
                                Text('MONITORING: ${elderName.toUpperCase()}', style: AppTextStyles.heading(32), overflow: TextOverflow.ellipsis),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              color: (highRiskCount > 0 ? AppColors.error : AppColors.success).withOpacity(0.15),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: (highRiskCount > 0 ? AppColors.error : AppColors.success).withOpacity(0.4)),
                            ),
                            child: Row(
                              children: [
                                Icon(highRiskCount > 0 ? Icons.gpp_bad_rounded : Icons.shield_rounded, color: highRiskCount > 0 ? AppColors.error : AppColors.success, size: 18),
                                const SizedBox(width: 8),
                                Text(
                                  highRiskCount > 0 ? '$highRiskCount THREATS DETECTED' : 'SYSTEM STATUS: PROTECTED',
                                  style: AppTextStyles.mono(12, color: highRiskCount > 0 ? AppColors.error : AppColors.success, weight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Left Column (65%)
                          Expanded(
                            flex: 65,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Metrics 4-card grid
                                Row(
                                  children: [
                                    Expanded(child: _StatCard(value: highRiskCount.toString(), label: 'High Risk Alerts', color: AppColors.error, icon: Icons.warning_amber_rounded)),
                                    const SizedBox(width: 16),
                                    Expanded(child: _StatCard(value: safeSideCount.toString(), label: 'Safe Scans', color: AppColors.success, icon: Icons.check_circle_outline_rounded)),
                                    const SizedBox(width: 16),
                                    Expanded(child: _StatCard(value: suspiciousCount.toString(), label: 'Suspicious', color: AppColors.warning, icon: Icons.remove_red_eye_outlined)),
                                    const SizedBox(width: 16),
                                    Expanded(child: _StatCard(value: '99%', label: 'Security Score', color: AppColors.secondary, icon: Icons.analytics_outlined)),
                                  ],
                                ),
                                const SizedBox(height: 32),
                                SectionHeader(
                                  title: 'RECENT MONITORING ACTIVITY',
                                  action: 'FULL LOGS →',
                                  onAction: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AlertHistoryScreen())),
                                ),
                                const SizedBox(height: 16),
                                if (alerts.isEmpty)
                                  GlassCard(
                                    padding: const EdgeInsets.all(40),
                                    child: Center(child: Text('No activity logs found for monitored elder', style: AppTextStyles.body(14, color: AppColors.textMuted))),
                                  )
                                else
                                  ListView.separated(
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    itemCount: alerts.take(8).length,
                                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                                    itemBuilder: (context, i) {
                                      final doc = alerts[i];
                                      final data = doc.data() as Map<String, dynamic>;
                                      final sender = data['sender'] as String? ?? 'Unknown';
                                      final body = data['body'] as String? ?? '';
                                      final score = (data['riskScore'] as num?)?.toInt() ?? SmsService.calculateRiskScore(sender, body);
                                      final level = score >= 70 ? RiskLevel.high : (score >= 40 ? RiskLevel.suspicious : RiskLevel.safe);
                                      final timeStr = data['timestamp'] != null ? _formatTimestamp(data['timestamp'] as Timestamp) : 'Just now';

                                      return AlertCard(
                                        title: level == RiskLevel.high ? 'SECURITY ALERT' : (level == RiskLevel.suspicious ? 'SUSPICIOUS MSG' : 'SAFE MESSAGE'),
                                        subtitle: '${data['type']}: $sender',
                                        time: timeStr,
                                        level: level,
                                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AlertDetailScreen(alertData: data))),
                                        onCall: () async {
                                          final uData = userSnapshot.data?.data() as Map<String, dynamic>?;
                                          final phone = uData?['monitoredElderPhone'] as String? ?? '';
                                          if (phone.isNotEmpty) {
                                            final uri = Uri(scheme: 'tel', path: phone);
                                            if (await canLaunchUrl(uri)) await launchUrl(uri);
                                          }
                                        },
                                      );
                                    },
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 32),
                          // Right Column (35%)
                          Expanded(
                            flex: 35,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Monitored Elder details card
                                GlassCard(
                                  padding: const EdgeInsets.all(24),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(Icons.elderly_rounded, color: AppColors.primary, size: 24),
                                          const SizedBox(width: 10),
                                          Text('MONITORED SENIOR', style: AppTextStyles.mono(11, color: AppColors.primary, weight: FontWeight.bold)),
                                        ],
                                      ),
                                      const SizedBox(height: 16),
                                      Text(elderName, style: AppTextStyles.heading(20)),
                                      const SizedBox(height: 4),
                                      Text('ID: $elderDisplayId', style: AppTextStyles.mono(12, color: AppColors.textSecondary)),
                                      const SizedBox(height: 20),
                                      CyberButton(
                                        label: 'MANAGE ELDER LINK →',
                                        type: CyberButtonType.ghost,
                                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageEldersScreen())),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 24),
                                // Quick Call Emergency dial widget
                                GlassCard(
                                  padding: const EdgeInsets.all(24),
                                  borderColor: AppColors.secondary.withOpacity(0.3),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(Icons.phone_in_talk_rounded, color: AppColors.secondary, size: 24),
                                          const SizedBox(width: 10),
                                          Text('DIRECT INTERVENTION', style: AppTextStyles.mono(11, color: AppColors.secondary, weight: FontWeight.bold)),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Text('Call Monitored Senior Instantly', style: AppTextStyles.heading(15)),
                                      const SizedBox(height: 6),
                                      Text('Reach out directly if an alert or threat is triggered.', style: AppTextStyles.body(12, color: AppColors.textSecondary)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }

              return SafeArea(
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('GUARDIAN HQ', style: AppTextStyles.heading(24)),
                                    const SizedBox(height: 4),
                                    Text('Monitoring: $elderName', style: AppTextStyles.mono(12, color: AppColors.primary)),
                                  ],
                                ),
                                const Spacer(),
                                IconButton(
                                  icon: const Icon(Icons.notifications_none_rounded, color: Colors.white, size: 28),
                                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GuardianNotificationsScreen())),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  width: 44, height: 44,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(colors: [AppColors.primary, AppColors.secondary]),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white.withOpacity(0.2)),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(name.substring(0, 1).toUpperCase(), style: AppTextStyles.heading(18)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 32),
                            
                            // Shield status card
                            GlassCard(
                              padding: const EdgeInsets.all(24),
                              borderColor: highRiskCount > 0 ? AppColors.error.withOpacity(0.3) : AppColors.success.withOpacity(0.3),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: (highRiskCount > 0 ? AppColors.error : AppColors.success).withOpacity(0.15),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      highRiskCount > 0 ? Icons.gpp_bad_rounded : Icons.shield_rounded,
                                      color: highRiskCount > 0 ? AppColors.error : AppColors.success,
                                      size: 40,
                                    ),
                                  ),
                                  const SizedBox(width: 20),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          highRiskCount > 0 ? 'CRITICAL THREAT' : 'FULLY PROTECTED',
                                          style: AppTextStyles.heading(18, color: highRiskCount > 0 ? AppColors.error : AppColors.success),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          highRiskCount > 0 ? '$highRiskCount threat(s) detected' : 'All systems operating normally',
                                          style: AppTextStyles.body(14, color: AppColors.textSecondary),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 32),
                            Text('PROTECTION METRICS', style: AppTextStyles.heading(18)),
                            const SizedBox(height: 16),
                            
                            // Stats grid
                            GridView.count(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              crossAxisCount: 2,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                              childAspectRatio: 1.7,
                              children: [
                                _StatCard(value: highRiskCount.toString(), label: 'High Risk', color: AppColors.error, icon: Icons.warning_amber_rounded),
                                _StatCard(value: safeSideCount.toString(), label: 'Safe Scans', color: AppColors.success, icon: Icons.check_circle_outline_rounded),
                                _StatCard(value: suspiciousCount.toString(), label: 'Suspicious', color: AppColors.warning, icon: Icons.remove_red_eye_outlined),
                                _StatCard(value: '99%', label: 'Security Score', color: AppColors.secondary, icon: Icons.analytics_outlined),
                              ],
                            ),
                            const SizedBox(height: 32),
                            
                            SectionHeader(
                              title: 'RECENT ACTIVITY',
                              action: 'HISTORY →',
                              onAction: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AlertHistoryScreen())),
                            ),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ),
                    
                    if (elderId.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: SingleChildScrollView(
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 24),
                              child: GlassCard(
                                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 48),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.link_off_rounded, color: AppColors.textMuted, size: 64),
                                    const SizedBox(height: 24),
                                    Text('NO ELDER LINKED', style: AppTextStyles.heading(20)),
                                    const SizedBox(height: 12),
                                    Text('Link to start monitoring safety', textAlign: TextAlign.center, style: AppTextStyles.body(16, color: AppColors.textSecondary)),
                                    const SizedBox(height: 28),
                                    CyberButton(
                                      label: 'LINK NOW',
                                      type: CyberButtonType.primary,
                                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageEldersScreen())),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      )
                    else if (alerts.isEmpty)
                      SliverFillRemaining(
                        child: Center(
                          child: Text('No activity logs found', style: AppTextStyles.body(16, color: AppColors.textMuted)),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, i) {
                              final doc = alerts[i];
                              final data = doc.data() as Map<String, dynamic>;
                              final sender = data['sender'] as String? ?? 'Unknown';
                              final body = data['body'] as String? ?? '';
                              final score = (data['riskScore'] as num?)?.toInt() ??
                                  SmsService.calculateRiskScore(sender, body);
                              final level = score >= 70
                                  ? RiskLevel.high
                                  : score >= 40
                                      ? RiskLevel.suspicious
                                      : RiskLevel.safe;
                              final timeStr = data['timestamp'] != null
                                  ? _formatTimestamp(data['timestamp'] as Timestamp)
                                  : 'Just now';

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: AlertCard(
                                  title: level == RiskLevel.high
                                      ? 'SECURITY ALERT'
                                      : (level == RiskLevel.suspicious ? 'SUSPICIOUS MSG' : 'SAFE MESSAGE'),
                                  subtitle: '${data['type']}: $sender',
                                  time: timeStr,
                                  level: level,
                                  onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) => AlertDetailScreen(alertData: data))),
                                  onCall: () async {
                                    final uData = userSnapshot.data?.data() as Map<String, dynamic>?;
                                    final phone = uData?['monitoredElderPhone'] as String? ?? '';
                                    if (phone.isNotEmpty) {
                                      final uri = Uri(scheme: 'tel', path: phone);
                                      if (await canLaunchUrl(uri)) await launchUrl(uri);
                                    }
                                  },
                                ),
                              );
                            },
                            childCount: alerts.take(10).length,
                          ),
                        ),
                      ),
                    const SliverToBoxAdapter(child: SizedBox(height: 40)),
                  ],
                ),
              );
            },
          );
        },
      );
    },
  ),
);
}

  String _formatTimestamp(Timestamp ts) {
    final now = DateTime.now();
    final date = ts.toDate();
    final diff = now.difference(date);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${date.day}/${date.month}';
  }
}

class _StatCard extends StatelessWidget {
  final String value, label;
  final Color color;
  final IconData icon;
  const _StatCard({required this.value, required this.label, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color.withOpacity(0.8), size: 16),
          const SizedBox(height: 6),
          Text(value, style: AppTextStyles.heading(22, color: color)),
          const SizedBox(height: 2),
          Text(label.toUpperCase(), style: AppTextStyles.mono(9, color: AppColors.textSecondary, weight: FontWeight.bold)),
        ],
      ),
    );
  }
}
