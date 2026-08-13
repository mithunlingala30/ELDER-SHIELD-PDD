import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:ui';
import '../theme/app_theme.dart';

// ── Premium Background ────────────────────────────────────────
class PremiumBackground extends StatelessWidget {
  final Widget child;
  const PremiumBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(color: AppColors.bg1),
          ),
        ),
        // Animated/Static Blobs
        Positioned(
          top: -100, right: -100,
          child: _Blob(color: AppColors.primary.withOpacity(0.2), size: 300),
        ),
        Positioned(
          bottom: -50, left: -50,
          child: _Blob(color: AppColors.accent.withOpacity(0.15), size: 250),
        ),
        Positioned(
          top: 200, left: -80,
          child: _Blob(color: AppColors.secondary.withOpacity(0.1), size: 200),
        ),
        child,
      ],
    );
  }
}

class _Blob extends StatelessWidget {
  final Color color;
  final double size;
  const _Blob({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 100, sigmaY: 100),
        child: Container(color: Colors.transparent),
      ),
    );
  }
}

// ── Glass Card ───────────────────────────────────────────────
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final Color? borderColor;
  final double blur;
  final double opacity;
  final BorderRadius? borderRadius;
  final VoidCallback? onTap;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.borderColor,
    this.blur = 12,
    this.opacity = 0.08,
    this.borderRadius,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: borderRadius ?? BorderRadius.circular(24),
            child: Container(
              padding: padding ?? const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(opacity),
                borderRadius: borderRadius ?? BorderRadius.circular(24),
                border: Border.all(
                  color: borderColor ?? Colors.white.withOpacity(0.1),
                  width: 1.5,
                ),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

// ── Cyber Card (Legacy/Enhanced) ──────────────────────────────
class CyberCard extends StatelessWidget {
  final Widget child;
  final Color? borderColor;
  final Color? backgroundColor;
  final List<BoxShadow>? glowShadow;
  final EdgeInsets? padding;

  const CyberCard({
    super.key,
    required this.child,
    this.borderColor,
    this.backgroundColor,
    this.glowShadow,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.bg2,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor ?? const Color(0x11FFFFFF), width: 1),
        boxShadow: glowShadow,
      ),
      child: child,
    );
  }
}

// ── Risk Badge ───────────────────────────────────────────────
class RiskBadge extends StatelessWidget {
  final String label;
  final RiskLevel level;

  const RiskBadge({super.key, required this.label, required this.level});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (level) {
      case RiskLevel.high: color = AppColors.error; break;
      case RiskLevel.suspicious: color = AppColors.warning; break;
      case RiskLevel.safe: color = AppColors.success; break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(label, style: AppTextStyles.heading(10, color: color, weight: FontWeight.w800)),
    );
  }
}

enum RiskLevel { high, suspicious, safe }

