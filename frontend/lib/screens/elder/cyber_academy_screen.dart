import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../services/auth_service.dart';

// ── Model for Educational Chapter ─────────────────────────────
class AcademyChapter {
  final int index;
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String readTime;
  final List<ChapterSection> sections;

  const AcademyChapter({
    required this.index,
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.readTime,
    required this.sections,
  });
}

class ChapterSection {
  final String title;
  final String content;
  final String? warningBox;
  final String? tipBox;
  final String? takeaway;

  const ChapterSection({
    required this.title,
    required this.content,
    this.warningBox,
    this.tipBox,
    this.takeaway,
  });
}

// ── Static Chapter Content Registry ────────────────────────────
final List<AcademyChapter> kAcademyChapters = [
  const AcademyChapter(
    index: 0,
    id: 'otp_fraud',
    title: 'Chapter 1: Never Share Your OTP',
    subtitle: 'OTP protection & bank call safety rules',
    icon: Icons.lock_rounded,
    color: AppColors.error,
    readTime: '3 min read',
    sections: [
      ChapterSection(
        title: 'WHAT IS AN OTP?',
        content:
            'An OTP (One-Time Password) is a confidential 6-digit number sent by your bank to verify transactions. It acts as a digital key to your money.',
        warningBox:
            'Sharing your OTP gives scammers complete access to withdraw funds from your bank account instantly.',
      ),
      ChapterSection(
        title: 'HOW SCAMMERS TRICK YOU',
        content:
            'Fraudsters call pretending to be bank managers, SIM card upgrade agents, or courier staff. They create fake emergencies like "Your account will be blocked in 10 minutes unless you verify your OTP now."',
        tipBox:
            'If someone asks for an OTP over a phone call, hang up immediately. Real banks will NEVER call you asking for an OTP.',
      ),
      ChapterSection(
        title: 'GOLDEN RULES FOR OTP SAFETY',
        content:
            '1. Entering an OTP deducts money; it NEVER credits money.\n2. Never read out an OTP to anyone over the phone or SMS.\n3. Never type your OTP on unknown websites.',
        takeaway:
            'No bank officer, police officer, or customer care agent will ever ask for your OTP. Keep it 100% private.',
      ),
    ],
  ),
  const AcademyChapter(
    index: 1,
    id: 'sms_scams',
    title: 'Chapter 2: Identifying SMS Scams',
    subtitle: 'Recognizing fake bank SMS & lottery traps',
    icon: Icons.sms_rounded,
    color: AppColors.secondary,
    readTime: '4 min read',
    sections: [
      ChapterSection(
        title: 'COMMON SMS FRAUD PATTERNS',
        content:
            'Scammers send fake SMS messages containing urgent threats like "Electricity connection will be disconnected tonight", "PAN Card not linked to bank", or "You won ₹25,000 cash reward".',
        warningBox:
            'These messages contain fake helpline numbers or dangerous web links designed to steal your money.',
      ),
      ChapterSection(
        title: 'CHECKING SENDER HEADERS',
        content:
            'Official banks use 6-character sender codes like AD-HDFCBK or AX-SBINB. Fake SMS messages usually come from standard 10-digit mobile numbers (+91 XXXXX XXXXX).',
        tipBox:
            'If an SMS from a mobile number claims to be your bank or electricity department, it is 100% a scam.',
      ),
      ChapterSection(
        title: 'WHAT YOU SHOULD DO',
        content:
            '1. Never call phone numbers listed inside suspicious SMS.\n2. Never tap links inside SMS from unknown senders.\n3. Use ElderShield SMS Scanner to verify safety.',
        takeaway:
            'Real government and bank departments do not send urgent threat SMS from personal mobile numbers.',
      ),
    ],
  ),
  const AcademyChapter(
    index: 2,
    id: 'phishing_links',
    title: 'Chapter 3: Spotting Dangerous Links',
    subtitle: 'Safe web browsing & malicious link identification',
    icon: Icons.link_rounded,
    color: AppColors.warning,
    readTime: '3 min read',
    sections: [
      ChapterSection(
        title: 'WHAT IS A PHISHING LINK?',
        content:
            'A phishing link takes you to a fake website that looks exactly like your bank or shopping app. When you type your username and password, the scammer captures them.',
        warningBox:
            'Fake websites often look 100% identical to official websites down to logos and color schemes.',
      ),
      ChapterSection(
        title: 'HOW TO INSPECT WEB ADDRESSES (URLs)',
        content:
            'Always inspect the address bar. Official sites start with https:// and use simple domain names (e.g. sbi.co.in). Fake sites use tricky names like sbi-verify-online.com or short links like bit.ly/claim-sbi.',
        tipBox:
            'Look for https:// and a padlock icon before entering any passwords or card details.',
      ),
      ChapterSection(
        title: 'SAFE LINK CHECKLIST',
        content:
            '1. Avoid clicking links sent via WhatsApp or SMS.\n2. Bookmark your real bank website in your web browser.\n3. Use ElderShield Link Scanner to scan links before opening them.',
        takeaway:
            'When in doubt, open your official banking app directly instead of clicking web links.',
      ),
    ],
  ),
  const AcademyChapter(
    index: 3,
    id: 'upi_scams',
    title: 'Chapter 4: Safe UPI & Mobile Banking',
    subtitle: 'Avoiding QR code & collect request traps',
    icon: Icons.currency_rupee_rounded,
    color: AppColors.success,
    readTime: '4 min read',
    sections: [
      ChapterSection(
        title: 'THE "MONEY RECEIVED" MYTH',
        content:
            'Remember this fundamental rule of UPI payment apps (Google Pay, PhonePe, Paytm, BHIM):\nYOU ONLY ENTER YOUR UPI PIN TO SEND MONEY, NEVER TO RECEIVE MONEY.',
        warningBox:
            'If someone tells you to enter your PIN to receive money or a refund into your account, they are stealing your money.',
      ),
      ChapterSection(
        title: 'COLLECT REQUEST FRAUD',
        content:
            'Scammers send a "Collect Money" notification claiming they are paying you. When you tap it and enter your PIN, money is transferred FROM your bank account TO the scammer.',
        tipBox:
            'Receiving money on UPI happens automatically without requiring any PIN entry or button press.',
      ),
      ChapterSection(
        title: 'QR CODE DANGERS',
        content:
            'Scanning a QR code pays money to someone else. Never scan a QR code sent over WhatsApp or email to receive payments.',
        takeaway:
            'UPI PIN is strictly for paying. You NEVER need your PIN to receive funds.',
      ),
    ],
  ),
  const AcademyChapter(
    index: 4,
    id: 'impersonation_scams',
    title: 'Chapter 5: Handling Impersonation Calls',
    subtitle: 'Digital arrest, fake police & family emergency calls',
    icon: Icons.call_rounded,
    color: AppColors.primary,
    readTime: '4 min read',
    sections: [
      ChapterSection(
        title: 'WHAT IS "DIGITAL ARREST"?',
        content:
            'Scammers video call on WhatsApp wearing fake police or CBI uniforms. They claim a courier package containing illegal items was seized in your name and threaten immediate arrest.',
        warningBox:
            'They command you to stay on video call and demand immediate money transfer to a "government verification account".',
      ),
      ChapterSection(
        title: 'FAKE FAMILY EMERGENCY CALLS',
        content:
            'Fraudsters call claiming your child or grandchild was arrested or met with an accident and demand urgent money for bail or medical treatment.',
        tipBox:
            'Stay calm. Hang up and call your family member directly on their known phone number to verify.',
      ),
      ChapterSection(
        title: 'HOW REAL POLICE OPERATE',
        content:
            '1. Police and CBI NEVER arrest anyone via WhatsApp video calls.\n2. Law enforcement NEVER asks you to transfer money online.\n3. Dial 1930 immediately to report cyber crime in India.',
        takeaway:
            'Never panic. Real authorities send official written summons, never WhatsApp video calls or online money demands.',
      ),
    ],
  ),
  const AcademyChapter(
    index: 5,
    id: 'shopping_scams',
    title: 'Chapter 6: Safe Online Shopping',
    subtitle: 'Avoiding fake discount sites & cash delivery fraud',
    icon: Icons.shopping_bag_rounded,
    color: AppColors.accent,
    readTime: '3 min read',
    sections: [
      ChapterSection(
        title: 'UNBELIEVABLE DISCOUNTS ARE FAKE',
        content:
            'Advertisements on social media offering brand new smartphones, gold jewelry, or branded clothes at 90% discount (e.g. ₹50,000 laptop for ₹2,999) are 100% scam websites.',
        warningBox:
            'After you pay, the website disappears or delivers an empty box / counterfeit item.',
      ),
      ChapterSection(
        title: 'CHECKING E-COMMERCE SAFETY',
        content:
            'Only shop on established, verified e-commerce platforms (like Flipkart, Amazon, Tata CLiQ). Check customer reviews and verify seller ratings.',
        tipBox:
            'Use Cash on Delivery (COD) for unfamiliar sellers, but inspect the parcel before paying.',
      ),
      ChapterSection(
        title: 'SAFE SHOPPING CHECKLIST',
        content:
            '1. If a deal looks too good to be true, it is a scam.\n2. Never save your card details on unfamiliar shopping websites.\n3. Check refund and contact policies before purchasing.',
        takeaway:
            'Stick to trusted shopping apps and protect your card details from unknown websites.',
      ),
    ],
  ),
];

