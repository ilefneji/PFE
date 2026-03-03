import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../../config/config.dart';
import '../../../../core/widgets/scroll_menu.dart';
import '../manager/controllers/subscription_controller.dart';
import '../pages/subscription_details_screen.dart';

class SubscriptionCardWidget extends StatelessWidget {
  const SubscriptionCardWidget({super.key});
  
  // Get the controller using lazy initialization
  SubscriptionController get controller => Get.find<SubscriptionController>();

  // Builds individual subscription item cards with an icon, title, and optional notification bubble
  Widget _buildSubscriptionItem({
    required String iconPath,
    required String title,
    required String status,
    required double screenWidth,
    RxInt? notificationCount,
  }) => Material(
    color: Colors.transparent,
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => Get.to(
        () => SubscriptionDetailScreen(title: title, status: status),
        transition: Transition.rightToLeft,
        duration: const Duration(milliseconds: 250),
      ),
      child: Ink(
        height: 56,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.greyCard,
              Colors.white,
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.black.withOpacity(0.05)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
          child: Row(
            children: [
              SvgPicture.asset(
                iconPath,
                width: screenWidth * 0.06,
                height: screenWidth * 0.06,
              ),
              SizedBox(width: screenWidth * 0.03),
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.activityCardStyle.copyWith(
                    color: Colors.black,
                    fontSize: screenWidth * 0.04,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (notificationCount != null)
                Obx(() => _buildNotificationBadge(notificationCount.value)),
              const SizedBox(width: 12),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: screenWidth * 0.05,
                color: Colors.grey.shade600,
              ),
            ],
          ),
        ),
      ),
    ),
  );

  // Builds the notification badge if there are pending payments
  Widget _buildNotificationBadge(int count) => Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: AppColors.danger,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: [
            BoxShadow(
              color: AppColors.danger.withOpacity(0.35),
              offset: const Offset(0, 2),
              blurRadius: 4,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Center(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
            child: Text(
              count.toString(),
              key: ValueKey(count),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return SizedBox(
      width: screenWidth,
      height: screenHeight,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Tab menu for switching between payment sections
            MenuScrollWidget(
              onItemSelected: (selectedItem) => 
                  controller.selectedItemSubscription.value = selectedItem,
              menuItems: const ['Paiements en attente', 'Historique des paiements'],
            ),
            SizedBox(height: screenWidth * 0.04),
            // Display the selected subscription screen based on tab selection
            Expanded(
              child: _buildSelectedScreen(controller),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectedScreen(SubscriptionController controller) => Obx(() {
        final int selectedIndex = controller.selectedItemSubscription.value;
        
        // Map the selected index to the appropriate subscription screen
        switch (selectedIndex) {
          case 0:
            return const SubscriptionDetailScreen(
              title: 'Paiements en attente',
              status: 'unpaid',
            );
          case 1:
            return const SubscriptionDetailScreen(
              title: 'Historique de paiements',
              status: 'paid',
            );
          default:
            return const SizedBox.shrink();
        }
      });
}
