import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_dimens.dart';
import '../core/theme/app_text_styles.dart';
import '../models/child.dart';
import 'avatar.dart';

class ChildCard extends StatelessWidget {
  final Child child;
  final VoidCallback? onTap;
  final bool horizontal; // true: horizontal-scroll variant; false: list-row

  const ChildCard({
    super.key,
    required this.child,
    this.onTap,
    this.horizontal = true,
  });

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.card),
      side: const BorderSide(color: AppColors.border),
    );
    final dotColor = switch (child.status) {
      ChildStatus.inSchool => AppColors.successDot,
      ChildStatus.pickedUpToday => AppColors.accentOrange,
      ChildStatus.waitingPickup => AppColors.neutralGray2,
      ChildStatus.delegated => AppColors.primaryMid,
    };
    return Material(
      color: AppColors.white,
      shape: shape,
      child: InkWell(
        onTap: onTap,
        customBorder: shape,
        child: SizedBox(
          width: horizontal ? 180 : double.infinity,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SPAvatar(
                      size: AppSizes.avatar48,
                      photoUrl: child.photoUrl,
                      emoji: child.emojiAvatar,
                      initials: child.initials,
                      background: AppColors.neutralGray1,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            child.firstName,
                            style: AppTextStyles.labelMd,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            child.grade,
                            style: AppTextStyles.bodySm.copyWith(color: AppColors.neutralGray2),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            child.group,
                            style: AppTextStyles.bodySm.copyWith(color: AppColors.neutralGray2),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        child.status.label,
                        style: AppTextStyles.bodySm.copyWith(color: AppColors.neutralGray2),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
