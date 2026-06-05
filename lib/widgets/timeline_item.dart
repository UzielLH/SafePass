import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_dimens.dart';
import '../core/theme/app_text_styles.dart';
import '../models/pickup_event.dart';
import 'avatar.dart';
import 'status_pill.dart';

class TimelineItem extends StatelessWidget {
  final PickupEvent event;
  final VoidCallback? onTap;
  const TimelineItem({super.key, required this.event, this.onTap});

  PillVariant get _variant => switch (event.outcome) {
        PickupOutcome.success => PillVariant.success,
        PickupOutcome.delegated => PillVariant.delegated,
        PickupOutcome.expired => PillVariant.expired,
        PickupOutcome.invalid => PillVariant.invalid,
      };

  String _hhmm(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SPAvatar(
              size: AppSizes.avatar32,
              emoji: event.childEmoji,
              photoUrl: event.childPhotoUrl,
              initials: event.childName.isNotEmpty
                  ? event.childName.characters.first.toUpperCase()
                  : '?',
              background: AppColors.neutralGray1,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          event.childName,
                          style: AppTextStyles.labelMd,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        _hhmm(event.timestamp),
                        style: AppTextStyles.bodySm.copyWith(color: AppColors.neutralGray2),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Recogido por ${event.pickedByName}',
                    style: AppTextStyles.bodySm.copyWith(color: AppColors.neutralGray2),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      StatusPill(label: event.outcome.label, variant: _variant, size: PillSize.sm),
                      const SizedBox(width: AppSpacing.xs),
                      Flexible(
                        child: Text(
                          event.school,
                          style: AppTextStyles.bodySm.copyWith(color: AppColors.neutralGray2),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
