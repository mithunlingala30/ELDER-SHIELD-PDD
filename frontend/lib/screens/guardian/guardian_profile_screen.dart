import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../services/auth_service.dart';
import '../auth/role_selection_screen.dart';

class GuardianProfileScreen extends StatelessWidget {
  const GuardianProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg2,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              IconButton(
                  icon: const Icon(Icons.arrow_back, color: AppColors.textWhite),
                  onPressed: () {
                    if (Navigator.canPop(context)) Navigator.pop(context);
                  }),
              Text('MY ACCOUNT',
                  style: AppTextStyles.orbitron(18, weight: FontWeight.w700)),
            ]),
            const SizedBox(height: 16),
            // Hero card
            CyberCard(
              child: Column(children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.purple, width: 3),
                    color: AppColors.purple.withOpacity(0.1),
                    boxShadow: [
                      BoxShadow(
                          color: AppColors.purple.withOpacity(0.3),
                          blurRadius: 20)
                    ],
                  ),
                  child: Center(
                    child: Text('RK',
                        style: AppTextStyles.orbitron(28, color: AppColors.purple)),
                  ),
                ),
                const SizedBox(height: 12),
                Text('RAVI KUMAR',
                    style: AppTextStyles.orbitron(20, weight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('ravi@email.com',
                    style: AppTextStyles.mono(13, color: AppColors.cyan)),
                Text('+91 87654 32109',
                    style: AppTextStyles.mono(12, color: AppColors.textMuted)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                  decoration: BoxDecoration(
                      color: AppColors.purple.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.purple.withOpacity(0.4))),
                  child: Text('GUARDIAN',
                      style: AppTextStyles.orbitron(11, color: AppColors.purple)),
                ),
                const SizedBox(height: 4),
                Text('Member since January 2026',
                    style: AppTextStyles.mono(11, color: AppColors.textMuted)),
              ]),
            ),
            const SizedBox(height: 20),
            // Stats
            Row(children: const [
              Expanded(child: _GStat('1', 'Elders\nMonitored', AppColors.cyan)),
              SizedBox(width: 12),
              Expanded(child: _GStat('47', 'Threats\nIntercepted', AppColors.green)),
              SizedBox(width: 12),
              Expanded(child: _GStat('12', 'Days\nActive', AppColors.cyan)),
            ]),
            const SizedBox(height: 20),
            // Level
            CyberCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('GUARDIAN LEVEL',
                    style: AppTextStyles.orbitron(11, color: AppColors.cyan)),
                const SizedBox(height: 10),
                Row(children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                        color: AppColors.purple.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10)),
                    child: Icon(Icons.admin_panel_settings_rounded,
                        color: AppColors.purple, size: 28),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('LEVEL 2 — PROTECTOR',
                        style: AppTextStyles.orbitron(14)),
                    const SizedBox(height: 6),
                    ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                            value: 0.82,
                            backgroundColor: AppColors.bg5,
                            color: AppColors.purple,
                            minHeight: 6)),
                    const SizedBox(height: 4),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text('820 / 1000 XP',
                          style: AppTextStyles.mono(10, color: AppColors.textMuted)),
                      Text('Next: Level 3 — CYBER GUARDIAN',
                          style: AppTextStyles.mono(9, color: AppColors.textMuted)),
                    ]),
                  ])),
                ]),
              ]),
            ),
            const SizedBox(height: 20),
            CyberCard(
              padding: EdgeInsets.zero,
              child: Column(children: [
                _ActionRow(Icons.edit_rounded, 'Edit profile'),
                const Divider(height: 1, color: AppColors.border),
                _ActionRow(Icons.lock_outline_rounded, 'Change password'),
                const Divider(height: 1, color: AppColors.border),
                _ActionRow(Icons.notifications_outlined, 'Notification preferences'),
                const Divider(height: 1, color: AppColors.border),
                _ActionRow(Icons.privacy_tip_outlined, 'Privacy settings'),
                const Divider(height: 1, color: AppColors.border),
                _ActionRow(Icons.help_outline_rounded, 'Help & support'),
                const Divider(height: 1, color: AppColors.border),
                GestureDetector(
                  onTap: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        backgroundColor: AppColors.bg4,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        title: Text('SIGN OUT?', style: AppTextStyles.orbitron(16, color: AppColors.red)),
                        content: Text('Are you sure you want to sign out?', style: AppTextStyles.body(14)),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('CANCEL', style: AppTextStyles.mono(12, color: AppColors.textSecondary))),
                          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text('SIGN OUT', style: AppTextStyles.mono(12, color: AppColors.red))),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      await AuthService().signOut();
                      if (context.mounted) {
                        Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (_) => const LoginScreen()),
                          (_) => false,
                        );
                      }
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Row(children: [
                      const Icon(Icons.logout_rounded, color: AppColors.red, size: 20),
                      const SizedBox(width: 12),
                      Text('Sign out', style: AppTextStyles.body(15, color: AppColors.red)),
                    ]),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 30),
          ]),
        ),
      ),
    );
  }
}

class _GStat extends StatelessWidget {
  final String value, label;
  final Color color;
  const _GStat(this.value, this.label, this.color);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
            color: AppColors.bg4,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border)),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(value,
              style: AppTextStyles.orbitron(22, color: color, weight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(label,
              style: AppTextStyles.mono(9, color: AppColors.textSecondary),
              textAlign: TextAlign.center),
        ]),
      );
}

class _ActionRow extends StatelessWidget {
  final IconData icon;
  final String label;
  const _ActionRow(this.icon, this.label);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(children: [
          Icon(icon, color: AppColors.textSecondary, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: AppTextStyles.body(15))),
          const Icon(Icons.chevron_right_rounded,
              color: AppColors.textMuted, size: 20),
        ]),
      );
}