// ── Cyber Button ─────────────────────────────────────────────
class CyberButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final CyberButtonType type;
  final IconData? icon;
  final bool fullWidth;
  final double? width;

  const CyberButton({
    super.key,
    required this.label,
    this.onTap,
    this.type = CyberButtonType.primary,
    this.icon,
    this.fullWidth = true,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    bool isGhost = type == CyberButtonType.ghost;
    Color color;
    switch (type) {
      case CyberButtonType.primary: color = AppColors.primary; break;
      case CyberButtonType.secondary: color = AppColors.secondary; break;
      case CyberButtonType.accent: color = AppColors.accent; break;
      case CyberButtonType.danger: color = AppColors.error; break;
      case CyberButtonType.success: color = AppColors.success; break;
      case CyberButtonType.ghost: color = AppColors.primary; break;
      case CyberButtonType.muted: color = AppColors.textMuted; break;
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: width ?? (fullWidth ? double.infinity : null),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          decoration: BoxDecoration(
            color: isGhost ? Colors.transparent : color,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color, width: 1.5),
            boxShadow: isGhost ? [] : [BoxShadow(color: color.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 4))],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, color: isGhost ? color : Colors.white, size: 20), const SizedBox(width: 10)],
              Text(
                label,
                style: AppTextStyles.heading(14, color: isGhost ? color : Colors.white, weight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum CyberButtonType { primary, secondary, accent, danger, success, ghost, muted }

// ── Risk Score Circle ────────────────────────────────────────
class RiskScoreCircle extends StatelessWidget {
  final int score;
  final double size;

  const RiskScoreCircle({super.key, required this.score, this.size = 120});

  Color get _color {
    if (score >= 70) return AppColors.error;
    if (score >= 40) return AppColors.warning;
    return AppColors.success;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size, height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer Glow
          Container(
            width: size, height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: _color.withOpacity(0.2), blurRadius: 30, spreadRadius: 2)],
            ),
          ),
          SizedBox(
            width: size, height: size,
            child: CircularProgressIndicator(
              value: score / 100,
              backgroundColor: AppColors.bgGlass,
              color: _color,
              strokeWidth: 10,
              strokeCap: StrokeCap.round,
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('$score', style: AppTextStyles.heading(size * 0.3, color: _color, weight: FontWeight.w800)),
              Text(
                score >= 70 ? 'HIGH' : score >= 40 ? 'RISK' : 'SAFE',
                style: AppTextStyles.heading(size * 0.08, color: _color.withOpacity(0.8), weight: FontWeight.w600),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Cyber Input Field ────────────────────────────────────────
class CyberInput extends StatelessWidget {
  final String label;
  final String? hint;
  final IconData? prefixIcon;
  final Widget? suffixWidget;
  final bool obscure;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final String? prefix;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;

  const CyberInput({
    super.key,
    required this.label,
    this.hint,
    this.prefixIcon,
    this.suffixWidget,
    this.obscure = false,
    this.controller,
    this.keyboardType,
    this.prefix,
    this.maxLength,
    this.inputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(label, style: AppTextStyles.heading(12, color: AppColors.primary, weight: FontWeight.w600)),
        ),
        TextField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          maxLength: maxLength,
          inputFormatters: inputFormatters,
          style: AppTextStyles.body(15, color: AppColors.textWhite),
          decoration: InputDecoration(
            hintText: hint,
            counterText: '',
            prefixIcon: prefixIcon != null ? Icon(prefixIcon, color: AppColors.textSecondary, size: 22) : null,
            prefix: prefix != null ? Text(prefix!, style: AppTextStyles.mono(15, color: AppColors.primary)) : null,
            suffixIcon: suffixWidget,
          ),
        ),
      ],
    );
  }
}

// ── Section Header ───────────────────────────────────────────
class SectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;

  const SectionHeader({super.key, required this.title, this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: AppTextStyles.heading(16, color: AppColors.textWhite, weight: FontWeight.w600)),
        if (action != null)
          TextButton(
            onPressed: onAction,
            child: Text(action!, style: AppTextStyles.heading(13, color: AppColors.primary)),
          ),
      ],
    );
  }
}

// ── Cyber Toggle Row ─────────────────────────────────────────
class CyberToggleRow extends StatefulWidget {
  final String label;
  final bool initial;
  final ValueChanged<bool>? onChanged;

  const CyberToggleRow({super.key, required this.label, this.initial = true, this.onChanged});

  @override
  State<CyberToggleRow> createState() => _CyberToggleRowState();
}

class _CyberToggleRowState extends State<CyberToggleRow> {
  late bool _val;

  @override
  void initState() {
    super.initState();
    _val = widget.initial;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(widget.label, style: AppTextStyles.body(16, color: AppColors.textWhite)),
        Switch.adaptive(
          value: _val,
          onChanged: (v) { setState(() => _val = v); widget.onChanged?.call(v); },
          activeColor: AppColors.primary,
        ),
      ],
    );
  }
}

// ── Notification Item ────────────────────────────────────────
class NotificationItem extends StatelessWidget {
  final String title;
  final String body;
  final String time;
  final Color borderColor;
  final IconData icon;
  final bool unread;

