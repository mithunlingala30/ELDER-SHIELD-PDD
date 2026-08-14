import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../services/auth_service.dart';
import '../auth/role_selection_screen.dart';

class GuardianProfileScreen extends StatefulWidget {
  const GuardianProfileScreen({super.key});

  @override
  State<GuardianProfileScreen> createState() => _GuardianProfileScreenState();
}

class _GuardianProfileScreenState extends State<GuardianProfileScreen> {
  final _codeController = TextEditingController();
  bool _linking = false;
  bool _unlinking = false;
  bool _showLinkForm = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _linkElder() async {
    final code = _codeController.text.trim().toUpperCase();
    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Please enter the elder\'s referral code',
            style: AppTextStyles.body(14, color: AppColors.textWhite)),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
      return;
    }
    setState(() => _linking = true);
    try {
      await AuthService().linkElder(code);
      if (mounted) {
        setState(() {
          _showLinkForm = false;
          _codeController.clear();
        });
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Row(children: [
            const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text('Elder linked successfully!',
                  style: AppTextStyles.body(14, color: AppColors.textWhite)),
            ),
          ]),
          backgroundColor: AppColors.bg2,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(e.toString(),
              style: AppTextStyles.body(14, color: AppColors.textWhite)),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ));
      }
    } finally {
      if (mounted) setState(() => _linking = false);
    }
  }

  Future<void> _unlinkElder(String elderUid, String guardianUid) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bg3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: AppColors.error.withOpacity(0.4)),
        ),
        title: Row(children: [
          const Icon(Icons.link_off_rounded, color: AppColors.error, size: 22),
          const SizedBox(width: 10),
          Flexible(
            child: Text('UNLINK ELDER',
                style: AppTextStyles.orbitron(15, color: AppColors.error, weight: FontWeight.bold)),
          ),
        ]),
        content: Text(
          'Are you sure you want to unlink this elder?\n\nYou will lose access to their messages and alerts.',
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
            label: Text('UNLINK',
                style: AppTextStyles.orbitron(12, color: Colors.white, weight: FontWeight.bold)),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    setState(() => _unlinking = true);
    try {
      await AuthService().unlinkGuardian(elderUid: elderUid, guardianUid: guardianUid);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Row(children: [
            const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text('Unlinked successfully.',
                  style: AppTextStyles.body(14, color: AppColors.textWhite)),
            ),
          ]),
          backgroundColor: AppColors.bg2,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Failed to unlink: $e',
              style: AppTextStyles.body(14, color: AppColors.textWhite)),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ));
      }
    } finally {
      if (mounted) setState(() => _unlinking = false);
    }
  }

  String _formatDate(DateTime dt) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${months[dt.month - 1]} ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;

    return Scaffold(
      backgroundColor: AppColors.bg2,
      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(user?.uid)
              .snapshots(),
          builder: (context, snapshot) {
            final data = snapshot.data?.data() as Map<String, dynamic>?;
            final name = data?['name'] as String? ?? 'Guardian';
            final email = data?['email'] as String? ?? (user?.email ?? '');
            final phone = data?['phone'] as String? ?? '';
            final createdAt = data?['createdAt'] as Timestamp?;
            final memberSince =
                createdAt != null ? _formatDate(createdAt.toDate()) : 'Recently joined';
            final initial = name.isNotEmpty ? name[0].toUpperCase() : 'G';

            final linkedElderId = data?['monitoredElderId'] as String?;
            final linkedElderName = data?['monitoredElderName'] as String?;
            final linkedElderPhone = data?['monitoredElderPhone'] as String?;
            final hasElder = linkedElderId != null && linkedElderId.isNotEmpty;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: AppColors.textWhite),
                      onPressed: () {
                        if (Navigator.canPop(context)) Navigator.pop(context);
                      },
                    ),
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
                            BoxShadow(color: AppColors.purple.withOpacity(0.3), blurRadius: 20),
                          ],
                        ),
                        child: Center(
                          child: Text(initial,
                              style: AppTextStyles.orbitron(28, color: AppColors.purple)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(name.toUpperCase(),
                          style: AppTextStyles.orbitron(20, weight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      if (email.isNotEmpty)
                        Text(email, style: AppTextStyles.mono(13, color: AppColors.cyan)),
                      if (phone.isNotEmpty)
                        Text(phone, style: AppTextStyles.mono(12, color: AppColors.textMuted)),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.purple.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.purple.withOpacity(0.4)),
                        ),
                        child: Text('GUARDIAN',
                            style: AppTextStyles.orbitron(11, color: AppColors.purple)),
                      ),
                      const SizedBox(height: 4),
                      Text('Member since $memberSince',
                          style: AppTextStyles.mono(11, color: AppColors.textMuted)),
                    ]),
                  ),
                  const SizedBox(height: 20),

                  // Linked Elder section
                  Text('MONITORED ELDER',
                      style: AppTextStyles.orbitron(12, color: AppColors.cyan)),
                  const SizedBox(height: 10),

                  if (hasElder) ...[
                    // Linked elder card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.bg4,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.success.withOpacity(0.35)),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.success.withOpacity(0.05),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [AppColors.success, AppColors.success.withOpacity(0.5)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.success, width: 1.5),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            (linkedElderName?.isNotEmpty == true)
                                ? linkedElderName![0].toUpperCase()
                                : 'E',
                            style: AppTextStyles.orbitron(20, color: Colors.white),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(children: [
                              Flexible(
                                child: Text(
                                  linkedElderName ?? 'Elder',
                                  style: AppTextStyles.orbitron(14, color: AppColors.textWhite),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.success.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(color: AppColors.success.withOpacity(0.35)),
                                ),
                                child: Row(mainAxisSize: MainAxisSize.min, children: [
                                  Container(
                                    width: 6, height: 6,
                                    decoration: const BoxDecoration(
                                      color: AppColors.success, shape: BoxShape.circle),
                                  ),
                                  const SizedBox(width: 4),
                                  Text('ACTIVE',
                                      style: AppTextStyles.mono(8,
                                          color: AppColors.success, weight: FontWeight.bold)),
                                ]),
                              ),
                            ]),
                            if (linkedElderPhone != null && linkedElderPhone.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Row(children: [
                                  const Icon(Icons.phone_rounded,
                                      size: 11, color: AppColors.textMuted),
                                  const SizedBox(width: 4),
                                  Text(linkedElderPhone,
                                      style: AppTextStyles.mono(11,
                                          color: AppColors.textSecondary)),
                                ]),
                              ),
                            const SizedBox(height: 4),
                            Text('Monitoring their activity',
                                style: AppTextStyles.mono(10,
                                    color: AppColors.success.withOpacity(0.7))),
                          ]),
                        ),
                        const SizedBox(width: 8),
                        _unlinking
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                    color: AppColors.error, strokeWidth: 2))
                            : InkWell(
                                onTap: () => _unlinkElder(linkedElderId!, user!.uid),
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: AppColors.error.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                        color: AppColors.error.withOpacity(0.4)),
                                  ),
                                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                                    const Icon(Icons.link_off_rounded,
                                        size: 12, color: AppColors.error),
                                    const SizedBox(width: 4),
                                    Text('UNLINK',
                                        style: AppTextStyles.mono(10,
                                            color: AppColors.error, weight: FontWeight.bold)),
                                  ]),
                                ),
                              ),
                      ]),
                    ),
                    const SizedBox(height: 12),
                    // Link different elder toggle
                    GestureDetector(
                      onTap: () => setState(() => _showLinkForm = !_showLinkForm),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: AppColors.bg4,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _showLinkForm
                                ? AppColors.cyan.withOpacity(0.5)
                                : AppColors.border,
                          ),
                        ),
                        child: Row(children: [
                          const Icon(Icons.swap_horiz_rounded,
                              color: AppColors.cyan, size: 18),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text('Link a different elder',
                                style: AppTextStyles.body(14,
                                    color: AppColors.textSecondary)),
                          ),
                          Icon(
                            _showLinkForm
                                ? Icons.keyboard_arrow_up_rounded
                                : Icons.keyboard_arrow_down_rounded,
                            color: AppColors.textMuted, size: 18,
                          ),
                        ]),
                      ),
                    ),
                  ] else ...[
                    // No elder linked
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.bg4,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.textMuted.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.link_off_rounded,
                              color: AppColors.textMuted, size: 22),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('No elder linked',
                                  style: AppTextStyles.orbitron(13,
                                      color: AppColors.textWhite)),
                              const SizedBox(height: 2),
                              Text('Enter a referral code below to start monitoring.',
                                  style: AppTextStyles.mono(11,
                                      color: AppColors.textMuted)),
                            ],
                          ),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: () => setState(() => _showLinkForm = !_showLinkForm),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: AppColors.cyan.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _showLinkForm
                                ? AppColors.cyan
                                : AppColors.cyan.withOpacity(0.3),
                          ),
                        ),
                        child: Row(children: [
                          const Icon(Icons.add_link_rounded,
                              color: AppColors.cyan, size: 20),
                          const SizedBox(width: 10),
                          Text('Link an Elder',
                              style: AppTextStyles.orbitron(13, color: AppColors.cyan)),
                          const Spacer(),
                          Icon(
                            _showLinkForm
                                ? Icons.keyboard_arrow_up_rounded
                                : Icons.keyboard_arrow_down_rounded,
                            color: AppColors.cyan, size: 18,
                          ),
                        ]),
                      ),
                    ),
                  ],

                  // Expandable link form
                  if (_showLinkForm) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.bg3,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.cyan.withOpacity(0.25)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            const Icon(Icons.qr_code_scanner_rounded,
                                color: AppColors.cyan, size: 18),
                            const SizedBox(width: 8),
                            Text('ENTER ELDER REFERRAL CODE',
                                style: AppTextStyles.orbitron(12, color: AppColors.cyan)),
                          ]),
                          const SizedBox(height: 8),
                          Text(
                            'Ask your elder to share their code from Settings → My Account.',
                            style: AppTextStyles.body(12, color: AppColors.textMuted),
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            controller: _codeController,
                            textCapitalization: TextCapitalization.characters,
                            style: AppTextStyles.orbitron(16, color: AppColors.cyan),
                            decoration: InputDecoration(
                              hintText: 'ESXXXXXX',
                              hintStyle:
                                  AppTextStyles.orbitron(16, color: AppColors.textMuted),
                              filled: true,
                              fillColor: AppColors.bg4,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: AppColors.border),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: AppColors.border),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                    color: AppColors.cyan, width: 1.5),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 14),
                              prefixIcon: const Icon(Icons.vpn_key_rounded,
                                  color: AppColors.cyan, size: 18),
                            ),
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            child: _linking
                                ? const Center(
                                    child: CircularProgressIndicator(
                                        color: AppColors.cyan, strokeWidth: 2))
                                : ElevatedButton.icon(
                                    onPressed: _linkElder,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.cyan,
                                      foregroundColor: AppColors.bg1,
                                      padding: const EdgeInsets.symmetric(vertical: 14),
                                      shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12)),
                                    ),
                                    icon: const Icon(Icons.link_rounded, size: 18),
                                    label: Text('LINK ELDER',
                                        style: AppTextStyles.orbitron(13,
                                            weight: FontWeight.bold)),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),

                  // Action menu
                  CyberCard(
                    padding: EdgeInsets.zero,
                    child: Column(children: [
                      _ActionRow(Icons.edit_rounded, 'Edit profile'),
                      const Divider(height: 1, color: AppColors.border),
                      _ActionRow(Icons.lock_outline_rounded, 'Change password'),
                      const Divider(height: 1, color: AppColors.border),
                      _ActionRow(
                          Icons.notifications_outlined, 'Notification preferences'),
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
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16)),
                              title: Text('SIGN OUT?',
                                  style: AppTextStyles.orbitron(16,
                                      color: AppColors.red)),
                              content: Text('Are you sure you want to sign out?',
                                  style: AppTextStyles.body(14)),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: Text('CANCEL',
                                      style: AppTextStyles.mono(12,
                                          color: AppColors.textSecondary)),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: Text('SIGN OUT',
                                      style: AppTextStyles.mono(12,
                                          color: AppColors.red)),
                                ),
                              ],
                            ),
                          );
                          if (confirm == true) {
                            await AuthService().signOut();
                            if (context.mounted) {
                              Navigator.of(context, rootNavigator: true)
                                  .pushAndRemoveUntil(
                                MaterialPageRoute(
                                    builder: (_) => const LoginScreen()),
                                (_) => false,
                              );
                            }
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          child: Row(children: [
                            const Icon(Icons.logout_rounded,
                                color: AppColors.red, size: 20),
                            const SizedBox(width: 12),
                            Text('Sign out',
                                style:
                                    AppTextStyles.body(15, color: AppColors.red)),
                          ]),
                        ),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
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
