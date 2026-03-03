import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/widgets/access_denied_widget.dart';
import '../../../../../core/widgets/custom_loading_widget.dart';
import '../../../../../core/widgets/empty_data_widget.dart';
import '../../../../home/domain/services/permission_service.dart';
import '../../../../home/presentation/manager/controllers/home_controller.dart';
import '../../../data/models/event_model.dart';
import '../../../data/models/control_rapport_model.dart';
import '../../../data/models/pv_model.dart';
import '../../manager/controllers/pv_controller.dart';
import '../../manager/controllers/rapport_event_controller.dart';
import '../../widgets/event_rapport_widget.dart';
import '../../widgets/process_verbal_widget.dart';

class ProcesVerbalScreen extends StatelessWidget {
  final EventModel? eventModel;

  const ProcesVerbalScreen({super.key, this.eventModel});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PVController>();
    controller.usersList = Get.find<HomeController>().projectModel.userProjects?.map((e) => e.user).toList();

    return PermissionService(Get.find<HomeController>().permissionModel)
            .hasPermission('pv_read')
        ? controller.obx(
            (data) => _buildDataWidget(data!, controller),
            onLoading: const Center(child: LoadingWidget()),
            onEmpty: const Center(
              child: EmptyDataMessage(
                  title:
                      'Veuillez créer un nouveau Procès-Verbal.',
                ),
              ),
            onError: (error) => Center(child: Text(error!)),
          )
        : const Center(
            child: AccessDeniedWidget(
              message:
                  'Vous n\'avez pas la permission de lire les Procès-Verbal.',
            ),
          );
  }

  Widget _buildDataWidget(List<PvModel> data, PVController controller) =>
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0),
        child: SizedBox(
          // Provide a fixed height to avoid the unbounded height issue
          height: 500, // Adjust this value based on your needs
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            // Disable scrolling in this list
            itemCount: data.length,
            itemBuilder: (context, index) {
              final pv = data[index];
              return ProcessVerbalCard(pv: pv);
            },
            separatorBuilder: (BuildContext context, int index) =>
                const SizedBox(
              height: 8,
            ),
          ),
        ),
      );
}
