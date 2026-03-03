import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/widgets/custom_appbar.dart';
import '../../../../../core/widgets/select_user_widget.dart';
import '../../../../home/home.dart';
import '../../../../login/data/models/user.dart';
import '../../manager/controllers/rapport_event_controller.dart';

class SelectUsersListControlRapport extends StatelessWidget {
  const SelectUsersListControlRapport({super.key});

  @override
  Widget build(BuildContext context) {
    final scaffoldKey = GlobalKey<ScaffoldState>();
    final screenHeight = MediaQuery.of(context).size.height;

    return SafeArea(
      child: Scaffold(
        key: scaffoldKey,
        appBar: CustomAppBar(
          scaffoldKey: scaffoldKey,
          title: '', // More meaningful title
        ),
        backgroundColor: Colors.white,
        body: Padding(
          padding: const EdgeInsets.all(16.0), // Added padding for spacing
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Sélectionner les participants présents',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height - 40, // Set your desired maximum height
                  ),
                  child:UserListWithCheckBox(
                    userList: Get.find<HomeController>().projectModel.userProjects?.map((e) => e.user).toList() ?? [],
                    preSelectedUsers: Get.find<RapportEventController>().usersList?.where((element) =>
                        Get.find<RapportEventController>().usersDataList
                            .where((e) => e['status'] == 'present') // Filter for "present" status
                            .map((e) => e['id']) // Extract IDs
                            .contains(element?.id), // Check if the element ID exists in the filtered IDs
                    ).toList() ?? [],

                    onSelectionChanged: (List<User?> selectedUsers) {
                      final pvController = Get.find<RapportEventController>();

                      // Create a set of currently selected user IDs for easier comparison
                      final selectedUserIds = selectedUsers.where((user) => user != null).map((user) => user!.id).toSet();

                      // Iterate through the entire usersDataList
                      for (var user in pvController.usersDataList) {
                        final userId = user['id'];
                        if (userId != null) {
                          // Check if the user is in the selected list
                          final isSelected = selectedUserIds.contains(userId);
                          pvController.updateUserStatus(userId, isSelected);
                        }
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
