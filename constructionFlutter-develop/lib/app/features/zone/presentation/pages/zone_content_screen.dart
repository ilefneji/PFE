import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/core.dart';
import '../../../../core/widgets/access_denied_widget.dart';
import '../../../home/domain/services/permission_service.dart';
import '../../../home/presentation/manager/controllers/home_controller.dart';
import '../../data/models/zone_model.dart';
import '../manager/controllers/zone_controller.dart';
import '../widgets/zone_card_widget.dart';

class ZoneContentScreen extends StatelessWidget {
  const ZoneContentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ZoneController>();

    return PermissionService(Get.find<HomeController>().permissionModel)
            .hasPermission('zone_read')
        ? controller.obx(
            (data) => _buildDataWidget(data!, controller),
            onLoading: const Expanded(child: Center(child: LoadingWidget())),
            onEmpty: const Expanded(
                child: Center(
                    child: EmptyDataMessage(
              title:
                  'Aucune Plan disponible. Veuillez ajouter un plan.',
            ))),
            onError: (error) => Expanded(child: Center(child: Text(error!))),
          )
        : const Expanded(
            child: AccessDeniedWidget(
              message: "Vous n'avez pas la permission de lire les plans.",
            ),
          );
  }

  Widget _buildDataWidget(List<ZoneModel> data, ZoneController controller) =>
      Expanded(
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: ListView.separated(
            itemCount: data.length,
            itemBuilder: (context, index) {
              final zone = data[index];
              return ZoneCardWidget(
                zoneModel: zone,
              );
            },
            separatorBuilder: (BuildContext context, int index) =>
                const SizedBox(
              height: 8,
            ),
          ),
        ),
      );
}
