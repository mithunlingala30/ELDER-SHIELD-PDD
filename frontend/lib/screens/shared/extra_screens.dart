import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

// ── OTP Safe Checker ──────────────────────────────────────────
class OtpCheckerScreen extends StatefulWidget {
  const OtpCheckerScreen({super.key});
  @override
  State<OtpCheckerScreen> createState() => _OtpCheckerScreenState();
}

class _OtpCheckerScreenState extends State<OtpCheckerScreen> {
  String? _who;
  String? _what;
  bool? _isSafe;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg2,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                IconButton(
                    icon: const Icon(Icons.arrow_back,
                        color: AppColors.textWhite),
                    onPressed: () {
                      if (Navigator.canPop(context)) Navigator.pop(context);
                    }),
                Text('OTP SAFE CHECK',
                    style: AppTextStyles.orbitron(18, weight: FontWeight.w700)),
              ]),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.bg4,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.cyan.withOpacity(0.3)),
                ),
                child: Row(children: [
                  const Icon(Icons.info_outline_rounded,
                      color: AppColors.cyan, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Text(
                          'Before entering any OTP, let ElderShield verify if it is safe.',
                          style: AppTextStyles.body(14))),
                ]),
              ),
              const SizedBox(height: 24),
              Text('WHO ASKED FOR THE OTP?',
                  style: AppTextStyles.orbitron(13, color: AppColors.cyan)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ['Bank', 'Delivery', 'Government', 'Unknown']
                    .map((o) => _Chip(
                          label: o,
                          selected: _who == o,
                          onTap: () => setState(() => _who = o),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 20),
              Text('WHAT WERE YOU DOING?',
                  style: AppTextStyles.orbitron(13, color: AppColors.cyan)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  'Online purchase',
                  'Bank call',
                  'SMS received',
                  'Other'
                ]
                    .map((o) => _Chip(
                          label: o,
                          selected: _what == o,
                          onTap: () => setState(() => _what = o),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 28),
              CyberButton(
                label: 'CHECK IF THIS IS SAFE →',
                onTap: _who == null || _what == null
                    ? null
                    : () => setState(() =>
                        _isSafe = _who != 'Unknown' && _what != 'Bank call'),
              ),
              if (_isSafe != null) ...[
                const SizedBox(height: 20),
                _isSafe!
                    ? Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.greenDark,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: AppColors.green.withOpacity(0.4)),
                          boxShadow: [
                            BoxShadow(
                                color: AppColors.green.withOpacity(0.2),
                                blurRadius: 16)
                          ],
                        ),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('LOOKS SAFE ✓',
                                  style: AppTextStyles.orbitron(18,
                                      color: AppColors.green,
                                      weight: FontWeight.w700)),
                              const SizedBox(height: 6),
                              Text('This matches your recent activity.',
                                  style: AppTextStyles.body(14,
                                      color: AppColors.textSecondary)),
                              const SizedBox(height: 12),
                              CyberButton(
                                  label: 'PROCEED SAFELY',
                                  type: CyberButtonType.success),
                            ]),
                      )
                    : Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.redDark,
                          borderRadius: BorderRadius.circular(14),
                          border:
                              Border.all(color: AppColors.red.withOpacity(0.5)),
                          boxShadow: [
                            BoxShadow(
                                color: AppColors.red.withOpacity(0.25),
                                blurRadius: 16)
                          ],
                        ),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('STOP — THIS IS LIKELY A SCAM',
                                  style: AppTextStyles.orbitron(16,
                                      color: AppColors.red,
                                      weight: FontWeight.w700)),
                              const SizedBox(height: 6),
                              Text(
                                  'Banks will NEVER ask for your OTP on a call or SMS.',
                                  style: AppTextStyles.body(14,
                                      color: AppColors.textSecondary)),
                              const SizedBox(height: 12),
                              CyberButton(
                                  label: 'GUARDIAN NOTIFIED',
                                  type: CyberButtonType.danger),
                            ]),
                      ),
              ],
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _Chip(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.cyan : AppColors.bg5,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: selected ? AppColors.cyan : AppColors.border),
          ),
          child: Text(label,
              style: AppTextStyles.orbitron(11,
                  color: selected ? AppColors.bg1 : AppColors.textSecondary)),
        ),
      );
}

