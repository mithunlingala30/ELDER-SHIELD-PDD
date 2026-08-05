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
import 'sms_inbox_screen.dart';
import 'sms_detail_screen.dart';
import 'link_scanner_screen.dart';
import 'sos_screen.dart';
import 'cyber_academy_screen.dart';
import 'elder_settings_screen.dart';
import 'elder_notifications_screen.dart';

class ElderHomeScreen extends StatefulWidget {
  const ElderHomeScreen({super.key});
  @override
  State<ElderHomeScreen> createState() => _ElderHomeScreenState();
}

class _ElderHomeScreenState extends State<ElderHomeScreen> {
  int _tab = 0;

  final List<Widget> _screens = [
    const _HomeTab(),
    const SmsInboxScreen(),
    const LinkScannerScreen(),
    const CyberAcademyScreen(),
    const ElderSettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg2,
      body: _screens[_tab],
      bottomNavigationBar: ElderNavBar(
          currentIndex: _tab, onTap: (i) => setState(() => _tab = i)),
    );
  }
}

class _HomeTab extends StatelessWidget {
  const _HomeTab();

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;

    return PremiumBackground(
      child: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('users').doc(user?.uid).snapshots(),
        builder: (context, snapshot) {
          String name = "User";
          String guardianName = "No Guardian";
          if (snapshot.hasData && snapshot.data!.exists) {
            final data = snapshot.data!.data() as Map<String, dynamic>?;
            name = data?['name'] ?? "User";
            guardianName = data?['guardianName'] ?? "No Guardian";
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
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('WELCOME BACK,', style: AppTextStyles.mono(12, color: AppColors.primary, weight: FontWeight.bold).copyWith(letterSpacing: 2)),
                                Text(name.toUpperCase(), style: AppTextStyles.heading(28)),
                              ],
                            ),
                            const Spacer(),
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
                        
                        // Guardian Info Card
                        GlassCard(
                          padding: const EdgeInsets.all(16),
                          borderColor: AppColors.primary.withOpacity(0.3),
                          child: Row(
                            children: [
                              Container(
                                width: 50, height: 50,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(colors: [AppColors.primary, AppColors.secondary]),
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                alignment: Alignment.center,
                                child: Text(guardianName.isNotEmpty ? guardianName[0].toUpperCase() : 'G', style: AppTextStyles.heading(18)),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('CONNECTED GUARDIAN', style: AppTextStyles.mono(10, color: AppColors.primary, weight: FontWeight.bold)),
                                    const SizedBox(height: 2),
                                    Text(guardianName, style: AppTextStyles.heading(16)),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.phone_in_talk_rounded, color: AppColors.primary),
                                onPressed: () {},
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        
                        // SOS Emergency Button
                        InkWell(
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SosScreen())),
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: [AppColors.error, Color(0xFF991B1B)]),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(color: AppColors.error.withOpacity(0.4), blurRadius: 20, offset: Offset(0, 8)),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.sos_rounded, color: Colors.white, size: 32),
                                const SizedBox(width: 16),
                                Text('EMERGENCY SOS', style: AppTextStyles.heading(20, weight: FontWeight.w800)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 40),
                        
                        SectionHeader(
                          title: 'RECENT MESSAGES',
                          action: 'VIEW ALL',
                          onAction: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SmsInboxScreen())),
                        ),
                        const SizedBox(height: 16),
                        _RealSmsList(),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _RealSmsList extends StatefulWidget {
  @override
  State<_RealSmsList> createState() => _RealSmsListState();
}

class _RealSmsListState extends State<_RealSmsList> {
  final SmsQuery _query = SmsQuery();
  List<SmsMessage> _messages = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSms();
  }

  Future<void> _loadSms() async {
    var status = await Permission.sms.request();
    if (status.isGranted) {
      final msgs = await _query.querySms(kinds: [SmsQueryKind.inbox], count: 3);
      if (mounted) {
        setState(() {
          _messages = msgs;
          _loading = false;
        });
        final user = AuthService().currentUser;
        if (user != null) {
          for (var m in msgs) {
            _saveAlertToFirestore(user.uid, m);
          }
        }
      }
    } else {
       if (mounted) setState(() => _loading = false);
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
    if (b.contains('otp') || b.contains('blocked') || b.contains('win') || b.contains('prize')) return RiskLevel.high;
    if (b.contains('click') || b.contains('link') || b.contains('http')) return RiskLevel.suspicious;
    return RiskLevel.safe;
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    if (_messages.isEmpty) return Center(child: Text('No verified messages yet', style: AppTextStyles.body(16, color: AppColors.textMuted)));

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _messages.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) {
        final m = _messages[i];
        final risk = _getRisk(m.body ?? '');
        return SMSCard(
          sender: m.sender ?? 'Unknown',
          preview: m.body ?? '',
          riskScore: risk == RiskLevel.high ? 92 : risk == RiskLevel.suspicious ? 65 : 10,
          riskLevel: risk,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SmsDetailScreen(message: m))),
        );
      },
    );
  }
}
