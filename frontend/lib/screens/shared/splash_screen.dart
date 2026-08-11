import 'package:flutter/material.dart';
import 'dart:async';
import '../../theme/app_theme.dart';
import 'onboarding_screen.dart';
import '../../services/auth_service.dart';
import '../elder/elder_home_screen.dart';
import '../guardian/guardian_home_screen.dart';
import '../../widgets/common_widgets.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _progress;
  late Animation<double> _fadeIn;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 2500));
    
    _progress = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
      parent: _ctrl,
      curve: Interval(0.1, 0.9, curve: Curves.easeInOut),
    ));
    
    _fadeIn = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
      parent: _ctrl, 
      curve: Interval(0, 0.4, curve: Curves.easeIn)
    ));

    _scale = Tween<double>(begin: 0.8, end: 1.0).animate(CurvedAnimation(
      parent: _ctrl,
      curve: Interval(0, 0.5, curve: Curves.easeOutBack)
    ));

    _ctrl.forward();
    Timer(const Duration(milliseconds: 3200), () async {
      if (!mounted) return;
      
      final user = AuthService().currentUser;
      if (user != null) {
        final profile = await AuthService().getUserProfile(user.uid);
        if (mounted) {
          final profileData = profile.data() as Map<String, dynamic>?;
          if (profile.exists && profileData?['role'] == 'guardian') {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => GuardianHomeScreen()));
          } else {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ElderHomeScreen()));
          }
        }
      } else {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => OnboardingScreen()));
      }
    });
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PremiumBackground(
        child: Stack(
          children: [
            Center(
              child: FadeTransition(
                opacity: _fadeIn,
                child: ScaleTransition(
                  scale: _scale,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Shield logo
                      Container(
                        width: 140, height: 140,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.3),
                              blurRadius: 60,
                              spreadRadius: 10,
                            )
                          ],
                        ),
                        child: Icon(Icons.shield_rounded, size: 80, color: AppColors.primary),
                      ),
                      const SizedBox(height: 32),
                      Text(
                        'ELDERSHIELD',
                        style: AppTextStyles.heading(32, weight: FontWeight.w800).copyWith(letterSpacing: 4),
                      ),
                      const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.bgGlass,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                      ),
                      child: Text(
                        'CRYPTO-SECURED PROTECTION',
                        style: AppTextStyles.mono(11, color: AppColors.primary, weight: FontWeight.bold).copyWith(letterSpacing: 2),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Progress bar at bottom
          Positioned(
            bottom: 80, left: 60, right: 60,
            child: AnimatedBuilder(
              animation: _progress,
              builder: (_, __) => Column(
                children: [
                  SizedBox(
                    height: 4,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        value: _progress.value,
                        backgroundColor: Colors.white.withOpacity(0.05),
                        valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'ESTABLISHING SECURE PROTOCOLS...',
                    style: AppTextStyles.mono(10, color: AppColors.textMuted).copyWith(letterSpacing: 1),
                  ),
                ],
              ),
            ),
          ),
          ],
        ),
      ),
    );
  }
}
