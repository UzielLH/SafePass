import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_dimens.dart';
import '../core/theme/app_text_styles.dart';

enum SPButtonVariant { primary, secondary, outlined, danger, accent, white }

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final SPButtonVariant variant;
  final bool loading;
  final IconData? icon;
  final double height;
  final bool expand;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = SPButtonVariant.primary,
    this.loading = false,
    this.icon,
    this.height = AppSizes.btnLarge,
    this.expand = true,
  });

  ({Color bg, Color fg, Color? border}) get _styling => switch (variant) {
        SPButtonVariant.primary => (
            bg: AppColors.primaryDark,
            fg: AppColors.white,
            border: null,
          ),
        SPButtonVariant.secondary => (
            bg: AppColors.primaryMid,
            fg: AppColors.white,
            border: null,
          ),
        SPButtonVariant.outlined => (
            bg: AppColors.white,
            fg: AppColors.primaryDark,
            border: AppColors.primaryDark,
          ),
        SPButtonVariant.danger => (
            bg: AppColors.dangerRed,
            fg: AppColors.white,
            border: null,
          ),
        SPButtonVariant.accent => (
            bg: AppColors.accentOrange,
            fg: AppColors.white,
            border: null,
          ),
        SPButtonVariant.white => (
            bg: AppColors.white,
            fg: AppColors.primaryDark,
            border: null,
          ),
      };

  @override
  Widget build(BuildContext context) {
    final s = _styling;
    final disabled = onPressed == null || loading;
    final child = loading
        ? SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation(s.fg),
            ),
          )
        : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, color: s.fg, size: 20),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  style: AppTextStyles.button.copyWith(color: s.fg),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );

    final btn = Material(
      color: disabled ? s.bg.withOpacity(0.5) : s.bg,
      borderRadius: BorderRadius.circular(AppRadius.button),
      child: InkWell(
        onTap: disabled ? null : onPressed,
        borderRadius: BorderRadius.circular(AppRadius.button),
        child: Container(
          height: height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.button),
            border: s.border != null ? Border.all(color: s.border!, width: 2) : null,
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: child,
        ),
      ),
    );

    return expand ? SizedBox(width: double.infinity, child: btn) : btn;
  }
}
