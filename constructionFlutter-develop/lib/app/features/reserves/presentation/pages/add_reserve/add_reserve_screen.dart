import 'dart:io';

import 'package:constructionflutter/app/features/reserves/presentation/widgets/web_pdf_viewer.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as p;
import 'package:image_picker/image_picker.dart';

import '../../../../../config/config.dart';
import '../../../../../core/core.dart';
import '../../../../../core/widgets/access_denied_widget.dart';
import '../../../../document/presentation/pages/folder/folder_screen.dart';
import '../../../../home/domain/services/permission_service.dart';
import '../../../../home/presentation/manager/controllers/home_controller.dart';
import '../../../../home/presentation/manager/controllers/user_controller.dart';
import '../../../../login/data/models/user.dart' as user;
import '../../../../zone/presentation/pages/zone_screen.dart';
import '../../../domain/models/marker_model.dart';
import '../../manager/controllers/reserve_controller.dart';

class AddReserveScreen extends StatelessWidget {
  AddReserveScreen({super.key});

  final controller = Get.find<ReserveController>();

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic> args = Get.arguments ?? {};
    final bool isUpdate = args['isUpdate'] ?? false;
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

    return Scaffold(
      key: scaffoldKey,
      appBar: CustomAppBar(
        isMainMenu: false,
        backButtonCallback: () {}, //controller.clearData(),
        scaffoldKey: scaffoldKey,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final double screenWidth = constraints.maxWidth;
          final double padding =
              screenWidth * 0.01; // Example padding as 5% of screen width

          return PermissionService(Get.find<HomeController>().permissionModel)
              .hasPermission('reserve_update') ?  CustomStepper(
            isLoading: controller.isLoading,
            steps: [
              _step1(isUpdate, padding, context),
            ],
            onFinish: () => !isUpdate
                ? controller.addReserve(context: context)
                : controller.addReserve(context: context),
          ) : const AccessDeniedWidget(
                message:
                    "Vous n'avez pas les droits nécessaires pour accéder à cette page.",
              );
        },
      ),
    );
  }

  // Helper method to build section headers
  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4.0, bottom: 8.0, top: 8.0),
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

  CustomStepWidget _step1(
          bool isUpdate, double padding, BuildContext context) =>
      CustomStepWidget(
        key: UniqueKey(),
        subTitle: 'Détail de la reserve.',
        formKey: controller.reserveStep1FormKey,
        title: !isUpdate
            ? LanguageGlobalVar.NEW_RESERVE.tr
            : LanguageGlobalVar.UPDATE_RESERVE.tr,
        contentWidgets: [
          // Section: Informations de base
          _buildSectionHeader(context, 'Informations de base'),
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
                    hintText: LanguageGlobalVar.INPUT_RESERVE_NAME.tr,
                    label: LanguageGlobalVar.INPUT_RESERVE_NAME.tr,
                    controller: controller.nameController,
                    validator: (text) => Validators.validateNullOrEmpty(text!),
                  ),
                  SizedBox(height: padding * 0.5),

                  CustomInputField(
                    hintText: 'Localisation',
                    label: "Localisation",
                    controller: controller.locationController,
                    validator: (text) => Validators.validateNullOrEmpty(text!),
                  ),
                  SizedBox(height: padding * 0.5),
                  
                  CustomInputField(
                    isParagraph: true,
                    hintText: LanguageGlobalVar.INPUT_RESERVE_DECLARATION.tr,
                    label: LanguageGlobalVar.INPUT_RESERVE_DECLARATION.tr,
                    controller: controller.descriptionController,
                    validator: (text) => Validators.validateNullOrEmpty(text!),
                  ),
                  SizedBox(height: padding * 0.5),
                  
                  CustomDropdown(
                    hint: LanguageGlobalVar.HINT_RESERVE_PRIORITY.tr.obs,
                    label: LanguageGlobalVar.INPUT_RESERVE_PRIORITY.tr,
                    options: controller.priorityOptions,
                    onChanged: (value) {
                      if (value != null) {
                        controller.setPriority(value);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          
          // Section: Médias
          _buildSectionHeader(context, 'Preuves '),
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

                  UploadContainer(
                    text: 'Attacher une image',
                    label: 'Attacher des images',
                    context: context,
                    icon: const Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 20,
                      color: AppColors.primaryColor,
                    ),
                    onPick: (file) async {
                      if (file != null) {
                        controller.addImage(file);
                      }
                    },
                  ),
                  SizedBox(height: padding * 0.5),

                  // Display selected images
                  Obx(() => controller.images.isEmpty
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 16.0),
                            child: Text(
                              'Aucune image sélectionnée',
                              style: TextStyle(color: AppColors.grey400),
                            ),
                          ),
                        )
                      : Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            for (int i = 0; i < controller.images.length; i++)
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Stack(
                                    children: [
                                      Image.file(
                                        File(controller.images[i].path),
                                        width: 110,
                                        height: 110,
                                        fit: BoxFit.cover,
                                      ),
                                      Positioned(
                                        right: 0,
                                        top: 0,
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: Colors.black.withOpacity(0.5),
                                            borderRadius: const BorderRadius.only(
                                              bottomLeft: Radius.circular(8),
                                            ),
                                          ),
                                          child: IconButton(
                                            iconSize: 18,
                                            icon: const Icon(Icons.close, color: Colors.white),
                                            onPressed: () => controller.removeImage(i),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        )),
                  SizedBox(height: padding * 0.5),
                ],
              ),
            ),
          ),
          
          // Section: Plans et zones
          _buildSectionHeader(context, 'Plans et zones'),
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

                  UploadContainer(
                    label: 'Marquer sur un plan',
                    text: 'Marquer sur un plan',
                    context: context,
                    icon: const Icon(
                      Icons.map_outlined,
                      size: 20,
                      color: AppColors.primaryColor,
                    ),
                    onPick: (file) {},
                    onTap: () async {
                      try {
                        // Open FolderScreen for PDF file selection with selection mode enabled
                        await Get.to(() => const ZoneScreen(),
                            arguments: {'fileSelectionMode': true});

                        // Open the selected PDF with WebPDFViewer
                        final markers = await Get.to(() => WebPDFViewer(
                              initialMarkers: controller.markers,
                              pdfUrl: controller.pdfPath.value ?? '',
                            ));

                        if (markers != null) {
                          // Clear existing markers and add the new ones
                          controller.clearMarkers();
                          controller.markers.value.addAll(markers);
                          controller.update(); // Update the UI to reflect the changes

                          // Show success message
                          Get.snackbar('Succès', 'Zones ajoutées avec succès',
                              backgroundColor: Colors.green.withOpacity(0.7),
                              colorText: Colors.white);
                        }
                      } catch (e) {
                        // Handle any errors that might occur
                        print('Error in file selection process: $e');
                        Get.snackbar('Erreur',
                            'Une erreur est survenue lors de la sélection du fichier');
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  
                  // Display selected zones
                  Obx(() => controller.markers.isEmpty
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 8.0),
                            child: Text(
                              'Aucun piquet sélectionnée',
                              style: TextStyle(color: AppColors.grey400),
                            ),
                          ),
                        )
                      : Container(
                          decoration: BoxDecoration(
                            color: AppColors.grey500,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Piquets sélectionnées:',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 8),
                              for (int i = 0; i < controller.markers.length; i++)
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                                  child: Row(
                                    children: [
                                      Container(
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryColor.withOpacity(0.2),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.location_on,
                                              color: AppColors.primaryColor,
                                              size: 16,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              'Piquet ${i + 1}',
                                              style: AppTextStyles.textStyleButton
                                                  .copyWith(fontSize: 14, color: AppColors.primaryColor),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        )),
                ],
              ),
            ),
          ),
          
          // Section: Participants
       /**   _buildSectionHeader(context, 'Participants'),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppBorderRadius.small),
              side: const BorderSide(color: AppColors.grey200, width: 1),
            ),
            margin: const EdgeInsets.only(bottom: 16),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.4, // Limit height to 40% of screen
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
                      child: Text(
                        'Sélectionner les participants',
                        style: AppTextStyles.cardStyle.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.grey700,
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    Expanded(
                      child: UserListWithCheckBox(
                        key: UniqueKey(),
                        userList: Get.find<UserController>().allUserList,
                        onSelectionChanged: (List<user.User?> users) {},
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Display selected zone marker **/
        ],
      );


}
