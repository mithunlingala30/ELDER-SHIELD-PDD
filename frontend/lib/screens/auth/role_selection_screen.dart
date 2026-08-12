import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/web_layout_wrapper.dart';
import '../../services/auth_service.dart';
import '../elder/elder_home_screen.dart';
import '../guardian/guardian_home_screen.dart';

// ── Auth Web Split Screen Helper ─────────────────────────────
class AuthWebSplitScreen extends StatelessWidget {
  final Widget formChild;
  const AuthWebSplitScreen({super.key, required this.formChild});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg1,
      body: Row(
        children: [
          // Left Hero Branding Panel (50%)
          Expanded(
            flex: 5,
            child: Container(
              padding: const EdgeInsets.all(60),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.bg1,
                    AppColors.bg2,
                    Color(0xFF1E1B4B),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.primary.withOpacity(0.4)),
                        ),
                        child: const Icon(Icons.shield_rounded, color: AppColors.primary, size: 36),
                      ),
                      const SizedBox(width: 16),
                      Text('ELDERSHIELD', style: AppTextStyles.heading(28, weight: FontWeight.w800).copyWith(letterSpacing: 4)),
                    ],
                  ),
                  const SizedBox(height: 40),
                  Text(
                    'AI-POWERED PROTECTION FOR SENIORS & FAMILIES',
                    style: AppTextStyles.heading(32, weight: FontWeight.w800),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Shielding elderly citizens from fraud, phishing SMS, predatory calls, and scam URLs with instant family guardian notifications.',
                    style: AppTextStyles.body(15, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 48),
                  ...[
                    'Real-Time SMS & Phishing Threat Detection',
                    'Instant Emergency SOS Guardian Dispatch',
                    'Zero-Trust Biometric Vault & Security',
                    'Interactive Cyber Literacy Academy',
                  ].map((feat) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: AppColors.successGlow,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.check_rounded, color: AppColors.success, size: 16),
                        ),
                        const SizedBox(width: 14),
                        Text(feat, style: AppTextStyles.heading(15, color: AppColors.textWhite)),
                      ],
                    ),
                  )),
                ],
              ),
            ),
          ),
          // Right Form Panel (50%)
          Expanded(
            flex: 5,
            child: Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 520),
                padding: const EdgeInsets.all(32),
                child: SingleChildScrollView(child: formChild),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Role Selection ────────────────────────────────────────────
