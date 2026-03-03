import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/widgets/access_denied_widget.dart';
import '../../../../core/widgets/custom_loading_widget.dart';
import '../../../../core/widgets/empty_data_widget.dart';
import '../../../home/domain/services/permission_service.dart';
import '../../../home/presentation/manager/controllers/home_controller.dart';
import '../../data/models/lot_model.dart';
import '../manager/controllers/lot_controller.dart';
import '../widgets/lot_card_widget.dart';

class LotsScreen extends StatelessWidget {
  const LotsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<LotController>();

    return PermissionService(Get.find<HomeController>().permissionModel)
        .hasPermission('lot_read')
        ?  controller.obx(
          (data) => _buildDataWidget(data!, controller),
      onLoading: const Expanded(child: Center(child: LoadingWidget())),
      onEmpty: const Expanded(child: Center(child: EmptyDataMessage(
        title: 'Aucun lot trouvé',
        subtitle: 'Veuillez ajouter un lot pour commencer votre travail.',
        imagePath: 'assets/images/lot-cover.jpeg',
      ))),
      onError: (error) => Expanded(child: Center(child: Text(error!))),
    ) : const Expanded(
      child: AccessDeniedWidget(
        message: 'Vous n\'avez pas la permission de lire les lots.',
      ),
    );
  }

  Widget _buildDataWidget(List<LotModel> data, LotController controller) => Expanded(
    child:   ListView.separated(
      itemCount: data.length,
      itemBuilder: (context, index) {
        final lot = data[index];
        return LotCardWidget(
          lot: lot,

        );
      },
      separatorBuilder: (BuildContext context, int index) => const SizedBox(
        height: 8,
      ),
    ) ,
  );
}
