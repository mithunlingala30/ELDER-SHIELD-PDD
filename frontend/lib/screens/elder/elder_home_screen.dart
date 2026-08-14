import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_sms_inbox/flutter_sms_inbox.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../services/notification_service.dart';
import '../../widgets/nav_bar.dart';
import '../../services/auth_service.dart';
import '../../services/sms_service.dart';
import '../../services/sms_monitor_service.dart';
import 'sms_inbox_screen.dart';
import 'sms_detail_screen.dart';
import 'link_scanner_screen.dart';
import 'emergency_hub_screen.dart';
import '../guardian/weekly_report_screen.dart';
import 'elder_settings_screen.dart';
import 'elder_notifications_screen.dart';

import '../../widgets/web_layout_wrapper.dart';

class ElderHomeScreen extends StatefulWidget {
  const ElderHomeScreen({super.key});
  @override
  State<ElderHomeScreen> createState() => _ElderHomeScreenState();
}

class _ElderHomeScreenState extends State<ElderHomeScreen> {
  int _tab = 0;
  bool _syncing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAndInitSmsSync();
    });
  }

  Future<void> _checkAndInitSmsSync() async {
    if (!mounted || kIsWeb) return;
    final notifProvider = Provider.of<NotificationProvider>(context, listen: false);
    final smsService = SmsMonitorService();
    final isEnabled = await smsService.isSyncEnabled();

    if (!isEnabled) {
      // Prompt sync permission whenever the user logs in
      _showSmsConsentBottomSheet(notifProvider);
    } else {
      final smsStatus = await Permission.sms.status;
      if (!smsStatus.isGranted) {
        _showSmsConsentBottomSheet(notifProvider);
      } else {
        if (mounted) setState(() => _syncing = true);
        await smsService.startMonitoringAfterLogin(notifProvider);
        await smsService.syncAllSmsToFirestore();
        if (mounted) setState(() => _syncing = false);
      }
    }
  }

  void _showSmsConsentBottomSheet(NotificationProvider notifProvider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        decoration: BoxDecoration(
          color: AppColors.bg3,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border.all(color: AppColors.primary.withOpacity(0.35), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.15),
              blurRadius: 30,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.textMuted.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Glowing Shield Icon
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.15),
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primary.withOpacity(0.4), width: 1.5),
              ),
              child: const Icon(Icons.security_rounded, color: AppColors.primary, size: 40),
            ),
            const SizedBox(height: 18),

            Text(
              'GUARDIAN SMS SHIELD',
              style: AppTextStyles.orbitron(18, color: AppColors.textWhite, weight: FontWeight.w800),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              'Allow ElderShield to sync incoming SMS messages so your linked guardian can monitor threat alerts and protect you from cyber fraud.',
              style: AppTextStyles.body(14, color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),

            // Benefits list
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.bg4,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  _ConsentFeatureRow(
                    icon: Icons.search_rounded,
                    title: 'Real-time Scam Detection',
                    subtitle: 'Detects OTP theft, phishing links, and fake bank calls.',
                  ),
                  const Divider(height: 16, color: AppColors.border),
                  _ConsentFeatureRow(
                    icon: Icons.supervisor_account_rounded,
                    title: 'Live Guardian Alerts',
                    subtitle: 'Sends threat notifications to your trusted guardians.',
                  ),
                  const Divider(height: 16, color: AppColors.border),
                  _ConsentFeatureRow(
                    icon: Icons.toggle_on_rounded,
                    title: 'Full Control',
                    subtitle: 'You can pause or stop message syncing anytime in Settings.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Allow button
            SizedBox(
              width: double.infinity,
              child: CyberButton(
                label: 'ALLOW ACCESS & SYNC',
                type: CyberButtonType.primary,
                onTap: () async {
                  Navigator.pop(ctx);
                  if (mounted) setState(() => _syncing = true);
                  final success = await SmsMonitorService().requestAndEnable(notifProvider);
                  if (mounted) {
                    setState(() => _syncing = false);
                    if (success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('SMS sync enabled! Your messages are now monitored and protected.'),
                          backgroundColor: AppColors.success,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('SMS permission was not granted. You can enable it in Settings anytime.'),
                          backgroundColor: AppColors.amber,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  }
                },
              ),
            ),
            const SizedBox(height: 12),

            // Not now button
            TextButton(
              onPressed: () {
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: Text(
                'NOT NOW',
                style: AppTextStyles.mono(12, color: AppColors.textMuted),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      _HomeTab(syncing: _syncing),
      const SmsInboxScreen(),
      const LinkScannerScreen(),
      const WeeklyReportScreen(),
      const ElderSettingsScreen(),
    ];
    final isDesktop = isWebDesktop(context);
    return WebLayoutWrapper(
      role: 'elder',
      currentIndex: _tab,
      onTabSelected: (i) => setState(() => _tab = i),
      child: Scaffold(
        backgroundColor: isDesktop ? Colors.transparent : AppColors.bg2,
        body: screens[_tab],
        bottomNavigationBar: isDesktop
            ? null
            : ElderNavBar(
                currentIndex: _tab, onTap: (i) => setState(() => _tab = i)),
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  final bool syncing;
  const _HomeTab({this.syncing = false});

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;

    return PremiumBackground(
      child: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('users').doc(user?.uid).snapshots(),
        builder: (context, snapshot) {
          String name = "User";
          if (snapshot.hasData && snapshot.data!.exists) {
            final data = snapshot.data!.data() as Map<String, dynamic>?;
            name = data?['name'] ?? "User";
          }

          return StreamBuilder<QuerySnapshot>(
            stream: user?.uid != null
              ? FirebaseFirestore.instance
                  .collection('users')
                  .where('monitoredElderId', isEqualTo: user!.uid)
                  .snapshots()
              : const Stream.empty(),
            builder: (context, guardianSnap) {
              final guardianDocs = guardianSnap.data?.docs ?? [];
              final isDesktop = isWebDesktop(context);

              if (isDesktop) {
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
                                Text('PROTECTION DASHBOARD', style: AppTextStyles.mono(12, color: AppColors.primary, weight: FontWeight.bold).copyWith(letterSpacing: 2)),
                                Text('WELCOME BACK, ${name.toUpperCase()}', style: AppTextStyles.heading(32), overflow: TextOverflow.ellipsis),
                              ],
                            ),
                          ),
                          if (syncing)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
                              child: Row(
                                children: [
                                  const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary)),
                                  const SizedBox(width: 8),
                                  Text('Syncing Vault...', style: AppTextStyles.mono(12, color: AppColors.primary)),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Left main column (65%)
                          Expanded(
                            flex: 65,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Security Status Hero Card
                                GlassCard(
                                  padding: const EdgeInsets.all(32),
                                  child: Row(
                                    children: [
                                      Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          Container(
                                            width: 90, height: 90,
                                            decoration: BoxDecoration(
                                              color: AppColors.success.withOpacity(0.1),
                                              shape: BoxShape.circle,
                                              boxShadow: [
                                                BoxShadow(color: AppColors.success.withOpacity(0.2), blurRadius: 40, spreadRadius: 5),
                                              ],
                                            ),
                                          ),
                                          const Icon(Icons.shield_rounded, size: 56, color: AppColors.success),
                                        ],
                                      ),
                                      const SizedBox(width: 24),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text('YOUR VAULT IS FULLY SECURE', style: AppTextStyles.heading(22, color: AppColors.success)),
                                            const SizedBox(height: 6),
                                            Text('AI Threat Engine is actively scanning SMS, Links, and Calls in real time.', style: AppTextStyles.body(14, color: AppColors.textSecondary)),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 32),
                                SectionHeader(
                                  title: 'RECENT MESSAGES & ALERTS',
                                  action: 'VIEW ALL INBOX →',
                                  onAction: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SmsInboxScreen())),
                                ),
                                const SizedBox(height: 16),
                                _RecentSmsList(syncing: syncing),
                              ],
                            ),
                          ),
                          const SizedBox(width: 32),
                          // Right sidebar column (35%)
                          Expanded(
                            flex: 35,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Connected Guardian
                                GlassCard(
                                  padding: const EdgeInsets.all(20),
                                  borderColor: AppColors.primary.withOpacity(0.3),
                                  child: guardianDocs.isEmpty
                                      ? Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text('CONNECTED GUARDIAN', style: AppTextStyles.mono(11, color: AppColors.primary, weight: FontWeight.bold)),
                                            const SizedBox(height: 12),
                                            Text('No Guardian Linked', style: AppTextStyles.heading(16, color: AppColors.textSecondary)),
                                            const SizedBox(height: 4),
                                            Text('Share your referral code to connect family monitor', style: AppTextStyles.body(12, color: AppColors.textMuted)),
                                          ],
                                        )
                                      : Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text('CONNECTED GUARDIAN', style: AppTextStyles.mono(11, color: AppColors.primary, weight: FontWeight.bold)),
                                            const SizedBox(height: 12),
                                            ...guardianDocs.map((doc) {
                                              final data = doc.data() as Map<String, dynamic>;
                                              final gName = data['name'] as String? ?? 'Guardian';
                                              final gPhone = data['phone'] as String? ?? '';
                                              return Row(
                                                children: [
                                                  Container(
                                                    width: 42, height: 42,
                                                    decoration: BoxDecoration(
                                                      gradient: const LinearGradient(colors: [AppColors.primary, AppColors.secondary]),
                                                      borderRadius: BorderRadius.circular(12),
                                                    ),
                                                    alignment: Alignment.center,
                                                    child: Text(gName.isNotEmpty ? gName[0].toUpperCase() : 'G', style: AppTextStyles.heading(16)),
                                                  ),
                                                  const SizedBox(width: 12),
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Text(gName, style: AppTextStyles.heading(15)),
                                                        if (gPhone.isNotEmpty) Text(gPhone, style: AppTextStyles.mono(11, color: AppColors.textSecondary)),
                                                      ],
                                                    ),
                                                  ),
                                                  const Icon(Icons.verified_user_rounded, color: AppColors.primary, size: 20),
                                                ],
                                              );
                                            }),
                                          ],
                                        ),
                                ),
                                const SizedBox(height: 24),
                                // Emergency Fraud Helpline Widget
                                GlassCard(
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(Icons.phone_in_talk_rounded, color: AppColors.error, size: 20),
                                          const SizedBox(width: 8),
                                          Text('EMERGENCY FRAUD HELPLINE', style: AppTextStyles.mono(11, color: AppColors.error, weight: FontWeight.bold)),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Text('National Cyber Crime Helpline: 1930', style: AppTextStyles.heading(14)),
                                      const SizedBox(height: 4),
                                      Text('Call 1930 within the 2-hour Golden Hour to freeze unauthorized bank transfers.', style: AppTextStyles.body(12, color: AppColors.textSecondary)),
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
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('WELCOME BACK,', style: AppTextStyles.mono(12, color: AppColors.primary, weight: FontWeight.bold).copyWith(letterSpacing: 2)),
                                  Text(name.toUpperCase(), style: AppTextStyles.heading(28), overflow: TextOverflow.ellipsis),
                                ],
                              ),
                            ),
                            // Sync indicator
                            if (syncing)
                              Padding(
                                padding: const EdgeInsets.only(right: 12),
                                child: Row(
                                  children: [
                                    const SizedBox(
                                      width: 14, height: 14,
                                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                                    ),
                                    const SizedBox(width: 6),
                                    Text('Syncing...', style: AppTextStyles.mono(10, color: AppColors.primary)),
                                  ],
                                ),
                              ),
                            Consumer<NotificationProvider>(
                              builder: (context, provider, child) {
                                final unreadCount = provider.unreadCount;
                                return GestureDetector(
                                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ElderNotificationsScreen())),
                                  child: Stack(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.05),
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(color: Colors.white.withOpacity(0.1)),
                                        ),
                                        child: const Icon(Icons.notifications_none_rounded, color: Colors.white, size: 24),
                                      ),
                                      if (unreadCount > 0)
                                        Positioned(
                                          right: 6, top: 6,
                                          child: Container(
                                            width: 10, height: 10,
                                            decoration: const BoxDecoration(color: AppColors.error, shape: BoxShape.circle),
                                          ),
                                        ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                        
                        // Main Security Card
                        GlassCard(
                          padding: const EdgeInsets.all(28),
                          child: Column(
                            children: [
                              Stack(
                                alignment: Alignment.center,
                                children: [
                                  Container(
                                    width: 120, height: 120,
                                    decoration: BoxDecoration(
                                      color: AppColors.success.withOpacity(0.1),
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(color: AppColors.success.withOpacity(0.2), blurRadius: 40, spreadRadius: 5),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.shield_rounded, size: 80, color: AppColors.success),
                                ],
                              ),
                              const SizedBox(height: 20),
                              Text('YOUR VAULT IS SECURE', style: AppTextStyles.heading(20, color: AppColors.success)),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle)),
                                  const SizedBox(width: 8),
                                  Text('Real-time Protection Active', style: AppTextStyles.body(14, color: AppColors.textSecondary)),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),
                        
                        // ── Guardian Card(s) — live query ──
                        GlassCard(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                          borderColor: AppColors.primary.withOpacity(0.3),
                          child: guardianDocs.isEmpty
                            ? Row(
                                children: [
                                  Container(
                                    width: 46, height: 46,
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(13),
                                    ),
                                    alignment: Alignment.center,
                                    child: const Icon(Icons.person_add_rounded, color: AppColors.primary, size: 22),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('CONNECTED GUARDIAN', style: AppTextStyles.mono(10, color: AppColors.primary, weight: FontWeight.bold)),
                                        const SizedBox(height: 2),
                                        Text('No Guardian Linked', style: AppTextStyles.heading(15, color: AppColors.textSecondary)),
                                        Text('Share your referral code to invite a guardian', style: AppTextStyles.mono(10, color: AppColors.textMuted)),
                                      ],
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    guardianDocs.length == 1
                                      ? 'CONNECTED GUARDIAN'
                                      : 'CONNECTED GUARDIANS (${guardianDocs.length})',
                                    style: AppTextStyles.mono(10, color: AppColors.primary, weight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 10),
                                  ...guardianDocs.asMap().entries.map((entry) {
                                    final idx = entry.key;
                                    final data = entry.value.data() as Map<String, dynamic>;
                                    final gName = data['name'] as String? ?? 'Guardian';
                                    final gPhone = data['phone'] as String? ?? '';
                                    return Column(
                                      children: [
                                        if (idx > 0) const Divider(height: 16, color: Color(0x22FFFFFF)),
                                        Row(
                                          children: [
                                            Container(
                                              width: 42, height: 42,
                                              decoration: BoxDecoration(
                                                gradient: LinearGradient(colors: [AppColors.primary, AppColors.secondary]),
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              alignment: Alignment.center,
                                              child: Text(gName.isNotEmpty ? gName[0].toUpperCase() : 'G', style: AppTextStyles.heading(16)),
                                            ),
                                            const SizedBox(width: 14),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(gName, style: AppTextStyles.heading(15)),
                                                  if (gPhone.isNotEmpty)
                                                    Text(gPhone, style: AppTextStyles.mono(11, color: AppColors.textSecondary)),
                                                ],
                                              ),
                                            ),
                                            const Icon(Icons.verified_user_rounded, color: AppColors.primary, size: 18),
                                          ],
                                        ),
                                      ],
                                    );
                                  }),
                                ],
                              ),
                        ),
                        const SizedBox(height: 24),
                        
                        SectionHeader(
                          title: 'RECENT MESSAGES',
                          action: 'VIEW ALL',
                          onAction: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SmsInboxScreen())),
                        ),
                        const SizedBox(height: 16),
                        _RecentSmsList(syncing: syncing),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
            }, // end guardian StreamBuilder builder
          ); // end StreamBuilder<QuerySnapshot>
        }, // end profile StreamBuilder builder
      ),
    );
  }
}