class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});
  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  String? _selected;

  @override
  Widget build(BuildContext context) {
    final formContent = Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 10),
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 100, height: 100,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: AppColors.primary.withOpacity(0.2), blurRadius: 40, spreadRadius: 10),
                ],
              ),
            ),
            const Icon(Icons.shield_rounded, color: AppColors.primary, size: 56),
          ],
        ),
        const SizedBox(height: 16),
        Text('ELDERSHIELD', style: AppTextStyles.heading(24).copyWith(letterSpacing: 4)),
        const SizedBox(height: 36),
        
        Text('I AM A...', style: AppTextStyles.heading(28, weight: FontWeight.w800)),
        const SizedBox(height: 12),
        Text('Choose your secure identity', style: AppTextStyles.body(16, color: AppColors.textSecondary)),
        const SizedBox(height: 36),

        _RoleCard(
          icon: Icons.elderly_rounded,
          color: AppColors.secondary,
          title: 'SENIOR CITIZEN',
          subtitle: 'Stay protected from AI-driven scams',
          tag: 'PROTECTED MODE',
          selected: _selected == 'elder',
          onTap: () => setState(() => _selected = 'elder'),
        ),
        const SizedBox(height: 20),
        _RoleCard(
          icon: Icons.admin_panel_settings_rounded,
          color: AppColors.primary,
          title: 'GUARDIAN / FAMILY',
          subtitle: 'Real-time monitoring & intervention',
          tag: 'MONITOR MODE',
          selected: _selected == 'guardian',
          onTap: () => setState(() => _selected = 'guardian'),
        ),
        const SizedBox(height: 48),
        
        CyberButton(
          label: 'ENTER THE VAULT →',
          onTap: _selected == null ? null : () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => _selected == 'elder' 
                ? const RegistrationScreen() 
                : const GuardianRegistrationScreen())
            );
          },
        ),
        const SizedBox(height: 20),
      ],
    );

    if (isWebDesktop(context)) {
      return AuthWebSplitScreen(formChild: formContent);
    }

    return Scaffold(
      body: PremiumBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: SingleChildScrollView(
              child: formContent,
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title, subtitle, tag;
  final bool selected;
  final VoidCallback onTap;

  const _RoleCard(
      {required this.icon,
      required this.color,
      required this.title,
      required this.subtitle,
      required this.tag,
      required this.selected,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      opacity: selected ? 0.2 : 0.08,
      borderColor: selected ? color : Colors.white.withOpacity(0.1),
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 60, height: 60,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: color.withOpacity(0.3)),
                ),
                child: Icon(icon, color: color, size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.heading(16)),
                    const SizedBox(height: 4),
                    Text(subtitle, style: AppTextStyles.body(12, color: AppColors.textSecondary)),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(tag, style: AppTextStyles.mono(10, color: color, weight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded, color: AppColors.textMuted, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Elder Registration ────────────────────────────────────────
class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});
  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _obscure = true;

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
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                  onPressed: () => Navigator.pop(context)
                ),
                const SizedBox(height: 16),
                Text('CREATE ACCOUNT', style: AppTextStyles.heading(28, weight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text('Step 1 of 2: Your Details', style: AppTextStyles.mono(11, color: AppColors.primary).copyWith(letterSpacing: 2)),
                const SizedBox(height: 24),
                
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CyberInput(
                        label: 'FULL NAME',
                        hint: 'Enter your name',
                        prefixIcon: Icons.person_outline_rounded,
                        controller: _name,
                      ),
                      const SizedBox(height: 20),
                      CyberInput(
                        label: 'MOBILE NUMBER',
                        hint: '98765 43210',
                        prefixIcon: Icons.phone_outlined,
                        controller: _phone,
                        prefix: '+91 ',
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 20),
                      CyberInput(
                        label: 'EMAIL ADDRESS',
                        hint: 'you@secure.com',
                        prefixIcon: Icons.mail_outline_rounded,
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 20),
                      CyberInput(
                        label: 'PASSWORD',
                        hint: '••••••••',
                        prefixIcon: Icons.lock_outline_rounded,
                        obscure: _obscure,
                        controller: _pass,
                        suffixWidget: GestureDetector(
                          onTap: () => setState(() => _obscure = !_obscure),
                          child: Icon(_obscure ? Icons.visibility_off : Icons.visibility, color: AppColors.textMuted, size: 20),
                        ),
                      ),
                      const SizedBox(height: 32),
                      CyberButton(
                        label: 'NEXT: SET UP GUARDIAN →',
                        onTap: () {
                          final email = _email.text.trim();
                          if (email.isEmpty || _pass.text.isEmpty || _name.text.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
                            return;
                          }
                          Navigator.push(context, MaterialPageRoute(builder: (_) => GuardianSetupScreen(registrationData: {
                            'name': _name.text.trim(),
                            'phone': _phone.text.trim(),
                            'email': email,
                            'pass': _pass.text,
                            'role': 'elder',
                          })));
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                
                Center(
                  child: Text('OR', style: AppTextStyles.mono(12, color: AppColors.textMuted)),
                ),
                const SizedBox(height: 24),
                
                CyberButton(
                  label: 'CONTINUE WITH GOOGLE',
                  type: CyberButtonType.ghost,
                  icon: Icons.g_mobiledata_rounded,
                  onTap: () {},
                ),
                const SizedBox(height: 32),
                
                Center(
                  child: GestureDetector(
                    onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginScreen())),
                    child: RichText(
                      text: TextSpan(
                        text: "Already have an account? ",
                        style: AppTextStyles.body(14, color: AppColors.textSecondary),
                        children: [
                          TextSpan(
                            text: 'LOGIN →',
                            style: AppTextStyles.orbitron(13, color: AppColors.primary, weight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}



// ── Guardian Setup ────────────────────────────────────────────
class GuardianSetupScreen extends StatefulWidget {
  final Map<String, dynamic> registrationData;
  const GuardianSetupScreen({super.key, required this.registrationData});

  @override
  State<GuardianSetupScreen> createState() => _GuardianSetupScreenState();
}

class _GuardianSetupScreenState extends State<GuardianSetupScreen> {
  final _gPhone = TextEditingController();
  final _gName = TextEditingController();
  bool _loading = false;

  Future<void> _register() async {
    setState(() => _loading = true);
    try {
      await AuthService().signUp(
        email: widget.registrationData['email'],
        password: widget.registrationData['pass'],
        name: widget.registrationData['name'],
        phone: widget.registrationData['phone'],
        role: widget.registrationData['role'],
        guardianPhone: _gPhone.text,
        guardianName: _gName.text,
      );
      if (mounted) {
        Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const ElderHomeScreen()),
            (_) => false);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString(),
                style: AppTextStyles.body(14, color: AppColors.textWhite)),
            backgroundColor: AppColors.red.withOpacity(0.9),
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg2,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                  icon:
                      const Icon(Icons.arrow_back, color: AppColors.textWhite),
                  onPressed: () => Navigator.pop(context)),
              const SizedBox(height: 8),
              Text('CONNECT GUARDIAN',
                  style: AppTextStyles.orbitron(22, weight: FontWeight.w700)),
              const SizedBox(height: 8),
              ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: const LinearProgressIndicator(
                      value: 1.0,
                      backgroundColor: AppColors.bg5,
                      color: AppColors.cyan,
                      minHeight: 4)),
              const SizedBox(height: 4),
              Text('Step 2: Guardian Setup',
                  style: AppTextStyles.mono(11, color: AppColors.cyan)),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.bg4,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.cyan.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded,
                        color: AppColors.cyan),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Text(
                            'Your guardian will be notified when threats are detected and when you press SOS.',
                            style: AppTextStyles.body(13))),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              CyberInput(
                  label: 'Guardian\'s Mobile Number',
                  hint: '+91 98765 43210',
                  prefixIcon: Icons.phone_outlined,
                  controller: _gPhone),
              const SizedBox(height: 16),
              CyberInput(
                  label: 'Guardian\'s Name (optional)',
                  hint: 'e.g. Ravi Kumar',
                  prefixIcon: Icons.person_outline_rounded,
                  controller: _gName),
              const SizedBox(height: 40),
              if (_loading)
                const Center(
                    child: CircularProgressIndicator(color: AppColors.cyan))
              else ...[
                CyberButton(label: 'COMPLETE SETUP →', onTap: _register),
                const SizedBox(height: 14),
                Center(
                    child: GestureDetector(
                  onTap: _register,
                  child: Text('SKIP FOR NOW',
                      style:
                          AppTextStyles.mono(13, color: AppColors.textMuted)),
                )),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ── Guardian Registration ─────────────────────────────────────
class GuardianRegistrationScreen extends StatefulWidget {
  const GuardianRegistrationScreen({super.key});

  @override
  State<GuardianRegistrationScreen> createState() =>
      _GuardianRegistrationScreenState();
}

class _GuardianRegistrationScreenState
    extends State<GuardianRegistrationScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _referralCode = TextEditingController();
  bool _loading = false;

  Future<void> _register() async {
    final email = _email.text.trim();
    if (_name.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter your full name')));
      return;
    }
    if (email.isEmpty || _pass.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill all fields')));
      return;
    }
    if (!RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$").hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Please enter a valid email address')));
      return;
    }
    if (_referralCode.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Elder referral code is required to create a guardian account.'),
          backgroundColor: AppColors.red.withOpacity(0.9),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }
    setState(() => _loading = true);
    try {
      await AuthService().signUp(
        email: email,
        password: _pass.text,
        name: _name.text.trim(),
        phone: _phone.text.trim(),
        role: 'guardian',
        elderReferralCode: _referralCode.text.trim(),
      );
      if (mounted) {
        Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const GuardianHomeScreen()),
            (_) => false);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString(),
                style: AppTextStyles.body(14, color: AppColors.textWhite)),
            backgroundColor: AppColors.red.withOpacity(0.9),
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg2,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                  icon:
                      const Icon(Icons.arrow_back, color: AppColors.textWhite),
                  onPressed: () => Navigator.pop(context)),
              Text('GUARDIAN ACCOUNT',
                  style: AppTextStyles.orbitron(22, weight: FontWeight.w700)),
              const SizedBox(height: 24),
              CyberInput(
                  label: 'Full Name',
                  hint: 'Your name',
                  prefixIcon: Icons.person_outline_rounded,
                  controller: _name),
              const SizedBox(height: 16),
              CyberInput(
                  label: 'Mobile Number',
                  hint: '98765 43210',
                  prefixIcon: Icons.phone_outlined,
                  prefix: '+91 ',
                  controller: _phone),
              const SizedBox(height: 16),
              CyberInput(
                  label: 'Email Address',
                  hint: 'you@email.com',
                  prefixIcon: Icons.mail_outline_rounded,
                  controller: _email),
              const SizedBox(height: 16),
              CyberInput(
                  label: 'Password',
                  hint: '••••••••',
                  prefixIcon: Icons.lock_outline_rounded,
                  obscure: true,
                  controller: _pass),
              const SizedBox(height: 16),
              CyberInput(
                  label: 'Elder Referral Code (required)',
                  hint: 'ESXXXXXX — ask your elder for this code',
                  prefixIcon: Icons.qr_code_scanner_rounded,
                  controller: _referralCode),
              const SizedBox(height: 48),
              if (_loading)
                const Center(
                    child: CircularProgressIndicator(color: AppColors.cyan))
              else ...[
                CyberButton(
                  label: 'CREATE GUARDIAN ACCOUNT →',
                  onTap: _register,
                ),
                const SizedBox(height: 24),
                Center(
                  child: GestureDetector(
                    onTap: () => Navigator.pushReplacement(context,
                        MaterialPageRoute(builder: (_) => const LoginScreen())),
                    child: RichText(
                      text: TextSpan(
                        text: "Already have an account? ",
                        style: AppTextStyles.body(14,
                            color: AppColors.textSecondary),
                        children: [
                          TextSpan(
                              text: 'LOGIN →',
                              style: AppTextStyles.orbitron(13,
                                  color: AppColors.cyan))
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ── Login Screen ──────────────────────────────────────────────
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _loading = false;
  bool _googleLoading = false;

  Future<void> _loginWithGoogle() async {
    setState(() => _googleLoading = true);
    try {
      final creds = await AuthService().signInWithGoogle();
      if (creds == null) return; // user cancelled
      if (!mounted) return;
      final profile = await AuthService().getUserProfile(creds.user!.uid);
      if (mounted) {
        final profileData = profile.data() as Map<String, dynamic>?;
        if (profile.exists && profileData?['role'] == 'guardian') {
          Navigator.pushReplacement(context,
              MaterialPageRoute(builder: (_) => const GuardianHomeScreen()));
        } else {
          Navigator.pushReplacement(context,
              MaterialPageRoute(builder: (_) => const ElderHomeScreen()));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString(),
                style: AppTextStyles.body(14, color: AppColors.textWhite)),
            backgroundColor: AppColors.red.withOpacity(0.9),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _googleLoading = false);
    }
  }

  Future<void> _login() async {
    final email = _email.text.trim();
    if (email.isEmpty || _pass.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill all fields')));
      return;
    }
    if (!RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$").hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Please enter a valid email address')));
      return;
    }
    setState(() => _loading = true);
    try {
      final creds = await AuthService().signIn(email, _pass.text);
      if (creds?.user != null) {
        final profile = await AuthService().getUserProfile(creds!.user!.uid);
        if (mounted) {
          final profileData = profile.data() as Map<String, dynamic>?;
          if (profile.exists && profileData?['role'] == 'guardian') {
            Navigator.pushReplacement(context,
                MaterialPageRoute(builder: (_) => const GuardianHomeScreen()));
          } else {
            Navigator.pushReplacement(context,
                MaterialPageRoute(builder: (_) => const ElderHomeScreen()));
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString(),
                style: AppTextStyles.body(14, color: AppColors.textWhite)),
            backgroundColor: AppColors.red.withOpacity(0.9),
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final formContent = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(height: 20),
        // Logo with glow
        Container(
          width: 90, height: 90,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: AppColors.primary.withOpacity(0.2), blurRadius: 40, spreadRadius: 10),
            ],
          ),
          child: const Icon(Icons.shield_rounded, color: AppColors.primary, size: 50),
        ),
        const SizedBox(height: 20),
        Text('ELDERSHIELD', style: AppTextStyles.heading(26, weight: FontWeight.w800).copyWith(letterSpacing: 4)),
        const SizedBox(height: 6),
        Text('ESTABLISHING SECURE CONNECTION', style: AppTextStyles.mono(11, color: AppColors.primary).copyWith(letterSpacing: 3)),
        const SizedBox(height: 36),
        
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('WELCOME BACK', style: AppTextStyles.heading(20)),
              const SizedBox(height: 8),
              Text('Access your security dashboard', style: AppTextStyles.body(14, color: AppColors.textSecondary)),
              const SizedBox(height: 28),
              CyberInput(
                label: 'EMAIL ADDRESS',
                hint: 'you@secure.com',
                prefixIcon: Icons.mail_outline_rounded,
                controller: _email,
              ),
              const SizedBox(height: 20),
              CyberInput(
                label: 'PASSWORD',
                hint: '••••••••',
                prefixIcon: Icons.lock_outline_rounded,
                obscure: true,
                controller: _pass,
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: Text('FORGOT PASSWORD?', style: AppTextStyles.mono(11, color: AppColors.primary)),
              ),
              const SizedBox(height: 28),
              if (_loading)
                const Center(child: CircularProgressIndicator(color: AppColors.primary))
              else
                CyberButton(label: 'ENTER THE VAULT →', onTap: _login),
            ],
          ),
        ),
        const SizedBox(height: 24),
        
        Row(
          children: [
            const Expanded(child: Divider(color: Colors.white10)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text('OR', style: AppTextStyles.mono(12, color: AppColors.textMuted)),
            ),
            const Expanded(child: Divider(color: Colors.white10)),
          ],
        ),
        const SizedBox(height: 24),
        
        if (_googleLoading)
          const Center(child: CircularProgressIndicator(color: AppColors.primary))
        else
        CyberButton(
          label: 'CONTINUE WITH GOOGLE',
          type: CyberButtonType.ghost,
          icon: Icons.g_mobiledata_rounded,
          onTap: _loginWithGoogle,
        ),
        const SizedBox(height: 24),
        GestureDetector(
          onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => RoleSelectionScreen())),
          child: RichText(
            text: TextSpan(
              text: "Don't have an account? ",
              style: AppTextStyles.body(14, color: AppColors.textSecondary),
              children: [
                TextSpan(
                  text: 'REGISTER →',
                  style: AppTextStyles.orbitron(13, color: AppColors.primary, weight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
      ],
    );

    if (isWebDesktop(context)) {
      return AuthWebSplitScreen(formChild: formContent);
    }

    return Scaffold(
      body: PremiumBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: formContent,
            ),
          ),
        ),
      ),
    );
  }
}
