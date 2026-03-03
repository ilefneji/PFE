import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/access_denied_widget.dart';
import '../../../../core/widgets/custom_loading_widget.dart';
import '../../../../core/widgets/empty_data_widget.dart';
import '../../../home/domain/services/permission_service.dart';
import '../../../home/presentation/manager/controllers/home_controller.dart';
import '../../data/models/reserve_model.dart';
import '../manager/controllers/reserve_controller.dart';
import '../widgets/reserve_card_widget.dart';

class ReservesScreen extends StatelessWidget {
  const ReservesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ReserveController>();

    return PermissionService(Get.find<HomeController>().permissionModel)
            .hasPermission('reserve_read')
        ? controller.obx(
            (data) => _buildDataWidget(data!, controller),
            onLoading: const Expanded(child: Center(child: LoadingWidget())),
            onEmpty: const Expanded(
              child: Center(
                child: EmptyDataMessage(
                  title: 'Aucune réserve trouvée',
                  subtitle: 'Veuillez ajouter une nouvelle réserve.',
                  imagePath: 'assets/images/event-cover.jpeg',
                ),
              ),
            ),
            onError: (error) => Expanded(child: Center(child: Text(error!))),
          )
        : const Expanded(
            child: AccessDeniedWidget(
              message: 'Vous n\'avez pas la permission de lire les réserves.',
            ),
          );
  }

  Widget _buildDataWidget(
          List<ReserveModel> data, ReserveController controller) =>
      Expanded(
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: ListView.separated(
            itemCount: data.length,
            itemBuilder: (context, index) {
              final reserve = data[index];
              return ReserveCardWidget(
                reserveModel: reserve,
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
