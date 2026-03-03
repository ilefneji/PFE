import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../../../config/config.dart';
import '../../../../core/core.dart';
import '../../data/models/notification.dart';
import '../../notification.dart';

class NotificationWidget extends StatelessWidget {
  final NotificationModel notificationModel;

  const NotificationWidget({required this.notificationModel, super.key});

  @override
  Widget build(BuildContext context) {
    final NotificationController notificationController = Get.find<NotificationController>();

    return DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppBorderRadius.medium),
          color: AppColors.greyCard,
        ),
        child: Padding(
          padding: const EdgeInsets.only(
            left: 15,

            top: 10,
            bottom: 10,
            right: 15, // responsive right padding
          ),
          child: Column(
            children: [
              _buildProjectRow(context),
              _bodyWidget(context,notificationController),
            ],
          ),
        ),
      );
  }

  Widget _buildProjectRow(BuildContext context) => Stack(
        children: [
          const Row(
            children: [
              Expanded(
                child: Text(
                  'Notification',
                  style: AppTextStyles.cardStyle,
                  overflow: TextOverflow.ellipsis, // Prevent overflow if text is too long
                ),
              ),
            ],
          ),
          Positioned(
            top: -10,
            right: -3,
            child: IconButton(
              icon: SvgPicture.asset(
                AppImages.moreIcon,
                height: 20,
                width: 20,
              ),
              onPressed: () {
                // Add your onPressed logic here
              },
            ),
          ),
        ],
      );

  Widget _bodyWidget(BuildContext context, NotificationController notificationController) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          Text(
            notificationModel.message ?? '',
            style: AppTextStyles.activityCardStyle,
            overflow: TextOverflow.visible,
          ),
          const SizedBox(height: 8),
          _buildActionButtons(context, notificationController),
          const SizedBox(height: 5),
          Text(
            timeago.format(notificationModel.createdAt!, locale: 'fr'),
            style: AppTextStyles.activityCardStyle,
          ),
        ],
      );
      
  Widget _buildActionButtons(BuildContext context, NotificationController notificationController) {
    // First check notification status
    if (notificationModel.status == 'accepted') {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.15),
                borderRadius: BorderRadius.circular(AppBorderRadius.medium),
                border: Border.all(color: Colors.green.withOpacity(0.5), width: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.check_circle,
                    color: Colors.green,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Accepté',
                    style: AppTextStyles.activityCardStyle.copyWith(
                      color: Colors.green,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    } else if (notificationModel.status == 'rejected') {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.15),
                borderRadius: BorderRadius.circular(AppBorderRadius.medium),
                border: Border.all(color: Colors.red.withOpacity(0.5), width: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.cancel,
                    color: Colors.red,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Refusé',
                    style: AppTextStyles.activityCardStyle.copyWith(
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
    
    // If status is not accepted or rejected (pending or null), show action buttons based on entity type
    switch (notificationModel.entity) {
      case 'project':
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: CustomButton(
                hasBorder: true,
                color: Colors.white,
                title: 'Refuser',
                onPressed: () {
                  notificationController.rejectProjectInvite(notificationModel.entityId!, context);
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: CustomButton(
                title: 'Accepter',
                onPressed: () {
                  notificationController.acceptProjectInvite(notificationModel.entityId!, context);
                },
              ),
            ),
          ],
        );
      // Add more cases for different entity types as needed

      default:
        // Default buttons for unknown entity types
        return SizedBox.shrink();
    }
  }
}
/**
 Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: CustomButton(
                title: 'Voir',
                onPressed: () {
                  // Generic action for unknown entity types
                },
              ),
            ),
          ],
        ); */