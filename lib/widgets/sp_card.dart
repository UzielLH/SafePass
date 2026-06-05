import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_dimens.dart';

/// Flat card: border, no shadow (per spec).
class SPCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color background;
  final Color borderColor;
  final double borderWidth;
  final double radius;
  final VoidCallback? onTap;

  const SPCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.background = AppColors.white,
    this.borderColor = AppColors.border,
    this.borderWidth = 1,
    this.radius = AppRadius.card,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(color: borderColor, width: borderWidth),
    );
    final container = Material(
      color: background,
      shape: shape,
      child: InkWell(
        onTap: onTap,
        customBorder: shape,
        child: Padding(padding: padding, child: child),
      ),
    );
    return container;
  }
}
