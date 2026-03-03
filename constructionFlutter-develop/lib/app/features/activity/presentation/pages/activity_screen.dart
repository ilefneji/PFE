import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/core.dart';
import '../../../../core/widgets/access_denied_widget.dart';
import '../../../home/domain/services/permission_service.dart';
import '../../../home/presentation/manager/controllers/home_controller.dart';
import '../../data/models/activity.dart';
import '../manager/controllers/activity_controller.dart';
import '../widgets/activity_card_widget.dart';

class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ActivityController>();

    return controller.obx(
      (data) => _buildDataWidget(data!, controller),
      onLoading: const Expanded(child: Center(child: LoadingWidget())),
      onEmpty: const Expanded(
        child: Center(
          child: EmptyDataMessage(
            title: 'Aucune activité trouvée',
            subtitle: 'Veuillez sélectionner les activités de controle.',
            imagePath: 'assets/images/activity-cover.jpeg',
          ),
        ),
      ),
      onError: (error) => Expanded(child: Center(child: Text(error!))),
    );
  }

  Widget _buildDataWidget(List<ActivityModel> data, ActivityController controller) => Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
          child: PermissionService(Get.find<HomeController>().permissionModel)
              .hasPermission('read_activity')
              ?  ListView.separated(
            itemCount: data.length,
            itemBuilder: (context, index) {
              final activity = data[index];
              return  ActivityCardWidget(
                activityModel: activity,

                  );
            },
            separatorBuilder: (BuildContext context, int index) => const SizedBox(
              height: 8,
            ),
          ) : const AccessDeniedWidget(
                message:
                    "Vous n'avez pas la permission d'accéder à cette fonctionnalité.",
        ),
        ),
      );
}
