
import 'package:constructionflutter/app/features/home/presentation/pages/add-project/select_map_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../config/app_colors.dart';
import '../../../../../config/app_raduis.dart';
import '../../../../../config/app_text_styles.dart';
import '../../../../../core/core.dart';
import '../../../../../core/helpers/helpers.dart';
import '../../../../../core/widgets/access_denied_widget.dart';
import '../../../../../core/widgets/custom_avatar_widget.dart';
import '../../../../../core/widgets/custom_avatars_list.dart';
import '../../../../../core/widgets/custom_button.dart';
import '../../../../../core/widgets/list_file_upload_widget.dart';
import '../../../../../core/widgets/upload_widget.dart';
import '../../../../home/domain/services/permission_service.dart';
import '../../../../home/presentation/manager/controllers/home_controller.dart';
import '../../manager/controllers/event_controller.dart';
import '../../manager/controllers/pv_controller.dart';
import '../../widgets/dotted_border_with_text_widget.dart';
import 'list_users_pv_screen.dart';

class AddProcessVerbalScreen extends StatelessWidget {
  AddProcessVerbalScreen({super.key});

  final controller = Get.find<PVController>();
  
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
    controller
        .populateUserDataList(); // Populate the user data list when the widget is initialized
    controller.pvLocationController.text =
        Get.find<HomeController>().projectModel.localisation ?? '';
    controller.pvNameController.text = Get.find<EventController>().nameEvent ?? '';