// ── Cyber Academy Main Screen ──────────────────────────────────
class CyberAcademyScreen extends StatefulWidget {
  const CyberAcademyScreen({super.key});

  @override
  State<CyberAcademyScreen> createState() => _CyberAcademyScreenState();
}

class _CyberAcademyScreenState extends State<CyberAcademyScreen> {
  Set<int> _completedChapters = {};
  int _streakCount = 1;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? saved = prefs.getStringList('completed_academy_chapters');
    final user = AuthService().currentUser;

    Set<int> loadedSet = {};

    if (saved != null) {
      loadedSet = saved.map((e) => int.tryParse(e) ?? -1).where((i) => i >= 0).toSet();
    }

    // Dynamic Streak Calculation based on Authentication Date
    int streak = 1;
    final now = DateTime.now();
    final todayDate = DateTime(now.year, now.month, now.day);

    if (user?.metadata.creationTime != null) {
      final authTime = user!.metadata.creationTime!;
      final authDate = DateTime(authTime.year, authTime.month, authTime.day);
      final daysDiff = todayDate.difference(authDate).inDays;
      streak = (daysDiff >= 0 ? daysDiff + 1 : 1);
    } else {
      final String? firstLoginStr = prefs.getString('first_login_date');
      if (firstLoginStr != null) {
        final firstDate = DateTime.tryParse(firstLoginStr);
        if (firstDate != null) {
          final start = DateTime(firstDate.year, firstDate.month, firstDate.day);
          final daysDiff = todayDate.difference(start).inDays;
          streak = (daysDiff >= 0 ? daysDiff + 1 : 1);
        }
      } else {
        await prefs.setString('first_login_date', now.toIso8601String());
        streak = 1;
      }
    }

