import 'package:constructionflutter/app/features/home/presentation/pages/add-project/select_map_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../../config/config.dart';
import '../../../../../core/core.dart';
import '../../../../../core/widgets/access_denied_widget.dart';
import '../../../../home/domain/services/permission_service.dart';
import '../../../../home/presentation/manager/controllers/home_controller.dart';
import '../../../../login/data/models/user.dart';
import '../../../../lots/presentation/manager/controllers/lot_controller.dart';
import '../../manager/controllers/activity_controller.dart';

class AddActivityScreen extends StatelessWidget {
  AddActivityScreen({
    super.key,
  });

  final controller = Get.find<ActivityController>();

  // Helper method to build section headers
  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4.0, bottom: 8.0, top: 16.0),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 16,
            decoration: BoxDecoration(
              color: AppColors.primaryColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.grey800,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic> args = Get.arguments ?? {};
    final bool isUpdate = args['isUpdate'] ?? false;
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

    return Scaffold(
      key: scaffoldKey,
      appBar: CustomAppBar(
        backButtonCallback: () {}, //controller.clearData(),
        scaffoldKey: scaffoldKey,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final double screenWidth = constraints.maxWidth;
          final double padding =
              screenWidth * 0.01; // Example padding as 5% of screen width

          return PermissionService(Get.find<HomeController>().permissionModel)
                  .hasPermission('activity_update')
              ? CustomStepper(
                  isLoading: controller.isLoading,
                  steps: [
                    _step1(isUpdate, padding, context),
                  ],
                  onFinish: () => isUpdate
                      ? controller.updateActivity(
                          context: context,
                        )
                      : controller.addActivity(context: context),
                )
              : const AccessDeniedWidget(
                  message:
                      "Vous n'avez pas la permission d'accéder à cette fonctionnalité.",
                );
        },
      ),
    );
  }


  CustomStepWidget _step1(
          bool isUpdate, double padding, BuildContext context) =>
      CustomStepWidget(
        key: UniqueKey(),
        subTitle: 'Sélectionner les catégories de tâche',
        formKey: controller.step2FormKey,
        title: !isUpdate
            ? 'Créer une nouvelle activité.'
            : 'Modifier une nouvelle activité.',
        contentWidgets: [
          // Section: Catégories de tâche
          _buildSectionHeader(context, 'Catégories de tâche'),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppBorderRadius.small),
              side: const BorderSide(color: AppColors.grey200, width: 1),
            ),
            margin: const EdgeInsets.only(bottom: 16),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height -
                      120, // Adjusted for card padding
                ),
                child: CustomExpansionTile(
                  tasks: controller.tasks,
                  selectList: controller.taskControlsIds,
                  // Pass the pre-selected task control IDs
                  onSelectionChanged: (List<int> selectedIds) {
                    controller.taskControlsIds = selectedIds;
                  },
                ),
              ),
            ),
          ),
        ],
      );


}
