import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../services/auth_service.dart';
import '../../services/notification_service.dart';
import '../auth/role_selection_screen.dart';
import '../shared/extra_screens.dart';

// ── Elder Settings ────────────────────────────────────────────
class ElderSettingsScreen extends StatefulWidget {
  const ElderSettingsScreen({super.key});
  @override
  State<ElderSettingsScreen> createState() => _ElderSettingsScreenState();
}

class _ElderSettingsScreenState extends State<ElderSettingsScreen> {
  String _alertSensitivity = 'Medium';
  String _alertGuardianFor = 'High Risk Only';
  String _textSize = 'Large';

  void _showEditProfileDialog(BuildContext context, String currentName, String currentPhone) {
    final nameCtrl = TextEditingController(text: currentName);
    final phoneCtrl = TextEditingController(text: currentPhone);
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bg4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('EDIT PROFILE', style: AppTextStyles.orbitron(16, color: AppColors.cyan)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              style: AppTextStyles.mono(14, color: AppColors.textWhite),
              decoration: InputDecoration(
                labelText: 'Name',
                labelStyle: AppTextStyles.mono(11, color: AppColors.cyan),
                filled: true, fillColor: AppColors.bg5,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.cyan)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phoneCtrl,
              style: AppTextStyles.mono(14, color: AppColors.textWhite),
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: 'Phone',
                labelStyle: AppTextStyles.mono(11, color: AppColors.cyan),
                filled: true, fillColor: AppColors.bg5,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.cyan)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('CANCEL', style: AppTextStyles.mono(12, color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () async {
              final uid = AuthService().currentUser?.uid;
              if (uid != null) {
                await FirebaseFirestore.instance.collection('users').doc(uid).update({
                  'name': nameCtrl.text.trim(),
                  'phone': phoneCtrl.text.trim(),
                });
              }
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Profile updated successfully'), behavior: SnackBarBehavior.floating),
                );
              }
            },
            child: Text('SAVE', style: AppTextStyles.mono(12, color: AppColors.cyan)),
          ),
        ],
      ),
    );
  }

  void _showOptionPicker(BuildContext context, String title, List<String> options, String current, ValueChanged<String> onSelect) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.bg3,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.textMuted, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 16),
            Text(title, style: AppTextStyles.orbitron(16, color: AppColors.cyan)),
            const SizedBox(height: 16),
            ...options.map((opt) => GestureDetector(
              onTap: () {
                onSelect(opt);
                Navigator.pop(ctx);
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: opt == current ? AppColors.cyan.withOpacity(0.1) : AppColors.bg5,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: opt == current ? AppColors.cyan : AppColors.border),
                ),
                child: Row(
                  children: [
                    Text(opt, style: AppTextStyles.body(15, color: opt == current ? AppColors.cyan : AppColors.textWhite)),
                    const Spacer(),
                    if (opt == current) const Icon(Icons.check_circle_rounded, color: AppColors.cyan, size: 20),
                  ],
                ),
              ),
            )),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _showPrivacyPolicy(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.bg3,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.4, 
        maxChildSize: 0.9,
        expand: false,
        builder: (_, scrollCtrl) => SingleChildScrollView(
          controller: scrollCtrl,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.textMuted, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 16),
              Text('PRIVACY POLICY', style: AppTextStyles.orbitron(18, color: AppColors.cyan)),
              const SizedBox(height: 4),
              Text('Last updated: May 2026', style: AppTextStyles.mono(11, color: AppColors.textMuted)),
              const SizedBox(height: 16),
              ...[
                ('Data Collection', 'ElderShield collects SMS metadata solely for threat analysis. We do not store or share the content of your personal messages with any third parties.'),
                ('Security', 'All data is encrypted end-to-end. Your security is our top priority. We use industry-standard AES-256 encryption.'),
                ('Guardian Access', 'Your linked guardian can view threat alerts and risk scores. They cannot read your messages directly.'),
                ('Data Retention', 'Scan results are retained for 30 days. You can request data deletion at any time.'),
                ('Permissions', 'SMS permission is used only for local threat scanning. Location is used only during SOS events.'),
              ].map((section) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(section.$1, style: AppTextStyles.orbitron(13, color: AppColors.textWhite)),
                  const SizedBox(height: 6),
                  Text(section.$2, style: AppTextStyles.body(14, color: AppColors.textSecondary)),
                ]),
              )),
            ],
          ),
        ),
      ),
    );
  }

  void _showAppVersion(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bg4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(children: [
          const Icon(Icons.shield_rounded, color: AppColors.cyan, size: 28),
          const SizedBox(width: 10),
          Text('ELDERSHIELD', style: AppTextStyles.orbitron(16, color: AppColors.cyan)),
        ]),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Version 1.0.0 (Build 1)', style: AppTextStyles.mono(14, color: AppColors.textWhite)),
            const SizedBox(height: 8),
            Text('© 2026 ElderShield Team', style: AppTextStyles.body(13, color: AppColors.textSecondary)),
            const SizedBox(height: 4),
            Text('Protecting elders from cyber threats', style: AppTextStyles.body(13, color: AppColors.textMuted)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('OK', style: AppTextStyles.mono(12, color: AppColors.cyan))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;

    return Scaffold(
      backgroundColor: AppColors.bg2,
      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance.collection('users').doc(user?.uid).snapshots(),
          builder: (context, snapshot) {
            String name = "User";
            String phone = "+91 00000 00000";
            String guardianName = "No Guardian";
            String referralCode = "";
            if (snapshot.hasData && snapshot.data!.exists) {
              name = snapshot.data!.get('name') ?? "User";
              phone = snapshot.data!.get('phone') ?? "+91 00000 00000";
              guardianName = snapshot.data!.get('guardianName') ?? "No Guardian";
              try {
                referralCode = snapshot.data!.get('referralCode') ?? "";
              } catch (e) {
                referralCode = "";
              }
            }

            return SingleChildScrollView(
              child: Column(
                children: [
                  // Profile card
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                    color: AppColors.bg3,
                    child: Row(children: [
                      Text('SETTINGS', style: AppTextStyles.orbitron(18, weight: FontWeight.w700)),
                      const Spacer(),
                      CircleAvatar(backgroundColor: AppColors.cyan.withOpacity(0.15), child: Text(name.isNotEmpty ? name[0].toUpperCase() : 'U', style: AppTextStyles.orbitron(14, color: AppColors.cyan))),
                    ]),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      GestureDetector(
                        onTap: () => _showEditProfileDialog(context, name, phone),
                        child: CyberCard(
                          child: Row(children: [
                            Container(width: 56, height: 56, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.cyan, width: 2), color: AppColors.cyan.withOpacity(0.1)),
                              child: const Icon(Icons.person_rounded, color: AppColors.cyan, size: 28)),
                            const SizedBox(width: 14),
                            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(name, style: AppTextStyles.orbitron(16)),
                              Text(phone, style: AppTextStyles.mono(12, color: AppColors.cyan)),
                              if (referralCode.isNotEmpty)
                                GestureDetector(
                                  onTap: () {
                                    Clipboard.setData(ClipboardData(text: referralCode));
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Code $referralCode copied!', style: AppTextStyles.mono(12, color: AppColors.textWhite)),
                                        behavior: SnackBarBehavior.floating,
                                        backgroundColor: AppColors.bg4,
                                        duration: const Duration(seconds: 2),
                                      ),
                                    );
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: AppColors.amber.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(4),
                                            border: Border.all(color: AppColors.amber.withOpacity(0.3)),
                                          ),
                                          child: Text('REF: $referralCode', style: AppTextStyles.mono(9, color: AppColors.amber, weight: FontWeight.bold)),
                                        ),
                                        const SizedBox(width: 4),
                                        Icon(Icons.copy_rounded, size: 12, color: AppColors.amber.withOpacity(0.7)),
                                      ],
                                    ),
                                  ),
                                ),
                            ])),
                            Text('EDIT →', style: AppTextStyles.mono(11, color: AppColors.cyan)),
                          ]),
                        ),
                      ),
                      const SizedBox(height: 24),

                      _SettingsSection(title: 'SECURITY', items: [
                        _ToggleItem('SMS Auto-Scan', true, onChanged: (v) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('SMS Auto-Scan ${v ? "enabled" : "disabled"}'), behavior: SnackBarBehavior.floating, duration: const Duration(seconds: 1)));
                        }),
                        _ToggleItem('Link Scanner', true, onChanged: (v) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Link Scanner ${v ? "enabled" : "disabled"}'), behavior: SnackBarBehavior.floating, duration: const Duration(seconds: 1)));
                        }),
                        _ToggleItem('OTP Alert Mode', true, onChanged: (v) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('OTP Alert Mode ${v ? "enabled" : "disabled"}'), behavior: SnackBarBehavior.floating, duration: const Duration(seconds: 1)));
                        }),
                        _ArrowItem('Alert Sensitivity', _alertSensitivity, onTap: () {
                          _showOptionPicker(context, 'ALERT SENSITIVITY', ['Low', 'Medium', 'High', 'Maximum'], _alertSensitivity, (v) => setState(() => _alertSensitivity = v));
                        }),
                      ]),
                      const SizedBox(height: 20),

                      _SettingsSection(title: 'GUARDIAN', items: [
                        _ArrowItem('Guardian', guardianName, onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text('Guardian: $guardianName'),
                            behavior: SnackBarBehavior.floating,
                            duration: const Duration(seconds: 2),
                          ));
                        }),
                        _ArrowItem('Alert guardian for', _alertGuardianFor, onTap: () {
                          _showOptionPicker(context, 'ALERT GUARDIAN FOR', ['All Messages', 'High Risk Only', 'High + Suspicious', 'SOS Only'], _alertGuardianFor, (v) => setState(() => _alertGuardianFor = v));
                        }),
                        _ToggleItem('Share location on SOS', true, onChanged: (v) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Location sharing on SOS ${v ? "enabled" : "disabled"}'), behavior: SnackBarBehavior.floating, duration: const Duration(seconds: 1)));
                        }),
                      ]),
                      const SizedBox(height: 20),

                      _SettingsSection(title: 'NOTIFICATIONS', items: [
                        _ToggleItem('Push notifications', true, onChanged: (v) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Push notifications ${v ? "enabled" : "disabled"}'), behavior: SnackBarBehavior.floating, duration: const Duration(seconds: 1)));
                        }),
                        _ToggleItem('Sound alerts', true, onChanged: (v) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Sound alerts ${v ? "enabled" : "disabled"}'), behavior: SnackBarBehavior.floating, duration: const Duration(seconds: 1)));
                        }),
                        _ToggleItem('Vibration', true, onChanged: (v) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Vibration ${v ? "enabled" : "disabled"}'), behavior: SnackBarBehavior.floating, duration: const Duration(seconds: 1)));
                        }),
                      ]),
                      const SizedBox(height: 20),

                      _SettingsSection(title: 'APPEARANCE', items: [
                        _ArrowItem('Text size', _textSize, onTap: () {
                          _showOptionPicker(context, 'TEXT SIZE', ['Small', 'Medium', 'Large', 'Extra Large'], _textSize, (v) => setState(() => _textSize = v));
                        }),
                        _ToggleItem('High contrast mode', false, onChanged: (v) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('High contrast mode ${v ? "enabled" : "disabled"}'), behavior: SnackBarBehavior.floating, duration: const Duration(seconds: 1)));
                        }),
                      ]),
                      const SizedBox(height: 20),

                      _SettingsSection(title: 'APP', items: [
                        _ArrowItem('Language', 'English', onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => const LanguageScreen()));
                        }),
                        _ArrowItem('Privacy Policy', '', onTap: () => _showPrivacyPolicy(context)),
                        _ArrowItem('App version', 'v1.0.0', onTap: () => _showAppVersion(context)),
                        _SignOutItem(onTap: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              backgroundColor: AppColors.bg4,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              title: Text('SIGN OUT?', style: AppTextStyles.orbitron(16, color: AppColors.red)),
                              content: Text('Are you sure you want to sign out? Your guardian will stop receiving alerts.', style: AppTextStyles.body(14)),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('CANCEL', style: AppTextStyles.mono(12, color: AppColors.textSecondary))),
                                TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text('SIGN OUT', style: AppTextStyles.mono(12, color: AppColors.red))),
                              ],
                            ),
                          );
                          if (confirm == true) {
                            await AuthService().signOut();
                            if (context.mounted) {
                              Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
                            }
                          }
                        }),
                      ]),
                      const SizedBox(height: 30),
                    ]),
                  ),
                ],
              ),
            );
          }
        ),
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> items;
  const _SettingsSection({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.only(bottom: 10, left: 4),
        child: Text(title, style: AppTextStyles.mono(11, color: AppColors.cyan).copyWith(letterSpacing: 2)),
      ),
      CyberCard(
        padding: EdgeInsets.zero,
        child: Column(children: List.generate(items.length, (i) => Column(children: [
          items[i],
          if (i < items.length - 1) const Divider(height: 1, color: AppColors.border, indent: 16, endIndent: 16),
        ]))),
      ),
    ]);
  }
}

