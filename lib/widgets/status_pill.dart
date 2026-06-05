import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_dimens.dart';
import '../core/theme/app_text_styles.dart';

enum PillVariant {
  active,
  expired,
  invalid,
  delegated,
  pending,
  success,
  warning,
}

enum PillSize { sm, md }

class StatusPill extends StatelessWidget {
  final String label;
  final PillVariant variant;
  final PillSize size;
  final bool showDot;
  final IconData? icon;
  final bool pulse;

  const StatusPill({
    super.key,
    required this.label,
    required this.variant,
    this.size = PillSize.md,
    this.showDot = false,
    this.icon,
    this.pulse = false,
  });

  ({Color bg, Color fg, Color dot}) get _colors => switch (variant) {
        PillVariant.active => (
            bg: AppColors.surfaceGreen,
            fg: AppColors.primaryDark,
            dot: AppColors.successDot,
          ),
        PillVariant.success => (
            bg: AppColors.surfaceGreen,
            fg: AppColors.primaryDark,
            dot: AppColors.successDot,
          ),
        PillVariant.expired => (
            bg: AppColors.dangerSurface,
            fg: AppColors.dangerRed,
            dot: AppColors.dangerRed,
          ),
        PillVariant.invalid => (
            bg: AppColors.dangerSurface,
            fg: AppColors.dangerRed,
            dot: AppColors.dangerRed,
          ),
        PillVariant.delegated => (
            bg: AppColors.primaryLight,
            fg: AppColors.primaryMid,
            dot: AppColors.primaryMid,
          ),
        PillVariant.pending => (
            bg: AppColors.neutralGray1,
            fg: AppColors.neutralGray2,
            dot: AppColors.neutralGray2,
          ),
        PillVariant.warning => (
            bg: const Color(0xFFFFF4E5),
            fg: AppColors.accentOrange,
            dot: AppColors.accentOrange,
          ),
      };

  @override
  Widget build(BuildContext context) {
    final c = _colors;
    final isSm = size == PillSize.sm;
    final txt = (isSm ? AppTextStyles.labelSm : AppTextStyles.labelMd).copyWith(color: c.fg);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isSm ? 10 : AppSpacing.sm,
        vertical: isSm ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: c.bg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            _Dot(color: c.dot, pulse: pulse),
            const SizedBox(width: 6),
          ],
          if (icon != null) ...[
            Icon(icon, size: isSm ? 12 : 14, color: c.fg),
            const SizedBox(width: 4),
          ],
          Text(label, style: txt, semanticsLabel: label),
        ],
      ),
    );
  }
}

class _Dot extends StatefulWidget {
  final Color color;
  final bool pulse;
  const _Dot({required this.color, required this.pulse});
  @override
  State<_Dot> createState() => _DotState();
}

class _DotState extends State<_Dot> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void initState() {
    super.initState();
    if (widget.pulse) _ctrl.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant _Dot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pulse && !_ctrl.isAnimating) {
      _ctrl.repeat(reverse: true);
    } else if (!widget.pulse && _ctrl.isAnimating) {
      _ctrl.stop();
      _ctrl.value = 0;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        return Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: widget.color.withOpacity(widget.pulse ? 0.6 + (_ctrl.value * 0.4) : 1),
            shape: BoxShape.circle,
          ),
        );
      },
    );
  }
}
