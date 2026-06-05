import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_dimens.dart';
import '../core/theme/app_text_styles.dart';

/// Top bar with optional back arrow, title, and trailing actions.
/// Uses bottom border (per spec — flat, no shadows).
class SPTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final bool showBack;
  final List<Widget> actions;
  final Color background;
  final Color foreground;
  final VoidCallback? onBack;
  final bool divider;

  const SPTopBar({
    super.key,
    this.title,
    this.showBack = true,
    this.actions = const [],
    this.background = AppColors.white,
    this.foreground = AppColors.textDark,
    this.onBack,
    this.divider = true,
  });

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: background,
        border: divider ? const Border(bottom: BorderSide(color: AppColors.border)) : null,
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 56,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              children: [
                if (showBack)
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: Icon(Icons.arrow_back, color: foreground),
                    onPressed: onBack ?? () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        Navigator.of(context).maybePop();
                      }
                    },
                  ),
                if (showBack) const SizedBox(width: 4),
                Expanded(
                  child: title == null
                      ? const SizedBox.shrink()
                      : Text(
                          title!,
                          style: AppTextStyles.h3.copyWith(color: foreground, fontSize: 20),
                          overflow: TextOverflow.ellipsis,
                        ),
                ),
                ...actions,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
