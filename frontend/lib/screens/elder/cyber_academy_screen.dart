import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

// ── Cyber Academy Home ────────────────────────────────────────
class CyberAcademyScreen extends StatelessWidget {
  const CyberAcademyScreen({super.key});

  List<_Cat> get _categories => [
    _Cat(icon: Icons.lock_rounded, label: 'OTP Fraud', lessons: 5, color: AppColors.error),
    _Cat(icon: Icons.sms_rounded, label: 'SMS Scams', lessons: 8, color: AppColors.secondary),
    _Cat(icon: Icons.link_rounded, label: 'Phishing Links', lessons: 6, color: AppColors.warning),
    _Cat(icon: Icons.currency_rupee_rounded, label: 'UPI Scams', lessons: 4, color: AppColors.success),
    _Cat(icon: Icons.call_rounded, label: 'Call Fraud', lessons: 7, color: AppColors.primary),
    _Cat(icon: Icons.shopping_bag_rounded, label: 'Shopping Scams', lessons: 3, color: AppColors.accent),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PremiumBackground(
        child: SafeArea(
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
                          Text('CYBER ACADEMY', style: AppTextStyles.heading(24)),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.warning.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.warning.withOpacity(0.3)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.local_fire_department_rounded, color: AppColors.warning, size: 16),
                                const SizedBox(width: 4),
                                Text('7 DAYS', style: AppTextStyles.mono(12, color: AppColors.warning, weight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      
                      // XP Progress Card
                      GlassCard(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('LEVEL 3 GUARDIAN', style: AppTextStyles.heading(14, color: AppColors.primary)),
                                Text('1240 / 2000 XP', style: AppTextStyles.mono(12, color: AppColors.textSecondary)),
                              ],
                            ),
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: 0.62, 
                                backgroundColor: Colors.white.withOpacity(0.05), 
                                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                                minHeight: 8,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      
                      // Daily challenge
                      GlassCard(
                        borderColor: AppColors.secondary.withOpacity(0.3),
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('⚡ DAILY CHALLENGE', style: AppTextStyles.mono(11, color: AppColors.secondary, weight: FontWeight.bold)),
                                  const SizedBox(height: 4),
                                  Text('Identify the Fraudulent Link', style: AppTextStyles.heading(16)),
                                ],
                              ),
                            ),
                            CyberButton(
                              label: 'START',
                              type: CyberButtonType.secondary,
                              width: 100,
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const QuizScreen())),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                      Text('LEARNING MODULES', style: AppTextStyles.heading(18)),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => GestureDetector(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ArticleDetailScreen())),
                      child: GlassCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(_categories[i].icon, color: _categories[i].color, size: 32),
                            const Spacer(),
                            Text(_categories[i].label, style: AppTextStyles.heading(14)),
                            const SizedBox(height: 4),
                            Text('${_categories[i].lessons} modules', style: AppTextStyles.body(11, color: AppColors.textSecondary)),
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: 0.3, 
                                backgroundColor: Colors.white.withOpacity(0.05), 
                                valueColor: AlwaysStoppedAnimation<Color>(_categories[i].color), 
                                minHeight: 4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    childCount: _categories.length,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, 
                    crossAxisSpacing: 16, 
                    mainAxisSpacing: 16, 
                    childAspectRatio: 1.0,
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

class _Cat {
  final IconData icon;
  final String label;
  final int lessons;
  final Color color;
  const _Cat({required this.icon, required this.label, required this.lessons, required this.color});
}

