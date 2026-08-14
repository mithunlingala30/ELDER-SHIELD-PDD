import 'dart:ui';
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

class EmergencyHubScreen extends StatefulWidget {
  const EmergencyHubScreen({super.key});

  @override
  State<EmergencyHubScreen> createState() => _EmergencyHubScreenState();
}

class _EmergencyHubScreenState extends State<EmergencyHubScreen> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _scaleAnimation;
  bool _sosSent = false;
  bool _isTriggering = false;
  String _bankSearchQuery = '';

  final List<Map<String, String>> _nationalHelplines = [
    {
      'title': 'National Cyber Crime Helpline',
      'number': '1930',
      'subtitle': 'Report financial fraud within 2 hours to freeze stolen money',
      'badge': 'GOLDEN HOUR',
      'color': 'error',
      'icon': 'security',
    },
    {
      'title': 'National Emergency Services',
      'number': '112',
      'subtitle': 'Immediate Police, Medical, & Distress Response',
      'badge': '24x7 ALL INDIA',
      'color': 'primary',
      'icon': 'local_police',
    },
    {
      'title': 'Elder Line (Senior Citizens)',
      'number': '14567',
      'subtitle': 'National Government Helpline dedicated to senior citizen welfare & safety',
      'badge': 'SENIOR SUPPORT',
      'color': 'secondary',
      'icon': 'elderly',
    },
    {
      'title': 'Aadhaar Biometric Lock (UIDAI)',
      'number': '1947',
      'subtitle': 'Emergency lock for Aadhaar authentication and biometric fraud',
      'badge': 'IDENTITY SHIELD',
      'color': 'warning',
      'icon': 'fingerprint',
    },
    {
      'title': 'National Consumer Helpline',
      'number': '1915',
      'subtitle': 'E-commerce scams, unauthorized charges & merchant fraud',
      'badge': 'CONSUMER DESK',
      'color': 'info',
      'icon': 'gavel',
    },
  ];

  final List<Map<String, String>> _bankHelplines = [
    {
      'bank': 'State Bank of India (SBI)',
      'number': '1800 11 1109',
      'altNumber': '1800 425 3800',
      'desc': 'Instant Card Hotlisting & NetBanking Emergency Freeze',
    },
    {
      'bank': 'HDFC Bank',
      'number': '1800 1600',
      'altNumber': '1800 266 4060',
      'desc': 'Immediate Cyber Fraud Interception & Account Lock',
    },
    {
      'bank': 'ICICI Bank',
      'number': '1800 1080',
      'altNumber': '1800 2662',
      'desc': 'Emergency Phishing and Unauthorized Transaction Hotline',
    },
    {
      'bank': 'Axis Bank',
      'number': '1800 419 5577',
      'altNumber': '1800 103 5577',
      'desc': 'Credit/Debit Card Freeze & UPI Transaction Block',
    },
    {
      'bank': 'Bank of Baroda (BOB)',
      'number': '1800 258 4455',
      'altNumber': '1800 102 4455',
      'desc': '24x7 Digital Channel & ATM Card Intercept Unit',
    },
    {
      'bank': 'Punjab National Bank (PNB)',
      'number': '1800 180 2222',
      'altNumber': '1800 103 2222',
      'desc': 'Emergency Debit Card Hotlisting & Account Safety Desk',
    },
    {
      'bank': 'Canara Bank',
      'number': '1800 425 0018',
      'altNumber': '1800 103 0018',
      'desc': 'Fraud Prevention & Cyber Incident Emergency Line',
    },
    {
      'bank': 'Union Bank of India',
      'number': '1800 22 2244',
      'altNumber': '1800 208 2244',
      'desc': '24x7 Unauthorized Financial Transaction Stop Desk',
    },
  ];

  final List<Map<String, dynamic>> _activeScamAlerts = [
    {
      'title': '🚨 "Digital Arrest" Video Call Scam',
      'severity': 'HIGH SEVERITY',
      'color': AppColors.error,
      'desc': 'Scammers pose as CBI / Police in uniforms on WhatsApp/Skype video calls claiming your Aadhaar is linked to money laundering. Real police NEVER conduct digital arrests via video calls.',
      'action': 'Disconnect call immediately & dial 1930.',
    },
    {
      'title': '⚡ Electricity Bill Power Cutoff SMS',
      'severity': 'CRITICAL',
      'color': AppColors.warning,
      'desc': 'Messages claim: "Dear consumer your electricity will be disconnected at 9:30 PM due to unpaid bill. Call officer at XXXXXXXXXX".',
      'action': 'Electricity boards never send personal phone numbers in SMS.',
    },
    {
      'title': '📲 Fake Aadhaar / Bank Update APKs',
      'severity': 'HIGH SEVERITY',
      'color': AppColors.error,
      'desc': 'Fraudsters send WhatsApp files named "SBI_KYC_Update.apk" or "Aadhaar_Update.apk". These are spy apps that read your OTPs secretly.',
      'action': 'Never download or install any file ending in .apk.',
    },
    {
      'title': '🎁 Part-Time Work / YouTube Like Scam',
      'severity': 'MODERATE',
      'color': AppColors.secondary,
      'desc': 'Scammers offer ₹500 for liking videos on Telegram, then trick seniors into prepaid "investment tasks".',
      'action': 'Legitimate jobs never ask for upfront deposits.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _makeCall(String phoneNumber) async {
    final cleaned = phoneNumber.replaceAll(RegExp(r'[^\d\+]'), '');
    final uri = Uri.parse('tel:$cleaned');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(uri, mode: LaunchMode.platformDefault);
      }
    } catch (_) {
      try {
        await launchUrl(uri);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Dialer unavailable. Please call $phoneNumber manually.', style: AppTextStyles.mono(13)),
              backgroundColor: AppColors.bg3,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  Future<void> _triggerGuardianSos(String elderId, String? guardianName, String? guardianPhone) async {
    setState(() => _isTriggering = true);
    HapticFeedback.heavyImpact();

    try {
      // Broadcast SOS alert to Firestore
      await FirebaseFirestore.instance
          .collection('users')
          .doc(elderId)
          .collection('alerts')
          .add({
        'elderId': elderId,
        'sender': 'EMERGENCY SYSTEM',
        'body': 'EMERGENCY SOS: User triggered immediate fraud/distress assistance broadcast!',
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
              title: '🚨 EMERGENCY SOS BROADCASTED',
              body: 'High priority distress alert dispatched to ${guardianName ?? "Guardian"}.',
              time: 'Just now',
              category: NotificationCategory.alert,
            ),
          );
        } catch (_) {}

        setState(() {
          _sosSent = true;
          _isTriggering = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('🚨 SOS Alert Dispatched! Guardian notified immediately.'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isTriggering = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to broadcast SOS: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;
    final isDesktop = isWebDesktop(context);

    return PremiumBackground(
      child: StreamBuilder<QuerySnapshot>(
        stream: user?.uid != null
            ? FirebaseFirestore.instance
                .collection('users')
                .where('monitoredElderId', isEqualTo: user!.uid)
                .snapshots()
            : const Stream.empty(),
        builder: (context, guardianSnap) {
          String? guardianName;
          String? guardianPhone;

          if (guardianSnap.hasData && guardianSnap.data!.docs.isNotEmpty) {
            final gData = guardianSnap.data!.docs.first.data() as Map<String, dynamic>;
            guardianName = gData['name'] as String? ?? 'Linked Guardian';
            guardianPhone = gData['phone'] as String?;
          }

          final content = SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 32 : 16,
              vertical: 24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Screen Header ──
                _buildHeader(isDesktop),
                const SizedBox(height: 24),

                // ── Hero SOS & Guardian Panic Dispatch Card ──
                _buildSosPanicCard(user?.uid ?? '', guardianName, guardianPhone, isDesktop),
                const SizedBox(height: 28),

                // ── 4 Golden Steps Protocol ──
                _buildGoldenStepsSection(),
                const SizedBox(height: 28),

                // ── 1-Tap National Cyber Helplines Grid ──
                _buildNationalHelplinesSection(isDesktop),
                const SizedBox(height: 28),

                // ── 1-Tap Bank Fraud Freeze Directory ──
                _buildBankFreezeSection(isDesktop),
                const SizedBox(height: 28),

                // ── Live Scam Radar & Alerts ──
                _buildScamRadarSection(isDesktop),
                const SizedBox(height: 40),
              ],
            ),
          );

          if (isDesktop) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: content,
              ),
            );
          }

          return SafeArea(child: content);
        },
      ),
    );
  }

  Widget _buildHeader(bool isDesktop) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.error.withOpacity(0.4)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.error,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '24x7 EMERGENCY RESPONSE',
                    style: AppTextStyles.orbitron(10, color: AppColors.error, weight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          'EMERGENCY SOS & HELPLINES',
          style: AppTextStyles.heading(isDesktop ? 26 : 22, weight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          'Instant distress dispatch to guardian, National Cyber Crime Hotline 1930, and direct bank freeze lines.',
          style: AppTextStyles.body(14, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildSosPanicCard(String elderId, String? guardianName, String? guardianPhone, bool isDesktop) {
    return GlassCard(
      padding: EdgeInsets.all(isDesktop ? 28 : 20),
      borderRadius: BorderRadius.circular(24),
      borderColor: AppColors.error.withOpacity(_sosSent ? 0.8 : 0.4),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.shield_moon_rounded, color: _sosSent ? AppColors.error : AppColors.primary, size: 22),
                  const SizedBox(width: 8),
                  Text(
                    _sosSent ? 'SOS BROADCAST ACTIVE' : 'GUARDIAN PANIC DISPATCH',
                    style: AppTextStyles.orbitron(13, color: _sosSent ? AppColors.error : AppColors.textWhite, weight: FontWeight.w700),
                  ),
                ],
              ),
              if (_sosSent)
                GestureDetector(
                  onTap: () => setState(() => _sosSent = false),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.bg3,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text('RESET SOS', style: AppTextStyles.mono(10, color: AppColors.textSecondary)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),

          // Big Pulsing Emergency Button
          Center(
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: GestureDetector(
                onTap: _isTriggering ? null : () => _triggerGuardianSos(elderId, guardianName, guardianPhone),
                child: Container(
                  width: isDesktop ? 160 : 135,
                  height: isDesktop ? 160 : 135,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: _sosSent
                          ? [const Color(0xFFDC2626), const Color(0xFF991B1B)]
                          : [const Color(0xFFEF4444), const Color(0xFFB91C1C)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.error.withOpacity(_sosSent ? 0.6 : 0.35),
                        blurRadius: 32,
                        spreadRadius: 6,
                      ),
                    ],
                    border: Border.all(color: Colors.white.withOpacity(0.3), width: 3),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_isTriggering)
                        const CircularProgressIndicator(color: Colors.white)
                      else ...[
                        Icon(
                          _sosSent ? Icons.check_circle_rounded : Icons.crisis_alert_rounded,
                          color: Colors.white,
                          size: isDesktop ? 48 : 42,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _sosSent ? 'SENT' : 'PANIC SOS',
                          style: AppTextStyles.orbitron(
                            isDesktop ? 16 : 14,
                            color: Colors.white,
                            weight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          _sosSent ? 'Guardian Alerted' : 'Tap to Trigger',
                          style: AppTextStyles.body(10, color: Colors.white.withOpacity(0.85)),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Guardian Status Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.bg2,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.person_pin_rounded, color: AppColors.primary, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        guardianName ?? 'Guardian Connected',
                        style: AppTextStyles.heading(14, weight: FontWeight.w600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        guardianPhone != null && guardianPhone.isNotEmpty
                            ? guardianPhone
                            : 'Monitoring active in real time',
                        style: AppTextStyles.mono(12, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                if (guardianPhone != null && guardianPhone.isNotEmpty)
                  ElevatedButton.icon(
                    onPressed: () => _makeCall(guardianPhone!),
                    icon: const Icon(Icons.phone_rounded, size: 16),
                    label: const Text('CALL'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      textStyle: AppTextStyles.mono(12, weight: FontWeight.bold),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoldenStepsSection() {
    final steps = [
      {
        'step': '1',
        'title': 'Disconnect Instantly',
        'desc': 'Hang up caller or close app. Never enter OTP, ATM PIN, or passwords.',
        'icon': Icons.phone_disabled_rounded,
        'color': AppColors.error,
      },
      {
        'step': '2',
        'title': 'Dial 1930 Cyber Cell',
        'desc': 'Report within the 2-hour Golden Hour so cyber police can freeze transfers.',
        'icon': Icons.security_rounded,
        'color': AppColors.warning,
      },
      {
        'step': '3',
        'title': 'Freeze Bank Account',
        'desc': 'Call your bank hotline below to immediately freeze net banking & cards.',
        'icon': Icons.account_balance_rounded,
        'color': AppColors.primary,
      },
      {
        'step': '4',
        'title': 'Notify Guardian',
        'desc': 'Press ElderShield Panic SOS to dispatch an instant alert to family.',
        'icon': Icons.family_restroom_rounded,
        'color': AppColors.secondary,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.timer_rounded, color: AppColors.secondary, size: 20),
            const SizedBox(width: 8),
            Text(
              '4-STEP EMERGENCY FRAUD PROTOCOL',
              style: AppTextStyles.orbitron(13, color: AppColors.secondary, weight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 700;
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: steps.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: isWide ? 4 : 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: isWide ? 150 : 160,
              ),
              itemBuilder: (context, index) {
                final s = steps[index];
                final col = s['color'] as Color;
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.bg3,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: col.withOpacity(0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            width: 26,
                            height: 26,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: col.withOpacity(0.15),
                              shape: BoxShape.circle,
                              border: Border.all(color: col.withOpacity(0.5)),
                            ),
                            child: Text(
                              s['step'] as String,
                              style: AppTextStyles.mono(12, color: col, weight: FontWeight.bold),
                            ),
                          ),
                          Icon(s['icon'] as IconData, color: col, size: 20),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        s['title'] as String,
                        style: AppTextStyles.heading(13, weight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Expanded(
                        child: Text(
                          s['desc'] as String,
                          style: AppTextStyles.body(11, color: AppColors.textSecondary),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildNationalHelplinesSection(bool isDesktop) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(Icons.phone_in_talk_rounded, color: AppColors.error, size: 20),
                const SizedBox(width: 8),
                Text(
                  'NATIONAL 1-TAP EMERGENCY HOTLINES',
                  style: AppTextStyles.orbitron(13, color: AppColors.textWhite, weight: FontWeight.w700),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 700;
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _nationalHelplines.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: isWide ? 2 : 1,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                mainAxisExtent: 118,
              ),
              itemBuilder: (context, index) {
                final item = _nationalHelplines[index];
                final color = item['color'] == 'error'
                    ? AppColors.error
                    : item['color'] == 'secondary'
                        ? AppColors.secondary
                        : item['color'] == 'warning'
                            ? AppColors.warning
                            : AppColors.primary;

                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.bg3,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: color.withOpacity(0.35)),
                    boxShadow: [
                      BoxShadow(
                        color: color.withOpacity(0.06),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.15),
                          shape: BoxShape.circle,
                          border: Border.all(color: color.withOpacity(0.4)),
                        ),
                        child: Icon(Icons.phone_forwarded_rounded, color: color, size: 22),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              children: [
                                Text(
                                  item['number']!,
                                  style: AppTextStyles.orbitron(18, color: color, weight: FontWeight.w800),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: color.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    item['badge']!,
                                    style: AppTextStyles.mono(9, color: color, weight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item['title']!,
                              style: AppTextStyles.heading(13, weight: FontWeight.w600),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              item['subtitle']!,
                              style: AppTextStyles.body(11, color: AppColors.textSecondary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () => _makeCall(item['number']!),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: color,
                          foregroundColor: Colors.white,
                          shape: const CircleBorder(),
                          padding: const EdgeInsets.all(12),
                        ),
                        child: const Icon(Icons.call, size: 18),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildBankFreezeSection(bool isDesktop) {
    final filteredBanks = _bankHelplines.where((b) {
      final q = _bankSearchQuery.toLowerCase();
      return b['bank']!.toLowerCase().contains(q) ||
          b['number']!.contains(q) ||
          b['desc']!.toLowerCase().contains(q);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.account_balance_rounded, color: AppColors.primary, size: 20),
            const SizedBox(width: 8),
            Text(
              '1-TAP BANK ACCOUNT & CARD FREEZE HOTLINES',
              style: AppTextStyles.orbitron(13, color: AppColors.primary, weight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          'Call your bank\'s official fraud desk immediately if you clicked a suspicious link or revealed account numbers.',
          style: AppTextStyles.body(13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 14),

        // Bank search box
        Container(
          decoration: BoxDecoration(
            color: AppColors.bg3,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: TextField(
            style: AppTextStyles.body(14),
            onChanged: (v) => setState(() => _bankSearchQuery = v),
            decoration: InputDecoration(
              hintText: 'Search your bank (SBI, HDFC, ICICI, Axis, PNB...)',
              hintStyle: AppTextStyles.body(13, color: AppColors.textMuted),
              prefixIcon: const Icon(Icons.search, color: AppColors.textMuted, size: 20),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
          ),
        ),
        const SizedBox(height: 14),

        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 700;
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filteredBanks.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: isWide ? 2 : 1,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: 110,
              ),
              itemBuilder: (context, index) {
                final b = filteredBanks[index];
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.bg4,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.primary.withOpacity(0.25)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.account_balance_rounded, color: AppColors.primary, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              b['bank']!,
                              style: AppTextStyles.heading(13, weight: FontWeight.bold),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              b['number']!,
                              style: AppTextStyles.mono(13, color: AppColors.secondary, weight: FontWeight.w700),
                            ),
                            Text(
                              b['desc']!,
                              style: AppTextStyles.body(11, color: AppColors.textMuted),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      IconButton.filled(
                        onPressed: () => _makeCall(b['number']!),
                        icon: const Icon(Icons.phone_rounded, size: 18),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildScamRadarSection(bool isDesktop) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.radar_rounded, color: AppColors.warning, size: 20),
            const SizedBox(width: 8),
            Text(
              'LIVE SCAM RADAR & HIGH-RISK WARNINGS',
              style: AppTextStyles.orbitron(13, color: AppColors.warning, weight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 700;
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _activeScamAlerts.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: isWide ? 2 : 1,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                mainAxisExtent: 165,
              ),
              itemBuilder: (context, index) {
                final alert = _activeScamAlerts[index];
                final col = alert['color'] as Color;

                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.bg3,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: col.withOpacity(0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              alert['title'] as String,
                              style: AppTextStyles.heading(13, weight: FontWeight.bold),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: col.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              alert['severity'] as String,
                              style: AppTextStyles.mono(9, color: col, weight: FontWeight.w800),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Expanded(
                        child: Text(
                          alert['desc'] as String,
                          style: AppTextStyles.body(12, color: AppColors.textSecondary),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.check_circle_outline_rounded, color: AppColors.success, size: 14),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              alert['action'] as String,
                              style: AppTextStyles.mono(11, color: AppColors.success, weight: FontWeight.bold),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}
