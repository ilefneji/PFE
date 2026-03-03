import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../config/config.dart';
import '../../../../../core/core.dart';
import '../../../../events/data/models/event_model.dart';
import '../../../../login/data/models/user.dart';
import '../../../home.dart';

class ListUsersScreen extends StatelessWidget {
  const ListUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<UserController>();
    final Map<String, dynamic> args = Get.arguments ?? {};
    
    // Handle both ProjectModel and EventModel
    if (args['project'] != null) {
      final projectArg = args['project'];
      if (projectArg is EventModel) {
        // If it's an EventModel, use its project property
        controller.project = projectArg.project;
      } else {
        // Otherwise assume it's a ProjectModel
        controller.project = projectArg;
      }
    }
    
    if (args['listUsers'] != null) {
      controller.selectedUsers.value = args['listUsers'];
    }

    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();


    return Scaffold(
      key: scaffoldKey,
      appBar: CustomAppBar(
        isMainMenu: false,
        scaffoldKey: scaffoldKey,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Liste des parties prenantes',
              style: AppTextStyles.stepWidgetStyle.copyWith(fontSize: 18),
            ),
            const SizedBox(
              height: 20,
            ),
            buildAddButton(context),
            const SizedBox(
              height: 10,
            ),
            UserListSelected(
              userList: controller.selectedUsers,
              onSelectionChanged: (List<User?> list) {},
            ),
          ],
        ),
      ),
    );
  }

  Widget buildAddButton(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8.0),
    child: SizedBox(
      height: 40,
      width: MediaQuery.of(context).size.width,
      child: DottedBorder(
        padding: const EdgeInsets.all(5),
        radius: const Radius.circular(AppBorderRadius.large),
        color: AppColors.primaryColor,
        child: InkWell(
          onTap: () {
            Get.to(const AddUserScreen());
          },
          child: const Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.add,
                  size: 20,
                  color: AppColors.primaryColor,
                ),
                SizedBox(width: 8),
                Text(
                  'Ajouter',
                  style: AppTextStyles.uploadText,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
