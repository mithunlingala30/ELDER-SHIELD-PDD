import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

// ── Biometric Auth ────────────────────────────────────────────
class BiometricScreen extends StatefulWidget {
  const BiometricScreen({super.key});
  @override
  State<BiometricScreen> createState() => _BiometricScreenState();
}

class _BiometricScreenState extends State<BiometricScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _pulse;
  String _status = 'idle'; // idle | success | fail

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.8, end: 1.1)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Color get _color {
    switch (_status) {
      case 'success': return AppColors.green;
      case 'fail': return AppColors.red;
      default: return AppColors.cyan;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg1,
      body: Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          AnimatedBuilder(
            animation: _pulse,
            builder: (_, child) => Transform.scale(
              scale: _status == 'idle' ? _pulse.value : 1,
              child: child,
            ),
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _color.withOpacity(0.1),
                boxShadow: [
                  BoxShadow(color: _color.withOpacity(0.4), blurRadius: 40)
                ],
              ),
              child: Icon(
                _status == 'success'
                    ? Icons.check_rounded
                    : _status == 'fail'
                        ? Icons.close_rounded
                        : Icons.fingerprint_rounded,
                color: _color,
                size: 64,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            _status == 'success'
                ? 'AUTHENTICATED'
                : _status == 'fail'
                    ? 'TRY AGAIN'
                    : 'PLACE YOUR FINGER',
            style: AppTextStyles.orbitron(16, color: _color),
          ),
          const SizedBox(height: 40),
          // Demo buttons
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            GestureDetector(
              onTap: () => setState(() => _status = 'success'),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                    color: AppColors.green.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.green.withOpacity(0.4))),
                child: Text('Simulate Success',
                    style: AppTextStyles.mono(12, color: AppColors.green)),
              ),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: () => setState(() => _status = 'fail'),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                    color: AppColors.red.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.red.withOpacity(0.4))),
                child: Text('Simulate Fail',
                    style: AppTextStyles.mono(12, color: AppColors.red)),
              ),
            ),
          ]),
          const SizedBox(height: 24),
          Text('Or use your PIN',
              style: AppTextStyles.body(13, color: AppColors.textSecondary)),
        ]),
      ),
    );
  }
}

// ── Permissions Screen ────────────────────────────────────────
class PermissionsScreen extends StatefulWidget {
  const PermissionsScreen({super.key});
  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen> {
  final Map<String, bool> _granted = {
    'sms': false,
    'notifications': false,
    'location': false,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg2,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('PERMISSIONS NEEDED',
                  style: AppTextStyles.orbitron(22, weight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text('ElderShield needs these to protect you',
                  style: AppTextStyles.body(15, color: AppColors.textSecondary)),
              const SizedBox(height: 28),
              _PermCard(
                icon: Icons.sms_rounded,
                color: AppColors.cyan,
                title: 'READ SMS MESSAGES',
                subtitle: 'Required to scan messages for scams',
                granted: _granted['sms']!,
                optional: false,
                onAllow: () => setState(() => _granted['sms'] = true),
              ),
              const SizedBox(height: 12),
              _PermCard(
                icon: Icons.notifications_rounded,
                color: AppColors.cyan,
                title: 'SEND NOTIFICATIONS',
                subtitle: 'Required to alert you about threats',
                granted: _granted['notifications']!,
                optional: false,
                onAllow: () => setState(() => _granted['notifications'] = true),
              ),
              const SizedBox(height: 12),
              _PermCard(
                icon: Icons.location_on_rounded,
                color: AppColors.amber,
                title: 'LOCATION ACCESS',
                subtitle: 'Used only during SOS emergencies (optional)',
                granted: _granted['location']!,
                optional: true,
                onAllow: () => setState(() => _granted['location'] = true),
              ),
              const Spacer(),
              CyberButton(
                label: 'CONTINUE →',
                onTap: _granted['sms']! && _granted['notifications']!
                    ? () => Navigator.pop(context)
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PermCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title, subtitle;
  final bool granted, optional;
  final VoidCallback onAllow;

  const _PermCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.granted,
    required this.optional,
    required this.onAllow,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bg4,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: granted ? color.withOpacity(0.4) : AppColors.border),
      ),
      child: Row(children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: color, size: 26),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: AppTextStyles.orbitron(13)),
            const SizedBox(height: 3),
            Text(subtitle,
                style: AppTextStyles.body(12, color: AppColors.textSecondary)),
            if (optional && !granted)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('SKIP (NOT RECOMMENDED)',
                    style: AppTextStyles.mono(10, color: AppColors.amber)),
              ),
          ]),
        ),
        const SizedBox(width: 10),
        granted
            ? Row(children: [
                const Icon(Icons.check_circle_rounded,
                    color: AppColors.green, size: 18),
                const SizedBox(width: 4),
                Text('GRANTED',
                    style: AppTextStyles.orbitron(9, color: AppColors.green)),
              ])
            : GestureDetector(
                onTap: onAllow,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                      color: color, borderRadius: BorderRadius.circular(20)),
                  child: Text('ALLOW →',
                      style: AppTextStyles.orbitron(10, color: AppColors.bg1)),
                ),
              ),
      ]),
    );
  }
}

// ── App Update Screen ─────────────────────────────────────────
class AppUpdateScreen extends StatelessWidget {
  const AppUpdateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg2,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.cyan.withOpacity(0.1),
                  boxShadow: [
                    BoxShadow(
                        color: AppColors.cyan.withOpacity(0.3), blurRadius: 40)
                  ],
                ),
                child: const Icon(Icons.system_update_rounded,
                    color: AppColors.cyan, size: 52),
              ),
              const SizedBox(height: 24),
              Text('UPDATE AVAILABLE',
                  style:
                      AppTextStyles.orbitron(22, weight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text('v2.0.0 — Major security improvements',
                  style: AppTextStyles.mono(13, color: AppColors.cyan)),
              const SizedBox(height: 24),
              CyberCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("WHAT'S NEW",
                        style: AppTextStyles.orbitron(11, color: AppColors.cyan)),
                    const SizedBox(height: 12),
                    ...[
                      'Improved AI scam detection',
                      'Faster SMS scanning engine',
                      'New cyber awareness lessons',
                    ].map((f) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(children: [
                            const Icon(Icons.check_circle_rounded,
                                color: AppColors.green, size: 18),
                            const SizedBox(width: 10),
                            Text(f, style: AppTextStyles.body(14)),
                          ]),
                        )),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              CyberButton(label: 'UPDATE NOW →', onTap: () {}),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Text('REMIND ME LATER',
                    style:
                        AppTextStyles.mono(13, color: AppColors.textMuted)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
