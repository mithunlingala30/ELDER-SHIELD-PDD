import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ElderNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const ElderNavBar({super.key, required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return _NavBar(
      currentIndex: currentIndex,
      onTap: onTap,
      items: [
        _NavItem(icon: Icons.shield_rounded, label: 'Guard'),
        _NavItem(icon: Icons.sms_rounded, label: 'Inbox'),
        _NavItem(icon: Icons.link_rounded, label: 'Links'),
        _NavItem(icon: Icons.bar_chart_rounded, label: 'Reports'),
        _NavItem(icon: Icons.settings_rounded, label: 'Settings'),
      ],
    );
  }
}

class GuardianNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const GuardianNavBar({super.key, required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return _NavBar(
      currentIndex: currentIndex,
      onTap: onTap,
      items: [
        _NavItem(icon: Icons.dashboard_rounded, label: 'Home'),
        _NavItem(icon: Icons.notifications_active_rounded, label: 'Alerts'),
        _NavItem(icon: Icons.link_rounded, label: 'Vault'),
        _NavItem(icon: Icons.bar_chart_rounded, label: 'Stats'),
        _NavItem(icon: Icons.settings_rounded, label: 'Config'),
      ],
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem({required this.icon, required this.label});
}

class _NavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<_NavItem> items;

  const _NavBar({required this.currentIndex, required this.onTap, required this.items});

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          height: 80,
          decoration: BoxDecoration(
            color: AppColors.bgGlass,
            border: Border(top: BorderSide(color: Colors.white.withOpacity(0.05))),
          ),
          child: Row(
            children: List.generate(items.length, (i) {
              final active = i == currentIndex;
              return Expanded(
                child: GestureDetector(
                  onTap: () => onTap(i),
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        items[i].icon,
                        color: active ? AppColors.primary : AppColors.textMuted,
                        size: 24,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        items[i].label,
                        style: AppTextStyles.mono(10, 
                          color: active ? AppColors.primary : AppColors.textMuted,
                          weight: active ? FontWeight.bold : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
