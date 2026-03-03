import 'package:badges/badges.dart' as badges;
import 'package:constructionflutter/app/core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../config/config.dart';
import '../../features/notification/notification.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final bool isMainMenu;
  final String? title;
  final VoidCallback? backButtonCallback;
  final GlobalKey<ScaffoldState> scaffoldKey;

  const CustomAppBar({
    required this.scaffoldKey,
    this.isMainMenu = false,
    super.key,
    this.title,
    this.backButtonCallback,
  });

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery
        .of(context)
        .size
        .width;

    return AppBar(
      scrolledUnderElevation: 0,
      backgroundColor: Colors.white,
      elevation: 0,
      leadingWidth: screenWidth,
      // Full-width leading section
      leading: isMainMenu ? _buildMainMenuLeading() : _buildBackButtonLeading(),
      automaticallyImplyLeading: false,
      // this will hide Drawer hamburger icon
      actions: const [
        SizedBox.shrink(),
      ],
    );
  }

  /// Builds the leading widget when the app bar is in the main menu state.
  Widget _buildMainMenuLeading() =>
      Row(
        children: [
          const SizedBox(width: 15),
          SvgPicture.asset(
            getImagePath(title ?? ''),
            height: 30,
            width: 30,
            color: AppColors.primaryColor,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title ?? '',
              style: AppTextStyles.appBarStyle,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const Spacer(),
          _buildNotificationIcon(),
          const SizedBox(width: 15),
          _buildSettingsIcon(),
          const SizedBox(width: 15),
        ],
      );

  /// Builds the leading widget when the app bar has a back button.
  Widget _buildBackButtonLeading() =>
      Row(
        children: [
          IconButton(
            icon: SvgPicture.asset(
              AppImages.backIcon,
              height: 15,
              width: 15,
            ),
            onPressed: () {
              Get.back();
              backButtonCallback?.call(); // Safely call the callback if provided
            },
          ),
          Text(
            title ?? '',
            style: AppTextStyles.appBarStyle,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ],
      );

  /// Builds the notification icon with a badge.
  Widget _buildNotificationIcon() =>
      InkWell(
        onTap: () {
          Get.find<NotificationController>().getAllNotificationByUserId();

          Get.toNamed(AppRoutes.NOTIFICATION);
        },
        child: badges.Badge(
          position: badges.BadgePosition.topEnd(top: -4, end: -5),
          badgeContent: Obx(() => Text(
              Get
                  .find<NotificationController>()
                  .nbNotifications
                  .value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 8,
              ),
            )),
          child: const Icon(Icons.notifications_none_outlined),
        ),
      );

  /// Builds the settings icon with a tap gesture to toggle the drawer.
  Widget _buildSettingsIcon() =>
      SizedBox(
        width: 30,
        height: 30,
        child: GestureDetector(
          onTap: () {
            if (scaffoldKey.currentState?.isDrawerOpen == true) {
              scaffoldKey.currentState?.openEndDrawer();
            } else {
              scaffoldKey.currentState?.openEndDrawer();
            }
          },
          child: const Icon(Icons.settings),
        ),
      );

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

/// Returns the appropriate image path based on the title.
String getImagePath(String title) {
  switch (title) {
    case 'Acceuil':
      return AppImages.homeIcon;
    default:
      return AppImages.moreIcon;
  }
}
