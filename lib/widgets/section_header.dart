import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_dimens.dart';
import '../core/theme/app_text_styles.dart';

class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onActionTap;
  final bool uppercase;

  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onActionTap,
    this.uppercase = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = uppercase
        ? AppTextStyles.labelSm.copyWith(
            color: AppColors.neutralGray2,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.6,
          )
        : AppTextStyles.h4.copyWith(fontSize: 18);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(child: Text(uppercase ? title.toUpperCase() : title, style: style)),
          if (actionLabel != null)
            TextButton(onPressed: onActionTap, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}
