import 'package:flutter/material.dart';

import '../../config/config.dart';

class AvatarRow extends StatelessWidget {
  final List<Widget> avatars;
  final double avatarSize;
  final double infoWidgetSize;
  final Color infoWidgetColor;

  const AvatarRow({
    required this.avatars, super.key,
    this.avatarSize = 24.0,
    this.infoWidgetSize = 24.0,
    this.infoWidgetColor = Colors.blue,
  });

  @override
  Widget build(BuildContext context) {
    // Determine if the info widget should be shown
    final int avatarCount = avatars.length;
    final bool showInfoWidget = avatarCount > 3;
    final int displayedCount = showInfoWidget ? 3 : avatarCount;
    // Calculate the total width needed with consistent 3 pixels spacing
    final double totalAvatarWidth = avatarSize * displayedCount;
    const double spacing = 4.0;
    final double totalWidth = showInfoWidget
        ? totalAvatarWidth + spacing * (displayedCount - 1) + infoWidgetSize + spacing
        : totalAvatarWidth + spacing * (displayedCount - 1);

    return avatarCount == 0 ? const SizedBox.shrink(): SizedBox(
      width: totalWidth,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Display the avatars with consistent spacing
          ...List.generate(
            displayedCount,
                (index) => Row(
              children: [
                SizedBox(
                  width: avatarSize,
                  height: avatarSize,
                  child: avatars[index],
                ),
                if (index < displayedCount - 1) const SizedBox(width: spacing),
              ],
            ),
          ),
          // Add space between the last avatar and info widget if needed
          if (showInfoWidget)
            const SizedBox(width: spacing),
          if (showInfoWidget)
            Container(
              width: infoWidgetSize,
              height: infoWidgetSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.grey500.withOpacity(0.5),
                    spreadRadius: 5,
                    blurRadius: 7,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  '+${avatarCount - 3}',
                  style: AppTextStyles.lotCardStyle.copyWith(
                    color: infoWidgetColor,
                    fontSize: 9.0,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