// ── Article Detail ────────────────────────────────────────────
class ArticleDetailScreen extends StatelessWidget {
  const ArticleDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg2,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero
              Container(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                color: AppColors.bg3,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.textWhite), onPressed: () => Navigator.pop(context)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: AppColors.redDark, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.red.withOpacity(0.4))),
                      child: Text('OTP FRAUD', style: AppTextStyles.orbitron(10, color: AppColors.red)),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  Text('NEVER SHARE YOUR OTP WITH ANYONE', style: AppTextStyles.orbitron(20, weight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Text('ElderShield Security Team • May 2026 • 3 min read', style: AppTextStyles.mono(11, color: AppColors.textMuted)),
                  const SizedBox(height: 14),
                  ClipRRect(borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(value: 0.6, backgroundColor: AppColors.bg5, color: AppColors.cyan, minHeight: 4)),
                  Align(alignment: Alignment.centerRight, child: Text('60% read', style: AppTextStyles.mono(10, color: AppColors.textMuted))),
                ]),
              ),

              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('WHAT IS AN OTP?', style: AppTextStyles.orbitron(15, color: AppColors.cyan)),
                  const SizedBox(height: 8),
                  Text('An OTP (One-Time Password) is a 6-digit number your bank sends to your phone to verify that it is really you making a transaction. It expires in a few minutes.', style: AppTextStyles.body(15, color: AppColors.textSecondary)),
                  const SizedBox(height: 16),

                  // Warning box
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: AppColors.redDark, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.red.withOpacity(0.4))),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Icon(Icons.warning_rounded, color: AppColors.red, size: 20),
                      const SizedBox(width: 10),
                      Expanded(child: Text('"Share your OTP to restore your account" — This is ALWAYS a scam.', style: AppTextStyles.body(13, color: AppColors.red))),
                    ]),
                  ),
                  const SizedBox(height: 16),

                  Text('HOW SCAMMERS TRICK YOU', style: AppTextStyles.orbitron(15, color: AppColors.cyan)),
                  const SizedBox(height: 8),
                  Text('Fraudsters pretend to be bank employees, government officials, or delivery agents. They create urgent situations to make you panic and share your OTP before you have time to think.', style: AppTextStyles.body(15, color: AppColors.textSecondary)),
                  const SizedBox(height: 16),

                  // Tip box
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: AppColors.greenDark, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.green.withOpacity(0.4))),
                    child: Row(children: [
                      const Icon(Icons.lightbulb_rounded, color: AppColors.green, size: 20),
                      const SizedBox(width: 10),
                      Expanded(child: Text('If someone asks for your OTP, hang up immediately and call your bank directly.', style: AppTextStyles.body(13, color: AppColors.green))),
                    ]),
                  ),
                  const SizedBox(height: 20),

                  // Key takeaway
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: AppColors.bg4, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.cyan.withOpacity(0.3)), boxShadow: [BoxShadow(color: AppColors.cyan.withOpacity(0.08), blurRadius: 16)]),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('KEY TAKEAWAY', style: AppTextStyles.orbitron(11, color: AppColors.cyan)),
                      const SizedBox(height: 8),
                      Text('Banks will NEVER call you and ask for your OTP. No exceptions. Ever.', style: AppTextStyles.body(15)),
                    ]),
                  ),
                  const SizedBox(height: 24),

                  // Mini quiz
                  Text('TEST YOUR KNOWLEDGE', style: AppTextStyles.orbitron(14)),
                  const SizedBox(height: 12),
                  CyberButton(label: 'TAKE QUIZ → +25 XP', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const QuizScreen()))),
                  const SizedBox(height: 20),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Quiz Screen ───────────────────────────────────────────────
class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});
  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _step = 2;
  String? _answer;
  bool _revealed = false;

  void _select(String ans) {
    setState(() { _answer = ans; _revealed = true; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg2,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.textWhite), onPressed: () => Navigator.pop(context)),
                Text('SPOT THE SCAM', style: AppTextStyles.orbitron(18, weight: FontWeight.w700)),
                const Spacer(),
                Text('${_step + 1}/5', style: AppTextStyles.mono(14, color: AppColors.cyan)),
              ]),
              const SizedBox(height: 16),

              // Progress dots
              Row(children: List.generate(5, (i) => Container(
                width: i <= _step ? 24 : 16, height: 8,
                margin: const EdgeInsets.only(right: 6),
                decoration: BoxDecoration(
                  color: i <= _step ? AppColors.cyan : AppColors.bg5,
                  borderRadius: BorderRadius.circular(4),
                ),
              ))),
              const SizedBox(height: 24),

              // SMS card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.bg5,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _revealed && _answer == 'scam' ? AppColors.red.withOpacity(0.6) : AppColors.border),
                  boxShadow: _revealed && _answer == 'scam' ? [BoxShadow(color: AppColors.red.withOpacity(0.2), blurRadius: 16)] : [],
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('VM-SBIBNK', style: AppTextStyles.mono(13, color: AppColors.cyan)),
                  const SizedBox(height: 8),
                  Text('URGENT: Your account is blocked. Call 08001234567 and share OTP 847231 to restore access immediately.', style: AppTextStyles.body(15)),
                ]),
              ),
              const SizedBox(height: 24),

              Text('IS THIS MESSAGE SAFE OR A SCAM?', style: AppTextStyles.orbitron(16), textAlign: TextAlign.center),
              const SizedBox(height: 20),

              CyberButton(label: '✅  SAFE', type: CyberButtonType.ghost, onTap: _revealed ? null : () => _select('safe')),
              const SizedBox(height: 12),
              CyberButton(label: '🚨  SCAM', type: CyberButtonType.danger, onTap: _revealed ? null : () => _select('scam')),

              if (_revealed) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: AppColors.redDark, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.red.withOpacity(0.4))),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Text('SCAM DETECTED! ✓', style: AppTextStyles.orbitron(16, color: AppColors.red)),
                      const Spacer(),
                      Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: AppColors.cyan, borderRadius: BorderRadius.circular(12)), child: Text('+25 XP', style: AppTextStyles.orbitron(10, color: AppColors.bg1))),
                    ]),
                    const SizedBox(height: 8),
                    Text('Banks never block accounts via SMS. They never ask for OTP by phone. The urgency is a pressure tactic used by scammers.', style: AppTextStyles.body(13, color: AppColors.textSecondary)),
                  ]),
                ),
                const SizedBox(height: 16),
                CyberButton(label: 'NEXT QUESTION →', onTap: () => Navigator.pop(context)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