    await prefs.setInt('streak_count', streak);

    // Try loading from Firestore if logged in
    if (user != null) {
      try {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('academy_progress')
            .doc('chapters')
            .get();

        if (doc.exists && doc.data() != null) {
          final List<dynamic>? firestoreList = doc.data()!['completed'];
          if (firestoreList != null) {
            final firestoreSet = firestoreList.map((e) => (e as num).toInt()).toSet();
            loadedSet.addAll(firestoreSet);
          }
          final firestoreStreak = doc.data()!['streakCount'];
          if (firestoreStreak != null && firestoreStreak is int && firestoreStreak > streak) {
            streak = firestoreStreak;
          }
        }
      } catch (_) {}
    }

    if (mounted) {
      setState(() {
        _completedChapters = loadedSet;
        _streakCount = streak;
        _loading = false;
      });
    }
  }

  Future<void> _saveProgress(int chapterIndex) async {
    setState(() {
      _completedChapters.add(chapterIndex);
    });

    final prefs = await SharedPreferences.getInstance();
    final list = _completedChapters.map((e) => e.toString()).toList();
    await prefs.setStringList('completed_academy_chapters', list);

    final user = AuthService().currentUser;
    if (user != null) {
      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('academy_progress')
            .doc('chapters')
            .set({
          'completed': _completedChapters.toList(),
          'lastUpdated': FieldValue.serverTimestamp(),
          'totalXp': _completedChapters.length * 50,
          'streakCount': _streakCount,
        }, SetOptions(merge: true));
      } catch (_) {}
    }
  }

  int get _totalXp => _completedChapters.length * 50;
  int get _level => (_completedChapters.length / 2).floor() + 1;
  double get _progressPercent =>
      kAcademyChapters.isEmpty ? 0.0 : _completedChapters.length / kAcademyChapters.length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PremiumBackground(
        child: SafeArea(
          child: _loading
              ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
              : CustomScrollView(
                  slivers: [
                    // ── Hero Header ──────────────────────────────
                    SliverToBoxAdapter(
                      child: Container(
                        margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF312E81), Color(0xFF1E1B4B), Color(0xFF0F172A)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: AppColors.primary.withOpacity(0.4), width: 1.2),
                          boxShadow: [
                            BoxShadow(
                                color: AppColors.primary.withOpacity(0.22),
                                blurRadius: 32,
                                spreadRadius: -4),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Title Row
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: AppColors.primary.withOpacity(0.4)),
                                  ),
                                  child: const Icon(Icons.shield_rounded,
                                      color: AppColors.primary, size: 22),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('CYBER ACADEMY',
                                          style: AppTextStyles.orbitron(16, weight: FontWeight.w800),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis),
                                      Text('Master Fraud Prevention',
                                          style: AppTextStyles.body(11, color: AppColors.textSecondary),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: AppColors.warning.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: AppColors.warning.withOpacity(0.4)),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.local_fire_department_rounded,
                                          color: AppColors.warning, size: 16),
                                      const SizedBox(width: 4),
                                      Text('$_streakCount DAY${_streakCount == 1 ? '' : 'S'}',
                                          style: AppTextStyles.orbitron(10,
                                              color: AppColors.warning, weight: FontWeight.w700)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 22),

                            // Level + XP bar
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                          colors: [AppColors.primary, Color(0xFF4F46E5)]),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text('LVL $_level',
                                        style: AppTextStyles.orbitron(10,
                                            color: Colors.white, weight: FontWeight.w700)),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    _completedChapters.length == kAcademyChapters.length
                                        ? 'EXPERT SHIELD'
                                        : 'LEARNER',
                                    style: AppTextStyles.body(13,
                                        color: AppColors.textSecondary, weight: FontWeight.w600),
                                  ),
                                ]),
                                Text('$_totalXp / 300 XP',
                                    style: AppTextStyles.mono(12, color: AppColors.primary)),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Stack(children: [
                              Container(
                                  height: 10,
                                  decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.07),
                                      borderRadius: BorderRadius.circular(10))),
                              FractionallySizedBox(
                                widthFactor: _progressPercent,
                                child: Container(
                                  height: 10,
                                  decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                          colors: [AppColors.primary, AppColors.secondary]),
                                      borderRadius: BorderRadius.circular(10),
                                      boxShadow: [
                                        BoxShadow(
                                            color: AppColors.primary.withOpacity(0.6),
                                            blurRadius: 8)
                                      ]),
                                ),
                              ),
                            ]),
                            const SizedBox(height: 20),

                            // Stats row
                            Row(children: [
                              _StatBadge(
                                  icon: Icons.star_rounded,
                                  value: '$_totalXp',
                                  label: 'XP',
                                  color: AppColors.warning),
                              const SizedBox(width: 10),
                              _StatBadge(
                                  icon: Icons.check_circle_rounded,
                                  value: '${_completedChapters.length}/${kAcademyChapters.length}',
                                  label: 'Chapters',
                                  color: AppColors.success),
                              const SizedBox(width: 10),
                              _StatBadge(
                                  icon: Icons.pie_chart_rounded,
                                  value: '${(_progressPercent * 100).toInt()}%',
                                  label: 'Progress',
                                  color: AppColors.accent),
                            ]),
                          ],
                        ),
                      ),
                    ),

                    // ── Section Label ─────────────────────────────
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 28, 20, 14),
                        child: Row(children: [
                          Container(
                            width: 4,
                            height: 22,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                  colors: [AppColors.primary, AppColors.secondary],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text('ACADEMY CHAPTERS',
                              style: AppTextStyles.orbitron(15, weight: FontWeight.w700)),
                          const Spacer(),
                          Text('${kAcademyChapters.length} Chapters',
                              style: AppTextStyles.body(12, color: AppColors.textSecondary)),
                        ]),
                      ),
                    ),

                    // ── Chapters List ─────────────────────────────
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final chapter = kAcademyChapters[index];
                            final isDone = _completedChapters.contains(index);

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: GestureDetector(
                                onTap: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ChapterReaderScreen(
                                        chapter: chapter,
                                        isCompleted: isDone,
                                        onComplete: () => _saveProgress(index),
                                      ),
                                    ),
                                  );
                                  _loadProgress();
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(18),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        chapter.color.withOpacity(0.14),
                                        AppColors.bg2
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                        color: isDone
                                            ? AppColors.green.withOpacity(0.6)
                                            : chapter.color.withOpacity(0.3),
                                        width: 1.2),
                                    boxShadow: [
                                      BoxShadow(
                                          color: chapter.color.withOpacity(0.08),
                                          blurRadius: 16,
                                          spreadRadius: -2)
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(14),
                                        decoration: BoxDecoration(
                                          color: isDone
                                              ? AppColors.green.withOpacity(0.2)
                                              : chapter.color.withOpacity(0.18),
                                          borderRadius: BorderRadius.circular(16),
                                          border: Border.all(
                                              color: isDone
                                                  ? AppColors.green.withOpacity(0.5)
                                                  : chapter.color.withOpacity(0.35)),
                                        ),
                                        child: Icon(
                                            isDone
                                                ? Icons.check_circle_rounded
                                                : chapter.icon,
                                            color: isDone ? AppColors.green : chapter.color,
                                            size: 28),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    chapter.title,
                                                    style: AppTextStyles.heading(15),
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              chapter.subtitle,
                                              style: AppTextStyles.body(12,
                                                  color: AppColors.textSecondary),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 8),
                                            Row(
                                              children: [
                                                Icon(Icons.access_time_rounded,
                                                    size: 13, color: AppColors.textMuted),
                                                const SizedBox(width: 4),
                                                Text(chapter.readTime,
                                                    style: AppTextStyles.mono(10,
                                                        color: AppColors.textMuted)),
                                                const Spacer(),
                                                Container(
                                                  padding: const EdgeInsets.symmetric(
                                                      horizontal: 8, vertical: 3),
                                                  decoration: BoxDecoration(
                                                    color: isDone
                                                        ? AppColors.green.withOpacity(0.2)
                                                        : AppColors.primary.withOpacity(0.15),
                                                    borderRadius: BorderRadius.circular(10),
                                                    border: Border.all(
                                                        color: isDone
                                                            ? AppColors.green.withOpacity(0.4)
                                                            : AppColors.primary.withOpacity(0.3)),
                                                  ),
                                                  child: Text(
                                                    isDone ? 'COMPLETED' : 'READ NOW',
                                                    style: AppTextStyles.mono(9,
                                                        color: isDone
                                                            ? AppColors.green
                                                            : AppColors.primary,
                                                        weight: FontWeight.bold),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                          childCount: kAcademyChapters.length,
                        ),
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 40)),
                  ],
                ),
        ),
      ),
    );
  }
}

