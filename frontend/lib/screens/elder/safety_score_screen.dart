import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class SafetyScoreScreen extends StatelessWidget {
  const SafetyScoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PremiumBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton.filled(
                      onPressed: () {
                        if (Navigator.canPop(context)) Navigator.pop(context);
                      },
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.bgGlass,
                        foregroundColor: AppColors.textWhite,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text('MY SAFETY PROFILE', style: AppTextStyles.heading(20)),
                  ],
                ),
                const SizedBox(height: 32),
                
                // Big score card
                GlassCard(
                  padding: const EdgeInsets.all(32),
                  child: Center(
                    child: Column(
                      children: [
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 180,
                              height: 180,
                              child: CircularProgressIndicator(
                                value: 0.847,
                                backgroundColor: Colors.white.withOpacity(0.05),
                                color: AppColors.success,
                                strokeWidth: 12,
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('847', style: AppTextStyles.heading(48, color: AppColors.success)),
                                Text('SAFETY SCORE', style: AppTextStyles.mono(12, color: AppColors.textSecondary, weight: FontWeight.bold)),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Text('LEVEL 4 PROTECTOR', style: AppTextStyles.heading(14, color: AppColors.primary)),
                        const SizedBox(height: 8),
                        Text('Strong security posture', style: AppTextStyles.body(14, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                
                // Stats grid
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.5,
                  children: const [
                    _ScoreStat('47', 'Threats Blocked', AppColors.error),
                    _ScoreStat('12', 'Lessons Done', AppColors.primary),
                    _ScoreStat('100%', 'OTP Protected', AppColors.success),
                    _ScoreStat('312', 'SMS Scanned', AppColors.primary),
                  ],
                ),
                const SizedBox(height: 32),
                
                Text('THREAT ACTIVITY', style: AppTextStyles.heading(18)),
                const SizedBox(height: 16),
                GlassCard(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('7-DAY OVERVIEW', style: AppTextStyles.mono(12, color: AppColors.primary, weight: FontWeight.bold)),
                          Text('TRENDING DOWN', style: AppTextStyles.mono(10, color: AppColors.success)),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: const [
                          _MiniBar('M', 2, AppColors.error),
                          _MiniBar('T', 0, AppColors.success),
                          _MiniBar('W', 3, AppColors.error),
                          _MiniBar('T', 1, AppColors.warning),
                          _MiniBar('F', 5, AppColors.error),
                          _MiniBar('S', 2, AppColors.warning),
                          _MiniBar('S', 4, AppColors.error),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                
                Text('ACHIEVEMENTS', style: AppTextStyles.heading(18)),
                const SizedBox(height: 16),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 3,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  children: const [
                    _Badge('🛡', 'SCAM STOPPER', AppColors.primary, false),
                    _Badge('🔐', 'OTP GUARDIAN', AppColors.success, false),
                    _Badge('📚', 'QUIZ MASTER', AppColors.warning, false),
                    _Badge('🔥', 'STREAK', AppColors.error, false),
                    _Badge('⭐', 'LEVEL 5', AppColors.secondary, true),
                    _Badge('🏆', 'CHAMPION', AppColors.primary, true),
                  ],
                ),
                const SizedBox(height: 48),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ScoreStat extends StatelessWidget {
  final String value, label;
  final Color color;
  const _ScoreStat(this.value, this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(value, style: AppTextStyles.heading(24, color: color)),
          const SizedBox(height: 4),
          Text(label.toUpperCase(), style: AppTextStyles.mono(9, color: AppColors.textSecondary, weight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _MiniBar extends StatelessWidget {
  final String day;
  final int count;
  final Color color;
  const _MiniBar(this.day, this.count, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 8,
          height: (count * 12).toDouble().clamp(4, 90),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 8)],
          ),
        ),
        const SizedBox(height: 8),
        Text(day, style: AppTextStyles.mono(10, color: AppColors.textMuted)),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  final String emoji, label;
  final Color color;
  final bool locked;
  const _Badge(this.emoji, this.label, this.color, this.locked);

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: locked ? 0.4 : 1,
      child: GlassCard(
        opacity: locked ? 0.05 : 0.1,
        borderColor: locked ? Colors.transparent : color.withOpacity(0.3),
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(locked ? '🔒' : emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: AppTextStyles.mono(8, color: locked ? AppColors.textMuted : color, weight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
