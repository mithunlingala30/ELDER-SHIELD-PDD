import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../screens/elder/elder_notifications_screen.dart';
import '../screens/guardian/guardian_notifications_screen.dart';
import '../screens/elder/sos_screen.dart';

/// Helper to detect if app is running on Web or Desktop wide viewport.
bool isWebDesktop(BuildContext context) {
  return (kIsWeb || TargetPlatform.macOS == defaultTargetPlatform || TargetPlatform.windows == defaultTargetPlatform || TargetPlatform.linux == defaultTargetPlatform) &&
      MediaQuery.of(context).size.width >= 700;
}

class WebLayoutWrapper extends StatelessWidget {
  final Widget child;
  final int currentIndex;
  final ValueChanged<int> onTabSelected;
  final String role; // 'elder' | 'guardian'

  const WebLayoutWrapper({
    super.key,
    required this.child,
    required this.currentIndex,
    required this.onTabSelected,
    this.role = 'elder',
  });

  @override
  Widget build(BuildContext context) {
    if (!isWebDesktop(context)) {
      return child;
    }

    final user = AuthService().currentUser;

    final navItems = role == 'elder'
        ? [
            const _NavItemData(icon: Icons.shield_rounded, label: 'VAULT GUARD'),
            const _NavItemData(icon: Icons.sms_rounded, label: 'SMS INBOX'),
            const _NavItemData(icon: Icons.link_rounded, label: 'LINK SCANNER'),
            const _NavItemData(icon: Icons.menu_book_rounded, label: 'CYBER ACADEMY'),
            const _NavItemData(icon: Icons.settings_rounded, label: 'SETTINGS'),
          ]
        : [
            const _NavItemData(icon: Icons.dashboard_rounded, label: 'GUARDIAN HQ'),
            const _NavItemData(icon: Icons.notifications_active_rounded, label: 'ALERTS'),
            const _NavItemData(icon: Icons.link_rounded, label: 'LINKS VAULT'),
            const _NavItemData(icon: Icons.bar_chart_rounded, label: 'REPORTS'),
            const _NavItemData(icon: Icons.settings_rounded, label: 'CONFIG'),
          ];

    return Scaffold(
      backgroundColor: AppColors.bg1,
      body: Stack(
        children: [
          // Background ambient mesh glows
          Positioned(
            top: -120,
            left: MediaQuery.of(context).size.width * 0.15,
            child: Container(
              width: 600,
              height: 600,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withOpacity(0.14),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.18),
                    blurRadius: 180,
                    spreadRadius: 100,
                  )
                ],
              ),
            ),
          ),
          Positioned(
            bottom: -100,
            right: -50,
            child: Container(
              width: 500,
              height: 500,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.secondary.withOpacity(0.1),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.secondary.withOpacity(0.12),
                    blurRadius: 180,
                    spreadRadius: 80,
                  )
                ],
              ),
            ),
          ),

          // Main Layout Column
          Column(
            children: [
              // Premium Web Header Navigation Bar
              ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Container(
                    height: 76,
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    decoration: BoxDecoration(
                      color: AppColors.bg2.withOpacity(0.85),
                      border: Border(
                        bottom: BorderSide(color: Colors.white.withOpacity(0.08)),
                      ),
                    ),
                    child: Row(
                      children: [
                        // Left: Brand Logo & Real-time Live Status Badge
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.18),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.primary.withOpacity(0.4)),
                                boxShadow: const [
                                  BoxShadow(color: AppColors.primaryGlow, blurRadius: 16)
                                ],
                              ),
                              child: const Icon(Icons.shield_rounded, color: AppColors.primary, size: 26),
                            ),
                            const SizedBox(width: 14),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      'ELDERSHIELD',
                                      style: AppTextStyles.heading(19, weight: FontWeight.w900).copyWith(letterSpacing: 2.5),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(color: AppColors.primary.withOpacity(0.4)),
                                      ),
                                      child: Text(
                                        'WEB LIVE',
                                        style: AppTextStyles.mono(9, color: AppColors.primary, weight: FontWeight.bold),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    _PulseDot(),
                                    const SizedBox(width: 6),
                                    Text(
                                      role == 'elder' ? 'PROTECTED SENIOR PORTAL' : 'GUARDIAN HQ COMMAND CENTER',
                                      style: AppTextStyles.mono(10, color: AppColors.textSecondary, weight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),

                        const Spacer(),

                        // Center: Navigation Tabs
                        Row(
                          children: List.generate(navItems.length, (i) {
                            final item = navItems[i];
                            final isActive = i == currentIndex;
                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: InkWell(
                                onTap: () => onTabSelected(i),
                                borderRadius: BorderRadius.circular(12),
                                hoverColor: Colors.white.withOpacity(0.06),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: isActive ? AppColors.primary.withOpacity(0.18) : Colors.transparent,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isActive ? AppColors.primary.withOpacity(0.5) : Colors.transparent,
                                    ),
                                    boxShadow: isActive ? [BoxShadow(color: AppColors.primary.withOpacity(0.2), blurRadius: 12)] : [],
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        item.icon,
                                        size: 18,
                                        color: isActive ? AppColors.primary : AppColors.textMuted,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        item.label,
                                        style: AppTextStyles.mono(
                                          12,
                                          color: isActive ? AppColors.textWhite : AppColors.textSecondary,
                                          weight: isActive ? FontWeight.w800 : FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),

                        const Spacer(),

                        // Right: Actions (SOS, Notifications, Profile Avatar)
                        Row(
                          children: [
                            if (role == 'elder') ...[
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.error,
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size(110, 42),
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  elevation: 6,
                                  shadowColor: AppColors.error.withOpacity(0.6),
                                ),
                                icon: const Icon(Icons.sos_rounded, size: 20),
                                label: Text('SOS', style: AppTextStyles.heading(14, weight: FontWeight.w800)),
                                onPressed: () {
                                  Navigator.push(context, MaterialPageRoute(builder: (_) => const SosScreen()));
                                },
                              ),
                              const SizedBox(width: 14),
                            ],

                            // Notifications bell with badge
                            Consumer<NotificationProvider>(
                              builder: (context, provider, child) {
                                final count = provider.unreadCount;
                                return InkWell(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => role == 'elder'
                                            ? const ElderNotificationsScreen()
                                            : const GuardianNotificationsScreen(),
                                      ),
                                    );
                                  },
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.05),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: Colors.white.withOpacity(0.12)),
                                    ),
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        const Icon(Icons.notifications_none_rounded, color: Colors.white, size: 20),
                                        if (count > 0)
                                          Positioned(
                                            top: 8,
                                            right: 8,
                                            child: Container(
                                              width: 9,
                                              height: 9,
                                              decoration: const BoxDecoration(
                                                color: AppColors.error,
                                                shape: BoxShape.circle,
                                                boxShadow: [BoxShadow(color: AppColors.error, blurRadius: 6)],
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),

                            const SizedBox(width: 14),

                            // User Profile Avatar Widget
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: AppColors.bgGlass,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.white.withOpacity(0.12)),
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 14,
                                    backgroundColor: AppColors.primary,
                                    child: Text(
                                      user?.email?.isNotEmpty == true ? user!.email![0].toUpperCase() : 'U',
                                      style: AppTextStyles.heading(12, color: Colors.white),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    user?.email?.split('@').first ?? 'User',
                                    style: AppTextStyles.mono(12, color: AppColors.textWhite, weight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Main Canvas Box centered with 1400px max width
              Expanded(
                child: Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 1400),
                    child: child,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PulseDot extends StatefulWidget {
  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.4, end: 1.0).animate(_ctrl),
      child: Container(
        width: 7,
        height: 7,
        decoration: const BoxDecoration(
          color: AppColors.success,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: AppColors.success, blurRadius: 6)],
        ),
      ),
    );
  }
}

class _NavItemData {
  final IconData icon;
  final String label;
  const _NavItemData({required this.icon, required this.label});
}