    return Scaffold(
      key: scaffoldKey,
      appBar: CustomAppBar(
        backButtonCallback: () {}, // controller.clearData(),
        scaffoldKey: scaffoldKey,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final double screenWidth = constraints.maxWidth;
          final double padding =
              screenWidth * 0.01; // Example padding as 5% of screen width

          return  PermissionService(Get.find<HomeController>().permissionModel)
              .hasPermission('pv_update') ?  CustomStepper(
            isLoading: controller.isLoading,
            steps: [
              _step1(isUpdate, padding, context),
            ],
            onFinish: () =>
                !isUpdate ? controller.addPv(context: context) : null,
          ) : const AccessDeniedWidget(
            message:
                "Vous n'avez pas les droits nécessaires pour accéder à cette page.",
          );
        },
      ),
    );
  }

  CustomStepWidget _step1(
          bool isUpdate, double padding, BuildContext context) =>
      CustomStepWidget(
        key: UniqueKey(),
        subTitle: 'Détail du Procès Verbal',
        formKey: controller.step1FormKey,
        title: !isUpdate
            ? LanguageGlobalVar.NEW_PV.tr
            : LanguageGlobalVar.UPDATE_PV.tr,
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
                    label: LanguageGlobalVar.HINT_PV_TITLE.tr,
                    controller: controller.pvNameController,
                    validator: (text) => Validators.validateNullOrEmpty(text!),
                  ),
                  SizedBox(height: padding * 0.5),
                  
                  InkWell(
                    onTap: () async {
                      final selectedLocation =
                          await Get.to(() => const SelectMapScreen());
                      if (selectedLocation != null &&
                          selectedLocation['name'] != null) {
                        controller.pvLocationController.text = selectedLocation['name'];
                      }
                    },
                    child: CustomInputField(
                      label: LanguageGlobalVar.HINT_PV_LOCATION.tr,
                      suffixIcon: Icons.location_on,
                      controller: controller.pvLocationController,
                      validator: (text) => Validators.validateNullOrEmpty(text!),
                      enabled: false,
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Section: Participants
          _buildSectionHeader(context, 'Participants'),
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
                  Obx(() {
                    if (controller.usersDataList.isNotEmpty) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildAttendanceRow('Liste des participants présents',
                              controller, AppColors.primaryColor, 'present'),
                          SizedBox(height: padding * 0.5),
                          _buildAttendanceRow('Liste des participants absents',
                              controller, const Color(0xffEF4444), 'absent'),
                        ],
                      );
                    } else {
                      return Container();
                    }
                  }),
                  SizedBox(height: padding * 0.5),
                  DottedBorderWithText(
                    title: controller.usersDataList.isNotEmpty
                        ? ''
                        : 'Liste des participants présents',
                    buttonText: controller.usersDataList.isNotEmpty
                        ? 'Modifier la présence'
                        : 'Faire la présence',
                    icon: Icons.person_add_alt_1,
                    onTap: () {
                      Get.to(() => const SelectUsersListPv());
                    },
                  ),
                ],
              ),
            ),
          ),
          
          // Section: Commentaires
          _buildSectionHeader(context, 'Commentaires'),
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
                  // Display all additional comment fields
                  Obx(() => Column(
                        children: List.generate(
                            controller.commentControllers.length,
                            (index) => Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: Obx(() {
                                              // Check if this comment has associated images
                                              final hasAssociatedImage = controller
                                                  .listCommentIds
                                                  .any((item) =>
                                                      item['commentId'] == index &&
                                                      item['images'] != null &&
                                                      (item['images'] as List)
                                                          .isNotEmpty);
        
                                              return CustomInputField(
                                                label:
                                                    'Commentaire ${index + 1}${hasAssociatedImage ? ' 📷' : ''}',
                                                controller: controller
                                                    .commentControllers[index],
                                                isParagraph: true,
                                              );
                                            }),
                                          ),
                                          const SizedBox(width: 10),
                                          Row(
                                            children: [
                                              Container(
                                                margin: const EdgeInsets.only(top: 20),
                                                decoration: BoxDecoration(
                                                  color: AppColors.primaryColor
                                                      .withOpacity(0.1),
                                                  borderRadius: BorderRadius.circular(
                                                      AppBorderRadius.small),
                                                ),
                                                child: IconButton(
                                                  tooltip: 'Joindre un fichier',
                                                  icon: const Icon(
                                                      Icons.attach_file_rounded,
                                                      color: AppColors.primaryColor),
                                                  onPressed: () async {
                                                    final XFile? file = await Helper
                                                        .getFileFromDevice();
                                                    if (file != null) {
                                                      await controller.uploadPreuvePv(
                                                          context, null, file,
                                                          commentIndex: index);
                                                    }
                                                  },
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      Obx(() => controller.commentFilesLists.length >
                                                  index &&
                                              controller
                                                  .commentFilesLists[index].isNotEmpty
                                          ? Container(
                                              margin: const EdgeInsets.only(top: 8.0),
                                              padding: const EdgeInsets.all(8.0),
                                              decoration: BoxDecoration(
                                                color: AppColors.greyColor400
                                                    .withOpacity(0.3),
                                                borderRadius: BorderRadius.circular(
                                                    AppBorderRadius.small),
                                                border: Border.all(
                                                    color: AppColors.greyColor400,
                                                    width: 1),
                                              ),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Padding(
                                                    padding: const EdgeInsets.only(
                                                        left: 8.0, bottom: 4.0),
                                                    child: Text(
                                                      'Fichiers joints (${controller.commentFilesLists[index].length})',
                                                      style: AppTextStyles
                                                          .inputTextStyle
                                                          .copyWith(
                                                        fontSize: 12,
                                                        fontWeight: FontWeight.w500,
                                                        color: AppColors.primaryColor,
                                                      ),
                                                    ),
                                                  ),
                                                  CustomFileListView(
                                                      files: controller
                                                          .commentFilesLists[index]),
                                                ],
                                              ),
                                            )
                                          : const SizedBox()),
                                    ],
                                  ),
                                )),
                      )),
                  
                  // Add comment button after all comment fields
                  CustomButton(
                    onPressed: () {
                      controller.addCommentController();
                    },
                    title: 'Ajouter commentaire',
                  ),
                ],
              ),
            ),
          ),
        ],
      );
}

Widget _buildAttendanceRow(
        String? title, PVController controller, Color color, String status) =>
    Obx(() {
      final userDetailsMap = {
        for (var user in controller.usersList ?? []) user?.id: user,
      };

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Text(
              title,
              style: AppTextStyles.cardStyle.copyWith(
                color: color,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          AvatarRow(
            avatarSize: 40,
            infoWidgetSize: 40,
            avatars: controller.usersDataList
                .where((user) => user['status'] == status)
                .map((user) {
              final userDetails = userDetailsMap[user['id']];
              return CustomAvatar(
                firstname: userDetails?.firstname,
                lastname: userDetails?.lastname,
                path: userDetails?.image?.path,
                isActive: userDetails?.isActive ?? false,
                radius: 11,
              );
            }).toList(),
          ),
        ],
      );
    });

/**  DottedBorderWithText(
    title: 'Contenu du PV',
    buttonText: 'Ajoute une nouvelle section',
    icon: Icons.add,
    onTap: () async {
    final section = await Navigator.push(
    context,
    MaterialPageRoute(
    builder: (context) => SectionScreen(),
    ),
    );

    if (section != null) {}
    },
    ),**/
