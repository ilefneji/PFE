import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/core.dart';
import '../../data/models/notification.dart';
import '../manager/controller/notification_controller.dart';
import '../widgets/notification_widget.dart';

class NotificationScreen extends StatelessWidget {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final NotificationController controller = Get.find<NotificationController>();

    return Scaffold(
      key: scaffoldKey,
      backgroundColor: Colors.white,
      endDrawer: CustomDrawer(),

      appBar: CustomAppBar(
        isMainMenu: true,
        title: 'Notification',
        scaffoldKey: scaffoldKey,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildMenu(controller),
          Expanded( // Ensuring the list takes the remaining space
            child: controller.obx(
                  (data) => _buildDataWidget(data!, controller),
              onLoading: const Center(child: LoadingWidget()),
              onEmpty: const Center(child: EmptyDataMessage(title: "Vous n'avez pas de notifications.")),
              onError: (error) => Center(child: Text(error!)),
            ),
          ),
          // Mark as Read button at the bottom
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              child: CustomButton(
                title: 'Marquer tout comme lu',
                onPressed: () {
                  controller.markNotificationsAsRead(context);
                },
                icon: Icons.check_circle_outline,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenu(NotificationController controller) => MenuScrollWidget(
    menuItems: const [
      'Tout',
      'Invitation',
    ],
    onItemSelected: (selectedIndex) {
      controller.selectedItem.value = selectedIndex;
      controller.filterNotificationsByType(selectedIndex);
    },
  );
}

Widget _buildDataWidget(List<NotificationModel> data, NotificationController controller) => Padding(
  padding: const EdgeInsets.symmetric(horizontal: 8.0),
  child: ListView.separated(
      itemCount: data.length,
      itemBuilder: (context, index) {
        final notificationModel = data[index];
        return NotificationWidget(
          notificationModel: notificationModel, // Assuming you need to pass the data here
        );
      },
      separatorBuilder: (BuildContext context, int index) => const SizedBox(
        height: 8,
      ),
    ),
);
