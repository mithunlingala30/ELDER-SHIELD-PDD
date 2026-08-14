import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../services/auth_service.dart';
import '../../services/notification_service.dart';
import '../../services/sms_monitor_service.dart';
import '../auth/role_selection_screen.dart';
import '../shared/extra_screens.dart';

// ── Elder Settings ────────────────────────────────────────────
class ElderSettingsScreen extends StatefulWidget {
  const ElderSettingsScreen({super.key});
  @override
  State<ElderSettingsScreen> createState() => _ElderSettingsScreenState();
}

class _ElderSettingsScreenState extends State<ElderSettingsScreen> {
  bool _isSyncEnabled = false;
  bool _loadingSync = true;

  @override
  void initState() {
    super.initState();
    _loadSyncStatus();
  }

  Future<void> _loadSyncStatus() async {
    if (!mounted) return;
    final enabled = await SmsMonitorService().isSyncEnabled();
    if (mounted) {
      setState(() {
        _isSyncEnabled = enabled;
        _loadingSync = false;
      });
    }
  }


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
              keyboardType: TextInputType.number,
              maxLength: 10,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: 'Phone',
                labelStyle: AppTextStyles.mono(11, color: AppColors.cyan),
                counterText: '',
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


  void _showGuardiansSheet(BuildContext context, String elderId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _GuardiansBottomSheet(elderId: elderId),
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
            String referralCode = "";
            int guardianCount = 0;
            if (snapshot.hasData && snapshot.data!.exists) {
              final uData = snapshot.data!.data() as Map<String, dynamic>?;
              name = uData?['name'] as String? ?? "User";
              phone = uData?['phone'] as String? ?? "+91 00000 00000";
              referralCode = uData?['referralCode'] as String? ?? "";
            }

            // Live count of guardians watching this elder
            return StreamBuilder<QuerySnapshot>(
              stream: user?.uid != null
                ? FirebaseFirestore.instance
                    .collection('users')
                    .where('monitoredElderId', isEqualTo: user!.uid)
                    .snapshots()
                : const Stream.empty(),
              builder: (context, guardianSnap) {
                if (guardianSnap.hasData) {
                  guardianCount = guardianSnap.data!.docs.length;
                }

            return SingleChildScrollView(
              child: Column(
                children: [
                  // ── Premium Profile Banner ─────────────────────────────
                  Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF0F172A), Color(0xFF1E1B4B), Color(0xFF0F172A)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Text('SETTINGS', style: AppTextStyles.orbitron(18, weight: FontWeight.w700)),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppColors.success.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.success.withOpacity(0.35)),
                            ),
                            child: Row(children: [
                              Container(width: 7, height: 7, decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle)),
                              const SizedBox(width: 6),
                              Text('PROTECTED', style: AppTextStyles.mono(9, color: AppColors.success, weight: FontWeight.bold)),
                            ]),
                          ),
                        ]),
                        const SizedBox(height: 24),
                        GestureDetector(
                          onTap: () => _showEditProfileDialog(context, name, phone),
                          child: Row(children: [
                            // Glowing avatar
                            Stack(children: [
                              Container(
                                width: 72, height: 72,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  boxShadow: [BoxShadow(color: AppColors.cyan.withOpacity(0.35), blurRadius: 20, spreadRadius: 2)],
                                ),
                              ),
                              Container(
                                width: 72, height: 72,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    colors: [AppColors.primary.withOpacity(0.4), AppColors.secondary.withOpacity(0.3)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  border: Border.all(color: AppColors.cyan, width: 2),
                                ),
                                child: Center(
                                  child: Text(
                                    name.isNotEmpty ? name[0].toUpperCase() : 'U',
                                    style: AppTextStyles.orbitron(28, color: AppColors.textWhite, weight: FontWeight.w800),
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 0, right: 0,
                                child: Container(
                                  width: 22, height: 22,
                                  decoration: BoxDecoration(
                                    color: AppColors.bg2,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: AppColors.cyan.withOpacity(0.5), width: 1.5),
                                  ),
                                  child: const Icon(Icons.edit_rounded, size: 12, color: AppColors.cyan),
                                ),
                              ),
                            ]),
                            const SizedBox(width: 18),
                            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(name, style: AppTextStyles.heading(20)),
                              const SizedBox(height: 3),
                              Row(children: [
                                const Icon(Icons.phone_rounded, size: 13, color: AppColors.textSecondary),
                                const SizedBox(width: 5),
                                Text(phone, style: AppTextStyles.mono(13, color: AppColors.cyan)),
                              ]),
                              const SizedBox(height: 8),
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
                                  child: Row(children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: AppColors.amber.withOpacity(0.12),
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(color: AppColors.amber.withOpacity(0.35)),
                                      ),
                                      child: Text('REF: $referralCode', style: AppTextStyles.mono(9, color: AppColors.amber, weight: FontWeight.bold)),
                                    ),
                                    const SizedBox(width: 6),
                                    Icon(Icons.copy_rounded, size: 13, color: AppColors.amber.withOpacity(0.7)),
                                  ]),
                                ),
                            ])),
                          ]),
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                      // ── Security Overview Card ──────────────────────────
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [AppColors.primary.withOpacity(0.12), AppColors.bg3],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.primary.withOpacity(0.25), width: 1.2),
                          boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.08), blurRadius: 20)],
                        ),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            const Icon(Icons.security_rounded, color: AppColors.primary, size: 18),
                            const SizedBox(width: 8),
                            Text('SECURITY OVERVIEW', style: AppTextStyles.orbitron(12, color: AppColors.primary, weight: FontWeight.w700)),
                          ]),
                          const SizedBox(height: 16),
                          Row(children: [
                            _SecurityStat(
                              icon: Icons.shield_rounded,
                              label: 'Status',
                              value: 'Active',
                              color: AppColors.success,
                            ),
                            const SizedBox(width: 12),
                            _SecurityStat(
                              icon: Icons.supervisor_account_rounded,
                              label: 'Guardians',
                              value: guardianCount == 0 ? 'None' : '$guardianCount',
                              color: guardianCount == 0 ? AppColors.warning : AppColors.cyan,
                            ),
                            const SizedBox(width: 12),
                            _SecurityStat(
                              icon: Icons.verified_user_rounded,
                              label: 'Protection',
                              value: '24/7',
                              color: AppColors.primary,
                            ),
                          ]),
                        ]),
                      ),
                      const SizedBox(height: 24),

                      // ── SMS Monitoring & Sync Section ───────────────────
                      _SectionHeader(title: 'SMS MONITORING & SYNC', icon: Icons.sync_rounded, color: AppColors.primary),
                      const SizedBox(height: 10),
                      _StyledCard(children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: (_isSyncEnabled ? AppColors.success : AppColors.amber).withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  _isSyncEnabled ? Icons.sync_rounded : Icons.sync_disabled_rounded,
                                  color: _isSyncEnabled ? AppColors.success : AppColors.amber,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Sync SMS with Guardian', style: AppTextStyles.body(15, weight: FontWeight.w600)),
                                    const SizedBox(height: 3),
                                    Text(
                                      kIsWeb
                                          ? 'Web Mode: Reads alerts directly from vault'
                                          : (_isSyncEnabled
                                              ? 'Active: Threat alerts are shared with guardians'
                                              : 'Paused: SMS messages are not being synced'),
                                      style: AppTextStyles.mono(11, color: _isSyncEnabled ? AppColors.success : AppColors.textMuted),
                                    ),
                                  ],
                                ),
                              ),
                              if (!kIsWeb)
                                Switch(
                                  value: _isSyncEnabled,
                                  activeColor: AppColors.primary,
                                  activeTrackColor: AppColors.primary.withOpacity(0.4),
                                  inactiveThumbColor: AppColors.textMuted,
                                  inactiveTrackColor: AppColors.bg5,
                                  onChanged: (val) async {
                                    if (val) {
                                      final notifProvider = Provider.of<NotificationProvider>(context, listen: false);
                                      final success = await SmsMonitorService().requestAndEnable(notifProvider);
                                      if (success) {
                                        setState(() => _isSyncEnabled = true);
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(
                                              content: Text('SMS sync enabled! Your messages are now protected and synced.'),
                                              backgroundColor: AppColors.success,
                                              behavior: SnackBarBehavior.floating,
                                            ),
                                          );
                                        }
                                      } else {
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(
                                              content: Text('SMS permission is required to enable syncing.'),
                                              backgroundColor: AppColors.error,
                                              behavior: SnackBarBehavior.floating,
                                            ),
                                          );
                                        }
                                      }
                                    } else {
                                      await SmsMonitorService().disableSync();
                                      setState(() => _isSyncEnabled = false);
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('SMS syncing stopped. Guardians will not receive new alerts.'),
                                            backgroundColor: AppColors.amber,
                                            behavior: SnackBarBehavior.floating,
                                          ),
                                        );
                                      }
                                    }
                                  },
                                ),
                            ],
                          ),
                        ),
                        if (!kIsWeb) ...[
                          const Divider(height: 1, color: AppColors.border, indent: 56, endIndent: 16),
                          if (_isSyncEnabled)
                            _IconArrowItem(
                              icon: Icons.pause_circle_outline_rounded,
                              iconColor: AppColors.amber,
                              label: 'Stop Syncing Messages',
                              subtitle: 'Pause live SMS forwarding to guardians',
                              value: 'STOP',
                              valueColor: AppColors.amber,
                              onTap: () async {
                                await SmsMonitorService().disableSync();
                                setState(() => _isSyncEnabled = false);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('SMS syncing stopped.'),
                                      backgroundColor: AppColors.amber,
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                }
                              },
                            )
                          else
                            _IconArrowItem(
                              icon: Icons.cloud_upload_rounded,
                              iconColor: AppColors.success,
                              label: 'Allow Access & Sync All SMS',
                              subtitle: 'Scan & upload device SMS to guardian vault',
                              value: 'SYNC NOW',
                              valueColor: AppColors.success,
                              onTap: () async {
                                final notifProvider = Provider.of<NotificationProvider>(context, listen: false);
                                final success = await SmsMonitorService().requestAndEnable(notifProvider);
                                if (success) {
                                  setState(() => _isSyncEnabled = true);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('All device SMS synced to guardian vault!'),
                                        backgroundColor: AppColors.success,
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  }
                                } else {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('SMS permission is required to sync messages.'),
                                        backgroundColor: AppColors.error,
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  }
                                }
                              },
                            ),
                        ],
                      ]),
                      const SizedBox(height: 24),

                      // ── Guardian Section ────────────────────────────────
                      _SectionHeader(title: 'GUARDIAN', icon: Icons.supervisor_account_rounded, color: AppColors.cyan),
                      const SizedBox(height: 10),
                      _StyledCard(children: [
                        _IconArrowItem(
                          icon: Icons.verified_user_rounded,
                          iconColor: AppColors.cyan,
                          label: 'My Guardians',
                          subtitle: 'People watching over you',
                          value: guardianCount == 0 ? 'None linked' : '$guardianCount linked',
                          valueColor: guardianCount == 0 ? AppColors.warning : AppColors.success,
                          onTap: () => _showGuardiansSheet(context, user!.uid),
                        ),
                      ]),
                      const SizedBox(height: 24),

                      // ── App Section ─────────────────────────────────────
                      _SectionHeader(title: 'APP', icon: Icons.apps_rounded, color: AppColors.primary),
                      const SizedBox(height: 10),
                      _StyledCard(children: [
                        _IconArrowItem(
                          icon: Icons.lock_outline_rounded,
                          iconColor: AppColors.primary,
                          label: 'Privacy Policy',
                          subtitle: 'How we protect your data',
                          value: '',
                          valueColor: AppColors.textMuted,
                          onTap: () => _showPrivacyPolicy(context),
                        ),
                        const Divider(height: 1, color: AppColors.border, indent: 56, endIndent: 16),
                        _IconArrowItem(
                          icon: Icons.info_outline_rounded,
                          iconColor: AppColors.secondary,
                          label: 'App Version',
                          subtitle: 'ElderShield v1.0.0',
                          value: 'v1.0.0',
                          valueColor: AppColors.textMuted,
                          onTap: () => _showAppVersion(context),
                        ),
                      ]),
                      const SizedBox(height: 24),

                      // ── Sign Out ─────────────────────────────────────────
                      GestureDetector(
                        onTap: () async {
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
                              Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                                MaterialPageRoute(builder: (_) => const LoginScreen()),
                                (_) => false,
                              );
                            }
                          }
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                          decoration: BoxDecoration(
                            color: AppColors.red.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.red.withOpacity(0.3), width: 1.2),
                          ),
                          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                            const Icon(Icons.logout_rounded, color: AppColors.red, size: 20),
                            const SizedBox(width: 10),
                            Text('SIGN OUT', style: AppTextStyles.orbitron(13, color: AppColors.red, weight: FontWeight.w700)),
                          ]),
                        ),
                      ),
                      const SizedBox(height: 32),
                    ]),
                  ),
                ],
              ),
            );
              }, // end inner StreamBuilder builder
            ); // end StreamBuilder<QuerySnapshot>
          }, // end outer StreamBuilder builder
        ),
      ),
    );
  }
}