class _ToggleItem extends StatelessWidget {
  final String label;
  final bool initial;
  final ValueChanged<bool>? onChanged;
  const _ToggleItem(this.label, this.initial, {this.onChanged});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    child: CyberToggleRow(label: label, initial: initial, onChanged: onChanged),
  );
}

class _ArrowItem extends StatelessWidget {
  final String label, value;
  final VoidCallback? onTap;
  const _ArrowItem(this.label, this.value, {this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(children: [
        Text(label, style: AppTextStyles.body(15)),
        const Spacer(),
        if (value.isNotEmpty) Text(value, style: AppTextStyles.mono(13, color: AppColors.textMuted)),
        const SizedBox(width: 8),
        const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted, size: 20),
      ]),
    ),
  );
}

class _SignOutItem extends StatelessWidget {
  final VoidCallback onTap;
  const _SignOutItem({required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(children: [
        const Icon(Icons.logout_rounded, color: AppColors.red, size: 20),
        const SizedBox(width: 10),
        Text('Sign out', style: AppTextStyles.body(15, color: AppColors.red)),
      ]),
    ),
  );
}

// ── Elder Notifications ───────────────────────────────────────
class ElderNotificationsScreen extends StatelessWidget {
  const ElderNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg2,
      body: SafeArea(
        child: Consumer<NotificationProvider>(
          builder: (context, provider, child) {
            final notifications = provider.notifications;
            
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 16, 20, 16),
                  child: Row(children: [
                    IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.textWhite), onPressed: () => Navigator.pop(context)),
                    Text('NOTIFICATIONS', style: AppTextStyles.orbitron(18, weight: FontWeight.w700)),
                    const Spacer(),
                    GestureDetector(
                      onTap: provider.markAllAsRead,
                      child: Text('Mark all read', style: AppTextStyles.mono(12, color: AppColors.cyan)),
                    ),
                  ]),
                ),
                // Filter chips
                SizedBox(
                  height: 36,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    scrollDirection: Axis.horizontal,
                    children: ['All', 'Alerts', 'Tips', 'System'].map((f) {
                      final active = provider.filter == f;
                      return GestureDetector(
                        onTap: () => provider.setFilter(f),
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: active ? AppColors.cyan : AppColors.bg5,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(f, style: AppTextStyles.orbitron(11, color: active ? AppColors.bg1 : AppColors.textSecondary)),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: notifications.isEmpty 
                    ? Center(child: Text('No notifications in this category', style: AppTextStyles.body(14, color: AppColors.textMuted)))
                    : ListView.separated(
                        itemCount: notifications.length,
                        separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.border),
                        itemBuilder: (_, i) {
                          final n = notifications[i];
                          return GestureDetector(
                            onTap: () => provider.markAsRead(n.id),
                            child: NotificationItem(
                              title: n.title,
                              body: n.body,
                              time: n.time,
                              borderColor: n.color,
                              icon: n.icon,
                              unread: !n.isRead,
                            ),
                          );
                        },
                      ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
