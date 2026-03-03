import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../config/config.dart';

class HeaderCardWidget extends StatelessWidget {
  final Function? onDelete;
  final Function? onUpdate;

  const HeaderCardWidget({super.key, this.onDelete, this.onUpdate});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: -10,
      right: -3,
      child: IconButton(
        icon: SvgPicture.asset(
          AppImages.moreIcon,
          height: 20,
          width: 20,
        ),
        onPressed: () {
          showCustomPopupMenu(context);
        },
      ),
    );
  }

  void showCustomPopupMenu(BuildContext context) {
    final RenderBox button = context.findRenderObject() as RenderBox;
    final Offset buttonPosition = button.localToGlobal(Offset.zero);
    final double buttonWidth = button.size.width;
    final double buttonHeight = button.size.height;

    final double menuX = buttonPosition.dx;
    final double menuY = buttonPosition.dy + buttonHeight;

    showMenu(
      context: context,
      position: RelativeRect.fromLTRB(
        menuX,
        menuY,
        menuX + buttonWidth,
        menuY + buttonHeight,
      ),
      items: [
        _menuItem(context, 'Modifier', Icons.edit, () {
          if (onUpdate != null) onUpdate!();
        }),
        _menuItem(context, 'Supprimer', Icons.delete, () {
          if (onDelete != null) onDelete!();
        }),
      ],
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppBorderRadius.medium),
      ),
      elevation: 0.0,


    );
  }

  PopupMenuItem _menuItem(BuildContext context, String name, IconData icon, void Function() onTap) => PopupMenuItem(
      value: 0,
      child: InkWell(
        onTap: () async {
          Navigator.pop(context); // Close the popup menu after executing the action
          Timer(const Duration(milliseconds: 5), () {
            onTap();
          });
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(
              icon,
              color: AppColors.primaryColor, // Change icon color
              size: 15, // Change icon size
            ),
            Text(name, style: AppTextStyles.appBarStyle.copyWith(fontSize: 10)),
          ],
        ),
      ),
    );
}