  const NotificationItem({
    super.key,
    required this.title,
    required this.body,
    required this.time,
    required this.borderColor,
    required this.icon,
    this.unread = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: unread ? borderColor : Colors.transparent, width: 4)),
        color: unread ? borderColor.withOpacity(0.05) : Colors.transparent,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(color: borderColor.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, color: borderColor, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.heading(13, color: unread ? AppColors.textWhite : AppColors.textSecondary)),
                const SizedBox(height: 4),
                Text(body, style: AppTextStyles.body(14, color: AppColors.textSecondary), maxLines: 2),
                const SizedBox(height: 6),
                Text(time, style: AppTextStyles.mono(11, color: AppColors.textMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── SMS Card ─────────────────────────────────────────────────
class SMSCard extends StatelessWidget {
  final String sender;
  final String preview;
  final int riskScore;
  final RiskLevel riskLevel;
  final VoidCallback? onTap;

  const SMSCard({
    super.key,
    required this.sender,
    required this.preview,
    required this.riskScore,
    required this.riskLevel,
    this.onTap,
  });

  Color get _color {
    switch (riskLevel) {
      case RiskLevel.high: return AppColors.error;
      case RiskLevel.suspicious: return AppColors.warning;
      case RiskLevel.safe: return AppColors.success;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: EdgeInsets.zero,
      borderColor: _color.withOpacity(0.3),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(sender, style: AppTextStyles.heading(15, color: AppColors.primary)),
                  RiskBadge(label: riskLevel.name.toUpperCase(), level: riskLevel),
                ],
              ),
              const SizedBox(height: 10),
              Text(preview, style: AppTextStyles.body(14, color: AppColors.textSecondary), maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text('$riskScore/100', style: AppTextStyles.heading(14, color: _color, weight: FontWeight.w800)),
                  const Spacer(),
                  if (riskLevel == RiskLevel.high)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: AppColors.error, borderRadius: BorderRadius.circular(8)),
                      child: Text('BLOCKED', style: AppTextStyles.heading(10, color: Colors.white, weight: FontWeight.w800)),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Alert Card ───────────────────────────────────────────────
class AlertCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String time;
  final RiskLevel level;
  final VoidCallback? onTap;
  final VoidCallback? onCall;

  const AlertCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.level,
    this.onTap,
    this.onCall,
  });

  Color get _color {
    switch (level) {
      case RiskLevel.high: return AppColors.error;
      case RiskLevel.suspicious: return AppColors.warning;
      case RiskLevel.safe: return AppColors.success;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: EdgeInsets.zero,
      borderColor: _color.withOpacity(0.4),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: _color, size: 24),
                  const SizedBox(width: 12),
                  Expanded(child: Text(title, style: AppTextStyles.heading(15, color: _color))),
                  if (onCall != null)
                    IconButton.filled(
                      onPressed: onCall,
                      icon: const Icon(Icons.call, size: 18),
                      style: IconButton.styleFrom(backgroundColor: AppColors.success),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(subtitle, style: AppTextStyles.body(14, color: AppColors.textSecondary)),
              const SizedBox(height: 10),
              Text(time, style: AppTextStyles.mono(11, color: AppColors.textMuted)),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Guardian Card ─────────────────────────────────────────────
class GuardianCard extends StatelessWidget {
  final String initials;
  final String name;
  final String relation;
  final bool isOnline;
  final VoidCallback? onCall;

  const GuardianCard({
    super.key,
    required this.initials,
    required this.name,
    required this.relation,
    this.isOnline = true,
    this.onCall,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Row(
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.primary.withOpacity(0.2),
                child: Text(initials, style: AppTextStyles.heading(16, color: AppColors.primary)),
              ),
              if (isOnline)
                Positioned(
                  right: 2, bottom: 2,
                  child: Container(
                    width: 12, height: 12,
                    decoration: BoxDecoration(
                      color: AppColors.success,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.bg1, width: 2),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: AppTextStyles.heading(16)),
                Text('$relation • Monitoring', style: AppTextStyles.body(13, color: AppColors.textSecondary)),
              ],
            ),
          ),
          IconButton.filled(
            onPressed: onCall,
            icon: const Icon(Icons.call, size: 20),
            style: IconButton.styleFrom(backgroundColor: AppColors.success),
          ),
        ],
      ),
    );
  }
}