/// Shows the 3 most recent messages directly from device SMS inbox, with Firestore fallback
class _RecentSmsList extends StatefulWidget {
  final bool syncing;
  const _RecentSmsList({super.key, this.syncing = false});

  @override
  State<_RecentSmsList> createState() => _RecentSmsListState();
}

class _RecentSmsListState extends State<_RecentSmsList> {
  final SmsQuery _query = SmsQuery();
  List<SmsMessage> _messages = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadTopSms();
  }

  @override
  void didUpdateWidget(covariant _RecentSmsList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.syncing && !widget.syncing) {
      _loadTopSms();
    }
  }

  Future<void> _loadTopSms() async {
    try {
      final isEnabled = await SmsMonitorService().isSyncEnabled();
      if (!isEnabled) {
        if (mounted) setState(() => _loading = false);
        return;
      }

      final status = await Permission.sms.status;
      if (status.isGranted) {
        // Load last 10 and show top 3 after risk sorting — always reads from device directly
        final msgs = await _query.querySms(kinds: [SmsQueryKind.inbox], count: 10);
        if (mounted) {
          setState(() {
            _messages = msgs;
            _loading = false;
          });
        }
      } else {
        if (mounted) setState(() => _loading = false);
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  RiskLevel _getRisk(String body) {
    final b = body.toLowerCase();
    if (b.contains('otp') || b.contains('blocked') || b.contains('win') || b.contains('prize')) return RiskLevel.high;
    if (b.contains('click') || b.contains('link') || b.contains('http')) return RiskLevel.suspicious;
    return RiskLevel.safe;
  }

  String _senderOf(SmsMessage m) =>
      (m.address != null && m.address!.isNotEmpty)
          ? m.address!
          : (m.sender != null && m.sender!.isNotEmpty ? m.sender! : 'Unknown');

  @override
  Widget build(BuildContext context) {
    // Device SMS is always the primary source — instant, no network, no sync required.
    if (_loading) return const Center(child: CircularProgressIndicator(color: AppColors.primary));

    if (_messages.isNotEmpty) {
      // Show the 3 most recent messages from device inbox directly
      final top3 = _messages.take(3).toList();
      return ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: top3.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, i) {
          final m = top3[i];
          final sender = _senderOf(m);
          final body = m.body ?? '';
          final score = SmsService.calculateRiskScore(sender, body);
          final risk = score >= 70
              ? RiskLevel.high
              : score >= 40
                  ? RiskLevel.suspicious
                  : RiskLevel.safe;

          return SMSCard(
            sender: sender,
            preview: body,
            riskScore: score,
            riskLevel: risk,
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => SmsDetailScreen(message: m, riskScore: score))),
          );
        },
      );
    }

    // Fallback: permission denied or device SMS unavailable — use Firestore stream
    final user = AuthService().currentUser;
    if (user == null) {
      return Center(child: Text('No recent messages', style: AppTextStyles.body(14, color: AppColors.textMuted)));
    }

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('alerts')
          .orderBy('timestamp', descending: true)
          .limit(10)
          .snapshots(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: AppColors.primary));
        }
        if (!snap.hasData || snap.data!.docs.isEmpty) {
          return Center(child: Text('No recent messages', style: AppTextStyles.body(14, color: AppColors.textMuted)));
        }
        final smsDocs = snap.data!.docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final type = data['type'] as String? ?? '';
          final sender = data['sender'] as String? ?? '';
          return type != 'SOS' && type != 'LINK' && type != 'SYSTEM'
              && sender != 'EMERGENCY SYSTEM' && sender != 'URL Scanner';
        }).take(3).toList();

        if (smsDocs.isEmpty) {
          return Center(child: Text('No recent messages', style: AppTextStyles.body(14, color: AppColors.textMuted)));
        }

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: smsDocs.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) {
            final data = smsDocs[i].data() as Map<String, dynamic>;
            final sender = data['sender'] as String? ?? 'Unknown';
            final body = data['body'] as String? ?? '';
            final score = (data['riskScore'] as num?)?.toInt()
                ?? SmsService.calculateRiskScore(sender, body);
            final risk = score >= 70
                ? RiskLevel.high
                : score >= 40
                    ? RiskLevel.suspicious
                    : RiskLevel.safe;

            final smsMsg = SmsMessage.fromJson({
              'address': sender,
              'body': body,
              'date': (data['timestamp'] as Timestamp?)?.millisecondsSinceEpoch,
            });

            return SMSCard(
              sender: sender,
              preview: body,
              riskScore: score,
              riskLevel: risk,
              onTap: () => Navigator.push(
                  context, MaterialPageRoute(builder: (_) => SmsDetailScreen(message: smsMsg, riskScore: score))),
            );
          },
        );
      },
    );
  }
}

class _ConsentFeatureRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _ConsentFeatureRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppColors.primary, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyles.body(13, weight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text(subtitle, style: AppTextStyles.mono(11, color: AppColors.textSecondary)),
            ],
          ),
        ),
      ],
    );
  }
}

