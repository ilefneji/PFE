import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/routes/app_routes.dart';
import '../../../../../core/widgets/access_denied_widget.dart';
import '../../../../../core/widgets/custom_appbar.dart';
import '../../../../../core/widgets/custom_float_button.dart';
import '../../../../../core/widgets/custom_loading_widget.dart';
import '../../../../../core/widgets/empty_data_widget.dart';
import '../../../../home/domain/services/permission_service.dart';
import '../../../../home/presentation/manager/controllers/home_controller.dart';
import '../../../data/models/file_model.dart';
import '../../manager/controllers/file_controller.dart';
import '../../manager/controllers/folder_controller.dart';
import '../../widgets/file_card_widget.dart';

class FileScreen extends StatelessWidget {
  const FileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final FileController controller = Get.find<FileController>();

    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    return Scaffold(
      key: scaffoldKey,
      appBar: CustomAppBar(
        scaffoldKey: scaffoldKey,
        title: Get.find<FolderController>()
            .nameFolder, // Use null-aware operator here
      ),
      backgroundColor: Colors.white,
      body: PermissionService(Get.find<HomeController>().permissionModel)
              .hasPermission('document_read')
          ? controller.obx(
              (data) => _buildDataWidget(data!, controller),
              onLoading: const Center(
                child: LoadingWidget(),
              ),
              onEmpty: const Center(
                child: EmptyDataMessage(
                  title:
                      'Veuillez utiliser le bouton « + » dans le coin inférieur droit pour créer un nouveau dossier.',
                ),
              ),
              onError: (error) => Center(
                child: Text(error!),
              ),
            )
          : const Center(
              child: AccessDeniedWidget(
                message:
                    "Vous n'avez pas la permission d'accéder à cette fonctionnalité.",
              ),
            ),
      floatingActionButton: const CustomFloatButton(
        slug: 'document',
        name: 'Fichier',
        path: AppRoutes.ADD_FILE,
      ),
    );
  }
}

Widget _buildDataWidget(List<FileModel> data, FileController controller) =>
    Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0),
      child: ListView.separated(
        itemCount: data.length,
        itemBuilder: (context, index) {
          final fileModel = data[index];
          return FileCardWidget(
            fileModel: fileModel,
          );
        },
        separatorBuilder: (BuildContext context, int index) => const SizedBox(
          height: 8,
        ),
      ),
    );