// ── Scam Report Screen ────────────────────────────────────────
class ScamReportScreen extends StatefulWidget {
  const ScamReportScreen({super.key});
  @override
  State<ScamReportScreen> createState() => _ScamReportScreenState();
}

class _ScamReportScreenState extends State<ScamReportScreen> {
  String? _type;
  bool _submitted = false;

  final _types = [
    'SMS Scam',
    'Phishing Link',
    'Fake Call',
    'UPI Fraud',
    'Prize Scam',
    'Other'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg2,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: _submitted
              ? _SuccessState()
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      IconButton(
                          icon: const Icon(Icons.arrow_back,
                              color: AppColors.textWhite),
                          onPressed: () {
                            if (Navigator.canPop(context)) Navigator.pop(context);
                          }),
                      Column(crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text('REPORT A SCAM',
                            style: AppTextStyles.orbitron(18,
                                weight: FontWeight.w700)),
                        Text('Help protect others in India',
                            style: AppTextStyles.body(13,
                                color: AppColors.textSecondary)),
                      ]),
                    ]),
                    const SizedBox(height: 20),
                    CyberCard(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text('SCAM TYPE',
                            style: AppTextStyles.mono(11, color: AppColors.cyan)
                                .copyWith(letterSpacing: 2)),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _types
                              .map((t) => _Chip(
                                    label: t,
                                    selected: _type == t,
                                    onTap: () => setState(() => _type = t),
                                  ))
                              .toList(),
                        ),
                        const SizedBox(height: 16),
                        Text('SCAM DETAILS',
                            style: AppTextStyles.mono(11, color: AppColors.cyan)
                                .copyWith(letterSpacing: 2)),
                        const SizedBox(height: 8),
                        const CyberInput(
                            label: 'Sender ID / Phone Number',
                            hint: 'e.g. VM-SBIBNK or +91 9876543210'),
                        const SizedBox(height: 12),
                        TextField(
                          maxLines: 4,
                          style: AppTextStyles.body(14),
                          decoration: InputDecoration(
                            hintText: 'Paste the scam message here...',
                            hintStyle: AppTextStyles.body(14,
                                color: AppColors.textMuted),
                            filled: true,
                            fillColor: AppColors.bg5,
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide:
                                    const BorderSide(color: AppColors.border)),
                            enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide:
                                    const BorderSide(color: AppColors.border)),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text('WERE YOU AFFECTED?',
                            style: AppTextStyles.mono(11, color: AppColors.cyan)
                                .copyWith(letterSpacing: 2)),
                        const SizedBox(height: 8),
                        Row(children: [
                          _Chip(
                              label: 'Yes',
                              selected: false,
                              onTap: () {}),
                          const SizedBox(width: 8),
                          _Chip(
                              label: 'No',
                              selected: true,
                              onTap: () {}),
                          const SizedBox(width: 8),
                          _Chip(
                              label: 'Almost',
                              selected: false,
                              onTap: () {}),
                        ]),
                      ]),
                    ),
                    const SizedBox(height: 20),
                    CyberButton(
                        label: 'SUBMIT REPORT →',
                        onTap: () => setState(() => _submitted = true)),
                    const SizedBox(height: 12),
                    Center(
                      child: Text(
                          'Your report is anonymous and helps protect others',
                          style: AppTextStyles.mono(11,
                              color: AppColors.textMuted),
                          textAlign: TextAlign.center),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
        ),
      ),
    );
  }
}

class _SuccessState extends StatelessWidget {
  @override
  Widget build(BuildContext context) => SizedBox(
        height: 500,
        child: Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.greenDark,
                boxShadow: [
                  BoxShadow(
                      color: AppColors.green.withOpacity(0.4), blurRadius: 40)
                ],
              ),
              child: const Icon(Icons.check_rounded,
                  color: AppColors.green, size: 56),
            ),
            const SizedBox(height: 20),
            Text('REPORT SUBMITTED',
                style: AppTextStyles.orbitron(22,
                    color: AppColors.green, weight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text('Thank you for protecting others!',
                style: AppTextStyles.body(15, color: AppColors.textSecondary)),
          ]),
        ),
      );
}