// ── Settings helper widgets ──────────────────────────────────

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
  final String? subtitle;
  final VoidCallback? onTap;
  const _ArrowItem(this.label, this.value, {this.onTap, this.subtitle});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTextStyles.body(15)),
              if (subtitle != null && subtitle!.isNotEmpty)
                Text(subtitle!, style: AppTextStyles.mono(11, color: AppColors.textMuted)),
            ],
          ),
        ),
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

// ── Section header with accent icon bar ──────────────────────
class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  const _SectionHeader({required this.title, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) => Row(children: [
    Container(width: 3, height: 18, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
    const SizedBox(width: 8),
    Icon(icon, color: color, size: 15),
    const SizedBox(width: 6),
    Text(title, style: AppTextStyles.mono(11, color: color, weight: FontWeight.bold).copyWith(letterSpacing: 2)),
  ]);
}

// ── Styled card container ─────────────────────────────────────
class _StyledCard extends StatelessWidget {
  final List<Widget> children;
  const _StyledCard({required this.children});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: AppColors.bg3,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(children: children),
  );
}

// ── Icon + Arrow row ──────────────────────────────────────────
class _IconArrowItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String subtitle;
  final String value;
  final Color valueColor;
  final VoidCallback? onTap;
  const _IconArrowItem({
    required this.icon, required this.iconColor,
    required this.label, required this.subtitle,
    required this.value, required this.valueColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(children: [
        Container(
          width: 38, height: 38,
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: iconColor.withOpacity(0.25)),
          ),
          child: Icon(icon, color: iconColor, size: 18),
        ),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: AppTextStyles.body(15)),
          if (subtitle.isNotEmpty) Text(subtitle, style: AppTextStyles.mono(11, color: AppColors.textMuted)),
        ])),
        if (value.isNotEmpty) ...[  
          Text(value, style: AppTextStyles.mono(12, color: valueColor)),
          const SizedBox(width: 6),
        ],
        Icon(Icons.chevron_right_rounded, color: AppColors.textMuted.withOpacity(0.6), size: 20),
      ]),
    ),
  );
}

