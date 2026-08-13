import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/web_layout_wrapper.dart';
import '../auth/role_selection_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _ctrl = PageController();
  int _page = 0;

  final _slides = const [
    _Slide(
      icon: Icons.document_scanner_rounded,
      color: AppColors.cyan,
      counter: '01 / 03',
      title: 'WE SCAN EVERY SMS',
      body: 'Every message on your phone is automatically checked. Scams are caught before they reach you.',
    ),
    _Slide(
      icon: Icons.family_restroom_rounded,
      color: AppColors.purple,
      counter: '02 / 03',
      title: 'YOUR GUARDIAN GETS INSTANT ALERTS',
      body: 'The moment a scam is detected, your trusted family member is notified immediately. You are never alone.',
    ),
    _Slide(
      icon: Icons.sos_rounded,
      color: AppColors.red,
      counter: '03 / 03',
      title: 'ONE TAP EMERGENCY HELP',
      body: 'If you ever feel scared or confused online, one tap on SOS instantly alerts your guardian with your location.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    if (isWebDesktop(context)) {
      return Scaffold(
        backgroundColor: AppColors.bg1,
        body: Stack(
          children: [
            // Ambient Mesh Glows
            Positioned(
              top: -150,
              left: MediaQuery.of(context).size.width * 0.2,
              child: Container(
                width: 650,
                height: 650,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withOpacity(0.15),
                  boxShadow: [
                    BoxShadow(color: AppColors.primary.withOpacity(0.2), blurRadius: 200, spreadRadius: 100),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: -150,
              right: -100,
              child: Container(
                width: 600,
                height: 600,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.secondary.withOpacity(0.12),
                  boxShadow: [
                    BoxShadow(color: AppColors.secondary.withOpacity(0.15), blurRadius: 200, spreadRadius: 80),
                  ],
                ),
              ),
            ),

            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 40),
                child: Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 1280),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Web Header Brand
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.primary.withOpacity(0.4)),
                                boxShadow: const [BoxShadow(color: AppColors.primaryGlow, blurRadius: 16)],
                              ),
                              child: const Icon(Icons.shield_rounded, color: AppColors.primary, size: 30),
                            ),
                            const SizedBox(width: 16),
                            Text('ELDERSHIELD', style: AppTextStyles.heading(24, weight: FontWeight.w900).copyWith(letterSpacing: 3)),
                            const Spacer(),
                            GestureDetector(
                              onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.06),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.white.withOpacity(0.15)),
                                ),
                                child: Text('SIGN IN TO VAULT →', style: AppTextStyles.mono(13, color: AppColors.textWhite, weight: FontWeight.bold)),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 60),

                        // Hero Banner
                        Center(
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(30),
                                  border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle)),
                                    const SizedBox(width: 8),
                                    Text('NEXT-GEN REALTIME CYBER SHIELD FOR SENIORS', style: AppTextStyles.mono(11, color: AppColors.primary, weight: FontWeight.bold).copyWith(letterSpacing: 2)),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 24),
                              Text(
                                'Complete Real-time Protection\nFor Elderly Citizens & Families',
                                textAlign: TextAlign.center,
                                style: AppTextStyles.heading(44, weight: FontWeight.w900).copyWith(height: 1.15),
                              ),
                              const SizedBox(height: 16),
                              Container(
                                constraints: const BoxConstraints(maxWidth: 720),
                                child: Text(
                                  'ElderShield harnesses real-time AI to intercept scam SMS, neutralize phishing URLs, and instantly dispatch emergency SOS alerts to designated family guardians.',
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.body(16, color: AppColors.textSecondary),
                                ),
                              ),
                              const SizedBox(height: 36),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 240,
                                    child: CyberButton(
                                      label: 'GET STARTED NOW →',
                                      onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const RoleSelectionScreen())),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 70),

                        // 3 Feature Showcase Cards Row
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: _slides.map((slide) => Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: GlassCard(
                                padding: const EdgeInsets.all(32),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 64,
                                      height: 64,
                                      decoration: BoxDecoration(
                                        color: slide.color.withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(18),
                                        border: Border.all(color: slide.color.withOpacity(0.3)),
                                        boxShadow: [BoxShadow(color: slide.color.withOpacity(0.2), blurRadius: 16)],
                                      ),
                                      child: Icon(slide.icon, color: slide.color, size: 32),
                                    ),
                                    const SizedBox(height: 24),
                                    Text(slide.counter, style: AppTextStyles.mono(12, color: slide.color, weight: FontWeight.bold)),
                                    const SizedBox(height: 8),
                                    Text(slide.title, style: AppTextStyles.heading(18, weight: FontWeight.w800)),
                                    const SizedBox(height: 12),
                                    Text(slide.body, style: AppTextStyles.body(14, color: AppColors.textSecondary)),
                                  ],
                                ),
                              ),
                            ),
                          )).toList(),
                        ),

                        const SizedBox(height: 60),

                        // Footer stats bar
                        GlassCard(
                          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _WebStatItem(value: '99.9%', label: 'Threat Interception Rate'),
                              _WebStatItem(value: '< 500ms', label: 'Guardian Alert Dispatch'),
                              _WebStatItem(value: '24/7', label: 'Active Vault Monitoring'),
                              _WebStatItem(value: '100%', label: 'Elder Financial Safety'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.bg2,
      body: Column(
        children: [
          // Illustration area
          Expanded(
            flex: 5,
            child: PageView.builder(
              controller: _ctrl,
              onPageChanged: (i) => setState(() => _page = i),
              itemCount: _slides.length,
              itemBuilder: (_, i) => _IllustrationArea(slide: _slides[i]),
            ),
          ),

          // Bottom card
          Container(
            decoration: BoxDecoration(
              color: AppColors.bg3,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            ),
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_slides[_page].counter, style: AppTextStyles.mono(11, color: AppColors.cyan)),
                    // dots
                    Row(
                      children: List.generate(3, (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.only(left: 6),
                        width: i == _page ? 20 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i == _page ? AppColors.cyan : AppColors.bg5,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      )),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(_slides[_page].title, style: AppTextStyles.orbitron(20, weight: FontWeight.w700)),
                const SizedBox(height: 12),
                Text(_slides[_page].body, style: AppTextStyles.body(15, color: AppColors.textSecondary)),
                const SizedBox(height: 28),
                CyberButton(
                  label: _page < 2 ? 'NEXT →' : 'GET STARTED →',
                  onTap: () {
                    if (_page < 2) {
                      _ctrl.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                    } else {
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const RoleSelectionScreen()));
                    }
                  },
                ),
                if (_page == 2) ...[
                  const SizedBox(height: 16),
                  Center(
                    child: GestureDetector(
                      onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
                      child: Text('Already have an account? Sign in', style: AppTextStyles.body(13, color: AppColors.textSecondary)),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WebStatItem extends StatelessWidget {
  final String value, label;
  const _WebStatItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: AppTextStyles.heading(24, color: AppColors.primary, weight: FontWeight.w900)),
        const SizedBox(height: 4),
        Text(label, style: AppTextStyles.mono(11, color: AppColors.textSecondary)),
      ],
    );
  }
}

class _Slide {
  final IconData icon;
  final Color color;
  final String counter, title, body;
  const _Slide({required this.icon, required this.color, required this.counter, required this.title, required this.body});
}

class _IllustrationArea extends StatelessWidget {
  final _Slide slide;
  const _IllustrationArea({required this.slide});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.bg2,
      child: Center(
        child: Container(
          width: 160, height: 160,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: slide.color.withOpacity(0.1),
            boxShadow: [BoxShadow(color: slide.color.withOpacity(0.3), blurRadius: 60)],
          ),
          child: Icon(slide.icon, size: 80, color: slide.color),
        ),
      ),
    );
  }
}