// ── Language Selection ────────────────────────────────────────
class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});
  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  String _selected = 'English';

  final _langs = const [
    _Lang('English', 'English'),
    _Lang('தமிழ்', 'Tamil'),
    _Lang('हिंदी', 'Hindi'),
    _Lang('తెలుగు', 'Telugu'),
    _Lang('বাংলা', 'Bengali'),
    _Lang('मराठी', 'Marathi'),
    _Lang('ಕನ್ನಡ', 'Kannada'),
    _Lang('മലയാളം', 'Malayalam'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg2,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(children: [
                const Icon(Icons.shield_rounded,
                    color: AppColors.cyan, size: 48),
                const SizedBox(height: 8),
                Text('ELDERSHIELD',
                    style: AppTextStyles.orbitron(16, color: AppColors.cyan)),
                const SizedBox(height: 20),
                Text('CHOOSE YOUR LANGUAGE',
                    style:
                        AppTextStyles.orbitron(20, weight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text('You can change this anytime in Settings',
                    style: AppTextStyles.body(13,
                        color: AppColors.textSecondary)),
                const SizedBox(height: 16),
                TextField(
                  style: AppTextStyles.body(14),
                  decoration: InputDecoration(
                    hintText: 'Search language...',
                    prefixIcon:
                        const Icon(Icons.search, color: AppColors.textMuted),
                    filled: true,
                    fillColor: AppColors.bg4,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: AppColors.border)),
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: AppColors.border)),
                  ),
                ),
              ]),
            ),
            Expanded(
              child: ListView.separated(
                itemCount: _langs.length,
                separatorBuilder: (_, __) =>
                    const Divider(height: 1, color: AppColors.border),
                itemBuilder: (_, i) {
                  final l = _langs[i];
                  final sel = l.english == _selected;
                  return ListTile(
                    tileColor: AppColors.bg2,
                    title: Text(l.native,
                        style: AppTextStyles.orbitron(16,
                            color: sel
                                ? AppColors.cyan
                                : AppColors.textWhite)),
                    subtitle: Text(l.english,
                        style: AppTextStyles.mono(12,
                            color: AppColors.textMuted)),
                    trailing: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: sel ? AppColors.cyan : Colors.transparent,
                        border: Border.all(
                            color:
                                sel ? AppColors.cyan : AppColors.textMuted,
                            width: 2),
                      ),
                      child: sel
                          ? const Icon(Icons.check_rounded,
                              color: Colors.white, size: 14)
                          : null,
                    ),
                    onTap: () => setState(() => _selected = l.english),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: CyberButton(
                  label: 'CONTINUE →',
                  onTap: () {
                    if (Navigator.canPop(context)) Navigator.pop(context);
                  }),
            ),
          ],
        ),
      ),
    );
  }
}

class _Lang {
  final String native, english;
  const _Lang(this.native, this.english);
}

// ── Offline State Screen ──────────────────────────────────────
class OfflineScreen extends StatelessWidget {
  const OfflineScreen({super.key});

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
                  color: AppColors.amberDark,
                  boxShadow: [
                    BoxShadow(
                        color: AppColors.amber.withOpacity(0.3),
                        blurRadius: 30)
                  ],
                ),
                child: const Icon(Icons.wifi_off_rounded,
                    color: AppColors.amber, size: 52),
              ),
              const SizedBox(height: 24),
              Text('NO CONNECTION',
                  style: AppTextStyles.orbitron(24, weight: FontWeight.w700)),
              const SizedBox(height: 10),
              Text(
                  'ElderShield needs internet to scan threats and alert your guardian.',
                  style:
                      AppTextStyles.body(15, color: AppColors.textSecondary),
                  textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text('LAST SYNCED: 5 MIN AGO',
                  style: AppTextStyles.mono(11, color: AppColors.textMuted)),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.amberDark,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.amber.withOpacity(0.4)),
                ),
                child: Row(children: [
                  const Icon(Icons.info_outline_rounded,
                      color: AppColors.amber, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Text(
                          'Previous scan results are still available offline. New threats will not be detected.',
                          style: AppTextStyles.body(13))),
                ]),
              ),
              const SizedBox(height: 24),
              CyberButton(
                  label: 'RETRY CONNECTION',
                  type: CyberButtonType.ghost,
                  onTap: () {}),
              const SizedBox(height: 10),
              CyberButton(
                  label: 'VIEW CACHED RESULTS',
                  type: CyberButtonType.muted,
                  onTap: () {}),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Pro Plans Screen ──────────────────────────────────────────