// ── Security stat tile ────────────────────────────────────────
class _SecurityStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _SecurityStat({required this.icon, required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 6),
        Text(value, style: AppTextStyles.orbitron(13, color: Colors.white, weight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text(label, style: AppTextStyles.body(10, color: color)),
      ]),
    ),
  );
}


// ── Guardians Bottom Sheet ────────────────────────────────────
class _GuardiansBottomSheet extends StatelessWidget {
  final String elderId;
  const _GuardiansBottomSheet({required this.elderId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .where('monitoredElderId', isEqualTo: elderId)
          .snapshots(),
      builder: (context, snapshot) {
        final guardians = snapshot.data?.docs ?? [];
        final isLoading = snapshot.connectionState == ConnectionState.waiting;

        return DraggableScrollableSheet(
          initialChildSize: guardians.isEmpty ? 0.48 : (guardians.length <= 2 ? 0.55 : 0.75),
          minChildSize: 0.35,
          maxChildSize: 0.92,
          expand: false,
          builder: (_, scrollCtrl) => Container(
            decoration: const BoxDecoration(
              color: AppColors.bg3,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              children: [
                // ── Handle bar ──
                Padding(
                  padding: const EdgeInsets.only(top: 12, bottom: 4),
                  child: Center(
                    child: Container(
                      width: 40, height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.textMuted,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),

                // ── Header ──
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.cyan.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.cyan.withOpacity(0.3)),
                        ),
                        child: const Icon(Icons.shield_rounded, color: AppColors.cyan, size: 22),
                      ),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('MY GUARDIANS', style: AppTextStyles.orbitron(16, color: AppColors.cyan)),
                          Text(
                            isLoading
                              ? 'Loading...'
                              : guardians.isEmpty
                                ? 'No guardians linked yet'
                                : '${guardians.length} guardian${guardians.length == 1 ? '' : 's'} watching over you',
                            style: AppTextStyles.mono(11, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                      const Spacer(),
                      // Live indicator dot
                      if (!isLoading && guardians.isNotEmpty)
                        Row(
                          children: [
                            Container(
                              width: 8, height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.success,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text('LIVE', style: AppTextStyles.mono(9, color: AppColors.success, weight: FontWeight.bold)),
                          ],
                        ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: AppColors.border),

                // ── Content ──
                Expanded(
                  child: isLoading
                    ? const Center(child: CircularProgressIndicator(color: AppColors.cyan, strokeWidth: 2))
                    : guardians.isEmpty
                      ? _EmptyGuardians(scrollCtrl: scrollCtrl)
                      : ListView.separated(
                          controller: scrollCtrl,
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                          itemCount: guardians.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: (_, i) {
                            final guardianDoc = guardians[i];
                            final guardianUid = guardianDoc.id;
                            final data = guardianDoc.data() as Map<String, dynamic>;
                            final gName = data['name'] as String? ?? 'Guardian';
                            final gPhone = data['phone'] as String? ?? '';
                            final gEmail = data['email'] as String? ?? '';
                            final initial = gName.isNotEmpty ? gName[0].toUpperCase() : 'G';

                            // Color cycling
                            final colors = [AppColors.cyan, AppColors.purple, AppColors.amber, AppColors.primary];
                            final color = colors[i % colors.length];

                            return Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.bg4,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: color.withOpacity(0.3)),
                                boxShadow: [
                                  BoxShadow(
                                    color: color.withOpacity(0.05),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  // ── Avatar with online dot ──
                                  Stack(
                                    children: [
                                      Container(
                                        width: 54, height: 54,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [color, color.withOpacity(0.5)],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          ),
                                          borderRadius: BorderRadius.circular(16),
                                          border: Border.all(color: color, width: 1.5),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          initial,
                                          style: AppTextStyles.orbitron(22, color: Colors.white),
                                        ),
                                      ),
                                      Positioned(
                                        right: 0, bottom: 0,
                                        child: Container(
                                          width: 14, height: 14,
                                          decoration: BoxDecoration(
                                            color: AppColors.success,
                                            shape: BoxShape.circle,
                                            border: Border.all(color: AppColors.bg4, width: 2),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(width: 14),

                                  // ── Name + details ──
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Flexible(
                                              child: Text(
                                                gName,
                                                style: AppTextStyles.orbitron(14, color: AppColors.textWhite),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: color.withOpacity(0.12),
                                                borderRadius: BorderRadius.circular(4),
                                                border: Border.all(color: color.withOpacity(0.35)),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(Icons.verified_rounded, size: 10, color: color),
                                                  const SizedBox(width: 3),
                                                  Text('ACTIVE', style: AppTextStyles.mono(8, color: color, weight: FontWeight.bold)),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 5),
                                        if (gPhone.isNotEmpty)
                                          Row(
                                            children: [
                                              Icon(Icons.phone_rounded, size: 12, color: AppColors.textMuted),
                                              const SizedBox(width: 5),
                                              Text(gPhone, style: AppTextStyles.mono(12, color: AppColors.textSecondary)),
                                            ],
                                          ),
                                        if (gEmail.isNotEmpty) ...[
                                          const SizedBox(height: 3),
                                          Row(
                                            children: [
                                              Icon(Icons.email_rounded, size: 12, color: AppColors.textMuted),
                                              const SizedBox(width: 5),
                                              Flexible(
                                                child: Text(
                                                  gEmail,
                                                  style: AppTextStyles.mono(11, color: AppColors.textMuted),
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                        const SizedBox(height: 6),
                                        Text(
                                          'Monitoring your activity',
                                          style: AppTextStyles.mono(10, color: color.withOpacity(0.7)),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // ── Actions: Shield & Unlink ──
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: color.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: Icon(Icons.shield_rounded, color: color, size: 18),
                                      ),
                                      const SizedBox(height: 8),
                                      InkWell(
                                        onTap: () => _confirmUnlink(context, elderId, guardianUid, gName),
                                        borderRadius: BorderRadius.circular(8),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: AppColors.error.withOpacity(0.12),
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(color: AppColors.error.withOpacity(0.4)),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(Icons.link_off_rounded, size: 12, color: AppColors.error),
                                              const SizedBox(width: 4),
                                              Text(
                                                'UNLINK',
                                                style: AppTextStyles.mono(10, color: AppColors.error, weight: FontWeight.bold),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmUnlink(
    BuildContext context,
    String elderId,
    String guardianUid,
    String guardianName,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bg3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: AppColors.error.withOpacity(0.4)),
        ),
        title: Row(
          children: [
            const Icon(Icons.link_off_rounded, color: AppColors.error, size: 22),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                'UNLINK GUARDIAN',
                style: AppTextStyles.orbitron(15, color: AppColors.error, weight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Text(
          'Are you sure you want to unlink $guardianName?\n\nThey will immediately lose access and will NOT be able to view your messages, alerts, or activity logs.',
          style: AppTextStyles.body(13, color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('CANCEL', style: AppTextStyles.mono(12, color: AppColors.textMuted)),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            icon: const Icon(Icons.link_off_rounded, size: 14, color: Colors.white),
            label: Text('UNLINK', style: AppTextStyles.orbitron(12, color: Colors.white, weight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await AuthService().unlinkGuardian(elderUid: elderId, guardianUid: guardianUid);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: AppColors.bg2,
              behavior: SnackBarBehavior.floating,
              content: Row(
                children: [
                  const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Unlinked $guardianName. They can no longer see your messages.',
                      style: AppTextStyles.body(12, color: AppColors.textWhite),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: AppColors.error,
              content: Text('Failed to unlink guardian: $e'),
            ),
          );
        }
      }
    }
  }
}



class _EmptyGuardians extends StatelessWidget {
  final ScrollController? scrollCtrl;
  const _EmptyGuardians({this.scrollCtrl});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: scrollCtrl,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64, height: 64,
              decoration: BoxDecoration(
                color: AppColors.bg5,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(Icons.person_add_rounded, color: AppColors.textMuted, size: 30),
            ),
            const SizedBox(height: 14),
            Text('No guardians yet', style: AppTextStyles.orbitron(15, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Text(
              'Share your referral code with a family member or caregiver so they can sign up and monitor your safety.',
              style: AppTextStyles.body(13, color: AppColors.textMuted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Elder Notifications ───────────────────────────────────────
class ElderNotificationsScreen extends StatelessWidget {
  const ElderNotificationsScreen({super.key});

  String _formatTime(dynamic timestamp) {
    if (timestamp == null) return 'Just now';
    DateTime dt;
    if (timestamp is Timestamp) {
      dt = timestamp.toDate();
    } else if (timestamp is DateTime) {
      dt = timestamp;
    } else {
      return 'Recently';
    }
    final diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} hr ago';
    return '${diff.inDays} days ago';
  }

  NotificationModel _mapDocToNotification(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final type = data['type'] as String? ?? '';
    final sender = data['sender'] as String? ?? '';
    final body = data['body'] as String? ?? '';
    final riskLevel = data['riskLevel'] as String? ?? '';
    final status = data['status'] as String? ?? 'UNREAD';
    final isRead = status == 'READ' || status == 'SAFE';
    final timeStr = _formatTime(data['timestamp']);

    String title;
    NotificationCategory cat;

    if (type == 'SOS' || sender == 'EMERGENCY SYSTEM') {
      title = 'EMERGENCY SOS ACTIVATED';
      cat = NotificationCategory.alert;
    } else if (type == 'LINK' || sender == 'URL Scanner') {
      title = 'DANGEROUS LINK BLOCKED';
      cat = NotificationCategory.alert;
    } else if (type == 'SMS') {
      if (riskLevel == 'HIGH') {
        title = 'HIGH-RISK SMS BLOCKED';
      } else if (riskLevel == 'SUSPICIOUS') {
        title = 'SUSPICIOUS LINK DETECTED';
      } else {
        title = 'SAFE MESSAGE PROCESSED';
      }
      cat = (riskLevel == 'HIGH' || riskLevel == 'SUSPICIOUS')
          ? NotificationCategory.alert
          : NotificationCategory.system;
    } else if (type == 'GUARDIAN') {
      title = 'GUARDIAN ALERT SENT';
      cat = NotificationCategory.system;
    } else {
      title = data['title'] as String? ?? 'SYSTEM NOTIFICATION';
      cat = NotificationCategory.system;
    }

    return NotificationModel(
      id: doc.id,
      title: title,
      body: body,
      time: timeStr,
      category: cat,
      isRead: isRead,
    );
  }

  Future<void> _markAllFirestoreRead(String userId) async {
    try {
      final db = FirebaseFirestore.instance;
      final snap = await db
          .collection('users')
          .doc(userId)
          .collection('alerts')
          .where('status', isEqualTo: 'UNREAD')
          .get();
      final batch = db.batch();
      for (final doc in snap.docs) {
        batch.update(doc.reference, {'status': 'READ'});
      }
      await batch.commit();
    } catch (_) {}
  }

  Future<void> _markFirestoreDocRead(String userId, String docId) async {
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('alerts')
          .doc(docId)
          .update({'status': 'READ'});
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;

    return Scaffold(
      backgroundColor: AppColors.bg2,
      body: SafeArea(
        child: Consumer<NotificationProvider>(
          builder: (context, provider, child) {
            return StreamBuilder<QuerySnapshot>(
              stream: user?.uid != null
                  ? FirebaseFirestore.instance
                      .collection('users')
                      .doc(user!.uid)
                      .collection('alerts')
                      .orderBy('timestamp', descending: true)
                      .snapshots()
                  : const Stream.empty(),
              builder: (context, snap) {
                final firestoreDocs = snap.data?.docs ?? [];
                final firestoreList = firestoreDocs.map(_mapDocToNotification).toList();

                // Local notifications (like tips/lessons)
                final localList = provider.notifications;

                // Merge lists: Firestore real-time alerts first, then local tips
                final combined = <NotificationModel>[...firestoreList];
                for (final loc in localList) {
                  if (!combined.any((item) => item.id == loc.id || item.body == loc.body)) {
                    combined.add(loc);
                  }
                }

                // Filter by active category chip
                final filtered = combined.where((n) {
                  if (provider.filter == 'All') return true;
                  final cat = provider.filter == 'Alerts'
                      ? NotificationCategory.alert
                      : (provider.filter == 'Tips'
                          ? NotificationCategory.tip
                          : NotificationCategory.system);
                  return n.category == cat;
                }).toList();

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 16, 20, 16),
                      child: Row(children: [
                        IconButton(
                            icon: const Icon(Icons.arrow_back, color: AppColors.textWhite),
                            onPressed: () => Navigator.pop(context)),
                        Text('NOTIFICATIONS', style: AppTextStyles.orbitron(18, weight: FontWeight.w700)),
                        const Spacer(),
                        GestureDetector(
                          onTap: () {
                            provider.markAllAsRead();
                            if (user != null) _markAllFirestoreRead(user.uid);
                          },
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
                              child: Text(f,
                                  style: AppTextStyles.orbitron(11,
                                      color: active ? AppColors.bg1 : AppColors.textSecondary)),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: filtered.isEmpty
                          ? Center(
                              child: Text('No notifications in this category',
                                  style: AppTextStyles.body(14, color: AppColors.textMuted)))
                          : ListView.separated(
                              itemCount: filtered.length,
                              separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.border),
                              itemBuilder: (_, i) {
                                final n = filtered[i];
                                return GestureDetector(
                                  onTap: () {
                                    provider.markAsRead(n.id);
                                    if (user != null) _markFirestoreDocRead(user.uid, n.id);
                                  },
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
            );
          },
        ),
      ),
    );
  }
}