// ── Stat Badge Widget ─────────────────────────────────────────
class _StatBadge extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  const _StatBadge(
      {required this.icon, required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 6),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value,
                    style: AppTextStyles.orbitron(14, color: Colors.white, weight: FontWeight.w700)),
                Text(label, style: AppTextStyles.body(10, color: color)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Chapter Reader Screen ─────────────────────────────────────
class ChapterReaderScreen extends StatefulWidget {
  final AcademyChapter chapter;
  final bool isCompleted;
  final VoidCallback onComplete;

  const ChapterReaderScreen({
    super.key,
    required this.chapter,
    required this.isCompleted,
    required this.onComplete,
  });

  @override
  State<ChapterReaderScreen> createState() => _ChapterReaderScreenState();
}

class _ChapterReaderScreenState extends State<ChapterReaderScreen> {
  late bool _completed;

  @override
  void initState() {
    super.initState();
    _completed = widget.isCompleted;
  }

  void _markAsDoneAndNext() {
    if (!_completed) {
      setState(() => _completed = true);
      widget.onComplete();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('🎉 Chapter Completed! +50 XP Earned',
              style: AppTextStyles.body(14, color: AppColors.textWhite)),
          backgroundColor: AppColors.green,
          duration: const Duration(seconds: 2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }

    final nextIndex = widget.chapter.index + 1;
    if (nextIndex < kAcademyChapters.length) {
      final nextChapter = kAcademyChapters[nextIndex];
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ChapterReaderScreen(
            chapter: nextChapter,
            isCompleted: false,
            onComplete: () async {
              final prefs = await SharedPreferences.getInstance();
              final saved = prefs.getStringList('completed_academy_chapters') ?? [];
              if (!saved.contains(nextIndex.toString())) {
                saved.add(nextIndex.toString());
                await prefs.setStringList('completed_academy_chapters', saved);
              }
            },
          ),
        ),
      );
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final chapter = widget.chapter;

    return Scaffold(
      backgroundColor: AppColors.bg2,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero Header
              Container(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                color: AppColors.bg3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back, color: AppColors.textWhite),
                          onPressed: () => Navigator.pop(context),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            color: chapter.color.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: chapter.color.withOpacity(0.4)),
                          ),
                          child: Text(
                            'CHAPTER ${chapter.index + 1} OF ${kAcademyChapters.length}',
                            style: AppTextStyles.orbitron(10, color: chapter.color, weight: FontWeight.bold),
                          ),
                        ),
                        const Spacer(),
                        if (_completed)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.green.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.check_circle, color: AppColors.green, size: 14),
                                const SizedBox(width: 4),
                                Text('DONE',
                                    style: AppTextStyles.mono(10, color: AppColors.green, weight: FontWeight.bold)),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(chapter.title,
                        style: AppTextStyles.orbitron(20, weight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Text(chapter.subtitle,
                        style: AppTextStyles.body(13, color: AppColors.textSecondary)),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: (chapter.index + 1) / kAcademyChapters.length,
                        backgroundColor: AppColors.bg5,
                        color: chapter.color,
                        minHeight: 5,
                      ),
                    ),
                  ],
                ),
              ),

              // Chapter Sections
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ...chapter.sections.map((section) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(section.title,
                              style: AppTextStyles.orbitron(15, color: chapter.color, weight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Text(section.content,
                              style: AppTextStyles.body(15, color: AppColors.textSecondary)),
                          const SizedBox(height: 14),

                          if (section.warningBox != null) ...[
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.redDark,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.red.withOpacity(0.4)),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(Icons.warning_rounded, color: AppColors.red, size: 22),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(section.warningBox!,
                                        style: AppTextStyles.body(13, color: AppColors.red)),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],

                          if (section.tipBox != null) ...[
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.greenDark,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.green.withOpacity(0.4)),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(Icons.lightbulb_rounded, color: AppColors.green, size: 22),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(section.tipBox!,
                                        style: AppTextStyles.body(13, color: AppColors.green)),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],

                          if (section.takeaway != null) ...[
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.bg4,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: chapter.color.withOpacity(0.3)),
                                boxShadow: [
                                  BoxShadow(
                                      color: chapter.color.withOpacity(0.08), blurRadius: 16)
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('KEY TAKEAWAY',
                                      style: AppTextStyles.orbitron(11,
                                          color: chapter.color, weight: FontWeight.bold)),
                                  const SizedBox(height: 8),
                                  Text(section.takeaway!,
                                      style: AppTextStyles.body(14, weight: FontWeight.w600)),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                          ],
                        ],
                      );
                    }),

                    const SizedBox(height: 20),

                    // Next / Complete Button
                    CyberButton(
                      label: chapter.index + 1 < kAcademyChapters.length
                          ? 'MARK COMPLETED & NEXT CHAPTER →'
                          : 'COMPLETE FINAL CHAPTER 🎉',
                      onTap: _markAsDoneAndNext,
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
