import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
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
