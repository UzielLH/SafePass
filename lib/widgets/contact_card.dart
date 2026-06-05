import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_dimens.dart';
import '../core/theme/app_text_styles.dart';
import '../models/trusted_contact.dart';
import 'avatar.dart';

class ContactCard extends StatelessWidget {
  final TrustedContact contact;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool selected;
  final bool showChevron;

  const ContactCard({
    super.key,
    required this.contact,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.selected = false,
    this.showChevron = true,
  });

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.card),
      side: BorderSide(
        color: selected ? AppColors.primaryDark : AppColors.border,
        width: selected ? 2 : 1,
      ),
    );

    return Dismissible(
      key: ValueKey('contact-${contact.id}'),
      direction: onDelete != null ? DismissDirection.endToStart : DismissDirection.none,
      confirmDismiss: (_) async {
        if (onDelete == null) return false;
        final ok = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sheet)),
            title: const Text('Eliminar contacto'),
            content: Text('¿Eliminar a ${contact.fullName} de tus contactos de confianza?'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: TextButton.styleFrom(foregroundColor: AppColors.dangerRed),
                child: const Text('Eliminar'),
              ),
            ],
          ),
        );
        return ok ?? false;
      },
      onDismissed: (_) => onDelete?.call(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.dangerRed,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: const Icon(Icons.delete_outline, color: AppColors.white),
      ),
      child: Material(
        color: selected ? AppColors.primaryLight : AppColors.white,
        shape: shape,
        child: InkWell(
          onTap: onTap,
          onLongPress: onEdit,
          customBorder: shape,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                SPAvatar(
                  size: 50,
                  emoji: contact.emojiAvatar,
                  initials: contact.initials,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(contact.fullName,
                          style: AppTextStyles.h4.copyWith(fontSize: 16),
                          overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text(
                          contact.relation.label,
                          style: AppTextStyles.labelSm.copyWith(color: AppColors.primaryDark),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        contact.phone,
                        style: AppTextStyles.bodySm.copyWith(color: AppColors.neutralGray2),
                      ),
                    ],
                  ),
                ),
                if (showChevron && !selected)
                  const Icon(Icons.chevron_right, color: AppColors.neutralGray2, size: 22),
                if (selected)
                  const Icon(Icons.check_circle, color: AppColors.primaryDark, size: 22),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
