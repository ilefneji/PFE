import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/routes/app_routes.dart';
import '../../../../../core/widgets/access_denied_widget.dart';
import '../../../../../core/widgets/custom_appbar.dart';
import '../../../../../core/widgets/custom_loading_widget.dart';
import '../../../../../core/widgets/empty_data_widget.dart';
import '../../../../home/domain/services/permission_service.dart';
import '../../../../home/presentation/manager/controllers/home_controller.dart';
import '../../../data/models/document_model.dart';
import '../../../data/models/folder_model.dart';
import '../../manager/controllers/folder_controller.dart';
import '../../widgets/float_button_widget.dart';
import '../../widgets/folder_card_widget.dart';

class FolderScreen extends StatelessWidget {
  final bool pdfSelectionMode;

  const FolderScreen({this.pdfSelectionMode = false, super.key});

  @override
  Widget build(BuildContext context) {
    final FolderController controller = Get.find<FolderController>();
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

    // Check if we're in selection mode from route arguments
    final routeArgs = Get.arguments;
    final bool fileSelectionMode =
        routeArgs != null && routeArgs['fileSelectionMode'] == true;
    controller.fileSelectionMode = fileSelectionMode;
    return Scaffold(
      key: scaffoldKey,
      appBar: CustomAppBar(
        scaffoldKey: scaffoldKey,
        title: 'Documents',
      ),
      backgroundColor: Colors.white,
      body:  PermissionService(Get.find<HomeController>().permissionModel)
          .hasPermission('document_read')
          ? GetBuilder<FolderController>(
        builder: (controller) => controller.obx(
          (data) => _buildDataWidget(data!, controller, fileSelectionMode),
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
        ),
      ) : const Center(
        child: AccessDeniedWidget(
          message:
              "Vous n'avez pas la permission d'accéder à cette fonctionnalité.",
        ),
      ),
      floatingActionButton: const CustomExpandableFloatButton(
        newFilePath: AppRoutes.ADD_FILE,
        newFolderPath: AppRoutes.ADD_FOLDER,
        idFolder: null,
        slug: 'document',
      ),
    );
  }
}

Widget _buildDataWidget(List<DocumentModel> data, FolderController controller,
        bool fileSelectionMode) =>
    Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: ListView.separated(
              itemCount: data.length,
              itemBuilder: (context, index) {
                final documentModel = data[index];
                return FolderCardWidget(
                  folderModel: FolderModel(
                    id: documentModel.id,
                    name: documentModel.name,
                    createdAt: documentModel.createdAt,
                    updatedAt: documentModel.updatedAt,
                    subfolders: documentModel.subfolders,
                    files: documentModel.files,
                    count: Count(
                        files: documentModel.fileCount,
                        children: documentModel.subfolderCount),
                  ),
                  // Pass the selection mode to the folder card
                );
              },
              separatorBuilder: (BuildContext context, int index) =>
                  const SizedBox(
                height: 8,
              ),
            )

    );
