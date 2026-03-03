import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../config/config.dart';
import '../../../../../core/core.dart';
import '../../../../../core/widgets/access_denied_widget.dart';
import '../../../../home/domain/services/permission_service.dart';
import '../../../../home/presentation/manager/controllers/home_controller.dart';
import '../../manager/controllers/folder_controller.dart';

class AddFolderScreen extends StatelessWidget {
  AddFolderScreen({super.key});

  final controller = Get.find<FolderController>();

  // Helper method to build section headers
  Widget _buildSectionHeader(BuildContext context, String title) => Padding(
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
          final double padding = screenWidth * 0.01; // Example padding as 5% of screen width

          return PermissionService(Get.find<HomeController>().permissionModel)
              .hasPermission('document_update') ?  CustomStepper(
            isLoading: controller.isLoading,
            steps: [_step1(isUpdate, padding, context),],
            onFinish: () => !isUpdate ? controller.addFolder(context: context) : null,
          ) : const AccessDeniedWidget(
                message: "Vous n'avez pas les droits nécessaires pour accéder à cette page.",
              );
        },
      ),
    );
  }

  CustomStepWidget _step1(bool isUpdate, double padding, BuildContext context) => CustomStepWidget(
    key: UniqueKey(),
    subTitle: "Détail du dossier.",
    formKey: controller.step1FormKey,
    title: !isUpdate ? 'Créer un nouveau dossier.' : 'Modifier un dossier existant.',
    contentWidgets: [
      // Section: Informations du dossier
      _buildSectionHeader(context, 'Informations du dossier'),
      Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppBorderRadius.small),
          side: const BorderSide(color: AppColors.grey200, width: 1),
        ),
        margin: const EdgeInsets.only(bottom: 16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomInputField(
                hintText: LanguageGlobalVar.INPUT_FOLDER_NAME.tr,
                label: LanguageGlobalVar.INPUT_FOLDER_NAME.tr,
                controller: controller.folderNameController,
                validator: (text) => Validators.validateNullOrEmpty(text!),
              ),
              SizedBox(height: padding * 0.5),
              Text(
                'Le dossier sera créé dans l\'emplacement actuel.',
                style: TextStyle(
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                  color: AppColors.grey600,
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );

}
