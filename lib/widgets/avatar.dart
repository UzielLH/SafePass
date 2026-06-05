import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';

/// Avatar with photo/emoji/initials fallback chain.
/// Sizes: 32/40/48/64/80/100.
class SPAvatar extends StatelessWidget {
  final double size;
  final String? photoUrl;
  final String? emoji;
  final String? initials;
  final Color background;
  final Color textColor;

  const SPAvatar({
    super.key,
    required this.size,
    this.photoUrl,
    this.emoji,
    this.initials,
    this.background = AppColors.primaryLight,
    this.textColor = AppColors.primaryDark,
  });

  @override
  Widget build(BuildContext context) {
    final radius = size / 2;
    final hasPhoto = photoUrl != null && photoUrl!.isNotEmpty;
    final emojiToShow = emoji ?? '';
    final initialsToShow = (initials ?? '').isEmpty ? '?' : initials!;

    Widget content;
    if (hasPhoto) {
      content = ClipOval(
        child: Image.network(
          photoUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _emojiOrInitials(emojiToShow, initialsToShow),
          loadingBuilder: (ctx, child, progress) {
            if (progress == null) return child;
            return _emojiOrInitials(emojiToShow, initialsToShow);
          },
        ),
      );
    } else {
      content = _emojiOrInitials(emojiToShow, initialsToShow);
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: ClipRRect(borderRadius: BorderRadius.circular(radius), child: content),
    );
  }

  Widget _emojiOrInitials(String emoji, String initials) {
    if (emoji.isNotEmpty) {
      return Center(
        child: Text(
          emoji,
          style: TextStyle(fontSize: size * 0.55),
        ),
      );
    }
    return Center(
      child: Text(
        initials,
        style: AppTextStyles.labelMd.copyWith(
          color: textColor,
          fontSize: size * 0.38,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
