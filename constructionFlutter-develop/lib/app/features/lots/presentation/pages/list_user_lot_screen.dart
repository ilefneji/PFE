import 'package:constructionflutter/app/core/core.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/config.dart';
import '../../../home/home.dart';
import '../../../login/data/models/user.dart';
import '../manager/controllers/lot_controller.dart';
import 'add_user_lot_screen.dart';

class ListUsersLotScreen extends StatelessWidget {
  const ListUsersLotScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final LotController controller = Get.find<LotController>();

    final Map<String, dynamic> args = Get.arguments ?? {};
    if (args['lot'] != null) {
      controller.lot?.value = args['lot'];
    }
    if (args['listUsers'] != null) {
      controller.selectedUsers.value = args['listUsers'];
    }

    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

    return Scaffold(
      key: scaffoldKey,
      appBar: CustomAppBar(
        scaffoldKey: scaffoldKey,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Assigner des parties prenantes',
              style: AppTextStyles.stepWidgetStyle.copyWith(fontSize: 18),
            ),
            const SizedBox(height: 20),
            Expanded(
                child: UserListWithCheckBox(
              userList: Get.find<HomeController>()
                      .projectList
                      .firstWhere(
                        (p) => p.id == Get.find<HomeController>().projectModel.id,
                        orElse: () => Get.find<HomeController>().projectModel,
                      )
                      .userProjects
                      ?.map((e) => e.user)
                      .where((user) => user != null)
                      .toList() ??
                  [],
              preSelectedUsers: controller.lot?.value.userProjects?.map((e) => e.user).where((user) => user != null).toList() ?? [],
              onSelectionChanged: (List<User?> users) {
                controller.selectedUsers.value = users;
              },
            )),
            const SizedBox(height: 10),
            CustomButton(
                isLoading: controller.isLoading,
                onPressed: () {
                  controller.updateProjectStakeholders(context);
                },
                title: 'Terminer'),
          ],
        ),
      ),
    );
  }

  Widget buildAddButton(BuildContext context, LotController controller) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: SizedBox(
          height: 40,
          width: MediaQuery.of(context).size.width,
          child: DottedBorder(
            padding: const EdgeInsets.all(5),
            radius: const Radius.circular(AppBorderRadius.large),
            color: AppColors.primaryColor,
            child: InkWell(
              onTap: () async {
                final user = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AddUserLotScreen(),
                  ),
                );

                // Handle the returned user data
                if (user != null) {
                  controller.selectedUsers.add(user);
                }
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