class ProPlansScreen extends StatelessWidget {
  const ProPlansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg2,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Text('ELDERSHIELD PRO',
                    style:
                        AppTextStyles.orbitron(18, weight: FontWeight.w700)),
                const Spacer(),
                IconButton(
                    icon: const Icon(Icons.close, color: AppColors.textSecondary),
                    onPressed: () {
                      if (Navigator.canPop(context)) Navigator.pop(context);
                    }),
              ]),
              const SizedBox(height: 4),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                    color: AppColors.bg5,
                    borderRadius: BorderRadius.circular(12)),
                child: Text('FREE PLAN',
                    style: AppTextStyles.mono(11, color: AppColors.textMuted)),
              ),
              const SizedBox(height: 24),
              // FREE card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                    color: AppColors.bg4,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border)),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text('FREE',
                      style: AppTextStyles.orbitron(28,
                          color: AppColors.textMuted,
                          weight: FontWeight.w700)),
                  Text('₹0 / month',
                      style: AppTextStyles.body(15,
                          color: AppColors.textSecondary)),
                  const SizedBox(height: 14),
                  ...[
                    ('SMS scanning', true),
                    ('1 guardian', true),
                    ('Basic alerts', true),
                    ('Live threat map', false),
                    ('Advanced analytics', false),
                    ('5 guardians', false),
                  ].map((f) => _FeatureRow(f.$1, f.$2, false)),
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                        color: AppColors.bg5,
                        borderRadius: BorderRadius.circular(10)),
                    child: Text('CURRENT PLAN',
                        style: AppTextStyles.orbitron(11,
                            color: AppColors.textMuted),
                        textAlign: TextAlign.center),
                  ),
                ]),
              ),
              const SizedBox(height: 16),
              // PRO card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.bg4,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.cyan, width: 2),
                  boxShadow: [
                    BoxShadow(
                        color: AppColors.cyan.withOpacity(0.15),
                        blurRadius: 20)
                  ],
                ),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Row(children: [
                    Text('PRO',
                        style: AppTextStyles.orbitron(28,
                            color: AppColors.cyan, weight: FontWeight.w700)),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                          color: AppColors.cyan.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12)),
                      child: Text('MOST POPULAR',
                          style:
                              AppTextStyles.orbitron(9, color: AppColors.cyan)),
                    ),
                  ]),
                  Text('₹99 / month',
                      style: AppTextStyles.body(15,
                          color: AppColors.textWhite)),
                  const SizedBox(height: 14),
                  ...[
                    'Everything in Free',
                    'Live threat map',
                    '5 guardians',
                    'Advanced analytics',
                    'Priority support',
                  ].map((f) => _FeatureRow(f, true, true)),
                  const SizedBox(height: 14),
                  CyberButton(label: 'UPGRADE NOW →', onTap: () {}),
                ]),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text('Billed monthly • Cancel anytime',
                    style: AppTextStyles.mono(11, color: AppColors.textMuted)),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final String label;
  final bool included;
  final bool isPro;
  const _FeatureRow(this.label, this.included, this.isPro);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(children: [
          Icon(
            included ? Icons.check_circle_rounded : Icons.cancel_rounded,
            color: included
                ? (isPro ? AppColors.cyan : AppColors.green)
                : AppColors.textMuted,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
              child: Text(label,
                  style: AppTextStyles.body(14,
                      color: included
                          ? AppColors.textWhite
                          : AppColors.textMuted))),
          if (!included)
            const Icon(Icons.lock_rounded,
                color: AppColors.textMuted, size: 14),
        ]),
      );
}

