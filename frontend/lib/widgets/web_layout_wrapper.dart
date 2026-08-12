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
      MediaQuery.of(context).size.width >= 800;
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
            top: -100,
            left: MediaQuery.of(context).size.width * 0.2,
            child: Container(
              width: 500,
              height: 500,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withOpacity(0.12),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.15),
                    blurRadius: 150,
                    spreadRadius: 80,
                  )
                ],
              ),
            ),
          ),
          Positioned(
            top: 200,
            right: -50,
            child: Container(
              width: 450,
              height: 450,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.secondary.withOpacity(0.08),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.secondary.withOpacity(0.1),
                    blurRadius: 160,
                    spreadRadius: 60,
                  )
                ],
              ),
            ),
          ),

          // Content with Top Header
          Column(
            children: [
              // Premium Web Header Navigation Bar
              ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                  child: Container(
                    height: 72,
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    decoration: BoxDecoration(
                      color: AppColors.bg2.withOpacity(0.8),
                      border: Border(
                        bottom: BorderSide(color: Colors.white.withOpacity(0.08)),
                      ),
                    ),
                    child: Row(
                      children: [
                        // Left: Brand Logo & Title
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                                boxShadow: const [
                                  BoxShadow(color: AppColors.primaryGlow, blurRadius: 12)
                                ],
                              ),
                              child: const Icon(Icons.shield_rounded, color: AppColors.primary, size: 24),
                            ),
                            const SizedBox(width: 14),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'ELDERSHIELD',
                                  style: AppTextStyles.heading(18, weight: FontWeight.w800).copyWith(letterSpacing: 2),
                                ),
                                Row(
                                  children: [
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: const BoxDecoration(
                                        color: AppColors.success,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      role == 'elder' ? 'PROTECTED SENIOR' : 'GUARDIAN MONITOR',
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
                                hoverColor: Colors.white.withOpacity(0.05),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: isActive ? AppColors.primary.withOpacity(0.15) : Colors.transparent,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isActive ? AppColors.primary.withOpacity(0.4) : Colors.transparent,
                                    ),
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
                                          weight: isActive ? FontWeight.w700 : FontWeight.w500,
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
                                  elevation: 4,
                                  shadowColor: AppColors.error.withOpacity(0.5),
                                ),
                                icon: const Icon(Icons.sos_rounded, size: 20),
                                label: Text('SOS', style: AppTextStyles.heading(14, weight: FontWeight.w800)),
                                onPressed: () {
                                  Navigator.push(context, MaterialPageRoute(builder: (_) => const SosScreen()));
                                },
                              ),
                              const SizedBox(width: 14),
                            ],

                            // Notifications bell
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
                                      border: Border.all(color: Colors.white.withOpacity(0.1)),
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
                                              width: 8,
                                              height: 8,
                                              decoration: const BoxDecoration(
                                                color: AppColors.error,
                                                shape: BoxShape.circle,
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

                            // User Profile Avatar
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: AppColors.bgGlass,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.white.withOpacity(0.1)),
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
                                    style: AppTextStyles.mono(12, color: AppColors.textWhite),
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

              // Main Canvas Box centered with 1360px max width
              Expanded(
                child: Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 1360),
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

class _NavItemData {
  final IconData icon;
  final String label;
  const _NavItemData({required this.icon, required this.label});
}