// ── Help & Support Screen ─────────────────────────────────────
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg2,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                IconButton(
                    icon: const Icon(Icons.arrow_back,
                        color: AppColors.textWhite),
                    onPressed: () {
                      if (Navigator.canPop(context)) Navigator.pop(context);
                    }),
                Text('HELP CENTER',
                    style:
                        AppTextStyles.orbitron(18, weight: FontWeight.w700)),
              ]),
              const SizedBox(height: 14),
              TextField(
                style: AppTextStyles.body(14),
                decoration: InputDecoration(
                  hintText: 'Search for help...',
                  prefixIcon:
                      const Icon(Icons.search, color: AppColors.textMuted),
                  filled: true,
                  fillColor: AppColors.bg4,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppColors.border)),
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppColors.border)),
                ),
              ),
              const SizedBox(height: 20),
              Row(children: [
                _QuickAction(Icons.chat_bubble_outline_rounded, 'Live Chat',
                    AppColors.cyan),
                const SizedBox(width: 12),
                _QuickAction(
                    Icons.phone_outlined, 'Call Us', AppColors.green),
                const SizedBox(width: 12),
                _QuickAction(
                    Icons.mail_outline_rounded, 'Email', AppColors.amber),
              ]),
              const SizedBox(height: 24),
              Text('FAQ', style: AppTextStyles.orbitron(13)),
              const SizedBox(height: 12),
              ...[
                _FAQ('HOW DOES SMS SCANNING WORK?',
                    'ElderShield reads every incoming SMS and checks it against our fraud detection engine. High-risk messages are flagged and blocked automatically.',
                    true),
                _FAQ('HOW DO I ADD A GUARDIAN?', '', false),
                _FAQ('WHAT IS THE SOS BUTTON?', '', false),
                _FAQ('IS MY DATA PRIVATE?', '', false),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _QuickAction(this.icon, this.label, this.color);

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
              color: AppColors.bg4,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border)),
          child: Column(children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 6),
            Text(label,
                style: AppTextStyles.mono(10, color: AppColors.textSecondary)),
          ]),
        ),
      );
}

class _FAQ extends StatefulWidget {
  final String question, answer;
  final bool expanded;
  const _FAQ(this.question, this.answer, this.expanded);
  @override
  State<_FAQ> createState() => _FAQState();
}

class _FAQState extends State<_FAQ> {
  late bool _open;
  @override
  void initState() {
    super.initState();
    _open = widget.expanded;
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () => setState(() => _open = !_open),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: AppColors.bg4,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                  child: Text(widget.question,
                      style: AppTextStyles.orbitron(12))),
              Icon(_open ? Icons.expand_less : Icons.expand_more,
                  color: AppColors.textMuted),
            ]),
            if (_open && widget.answer.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(widget.answer,
                  style:
                      AppTextStyles.body(14, color: AppColors.textSecondary)),
            ],
          ]),
        ),
      );
}

// ── Feedback Screen ───────────────────────────────────────────
class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});
  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  int _stars = 4;
  final _selected = <String>{};

  final _cats = [
    'Easy to use',
    'Scam detection',
    'Guardian alerts',
    'App speed',
    'Design',
    'Other'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg2,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            const Icon(Icons.shield_rounded, color: AppColors.cyan, size: 60),
            const SizedBox(height: 12),
            Text('HOW ARE WE DOING?',
                style: AppTextStyles.orbitron(20, weight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text('Your feedback helps us protect more elders',
                style: AppTextStyles.body(14, color: AppColors.textSecondary)),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                  5,
                  (i) => GestureDetector(
                        onTap: () => setState(() => _stars = i + 1),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Icon(
                            i < _stars ? Icons.star_rounded : Icons.star_border_rounded,
                            color: AppColors.cyan,
                            size: 44,
                          ),
                        ),
                      )),
            ),
            const SizedBox(height: 6),
            Text('$_stars.0',
                style: AppTextStyles.mono(14, color: AppColors.textMuted)),
            const SizedBox(height: 20),
            Align(
                alignment: Alignment.centerLeft,
                child: Text('TELL US MORE',
                    style: AppTextStyles.mono(11, color: AppColors.cyan)
                        .copyWith(letterSpacing: 2))),
            const SizedBox(height: 8),
            TextField(
              maxLines: 4,
              style: AppTextStyles.body(14),
              decoration: InputDecoration(
                hintText: 'What can we improve?',
                hintStyle: AppTextStyles.body(14, color: AppColors.textMuted),
                filled: true,
                fillColor: AppColors.bg4,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.border)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.border)),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _cats.map((c) {
                final sel = _selected.contains(c);
                return GestureDetector(
                  onTap: () => setState(() =>
                      sel ? _selected.remove(c) : _selected.add(c)),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: sel ? AppColors.cyan : AppColors.bg5,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color:
                              sel ? AppColors.cyan : AppColors.border),
                    ),
                    child: Text(c,
                        style: AppTextStyles.orbitron(10,
                            color: sel
                                ? AppColors.bg1
                                : AppColors.textSecondary)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            CyberButton(label: 'SUBMIT FEEDBACK →', onTap: () => Navigator.pop(context)),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child:
                  Text('SKIP', style: AppTextStyles.mono(13, color: AppColors.textMuted)),
            ),
          ]),
        ),
      ),
    );
  }
}
