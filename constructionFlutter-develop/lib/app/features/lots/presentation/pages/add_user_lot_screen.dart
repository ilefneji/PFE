import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/app_text_styles.dart';
import '../../../../core/core.dart';
import '../../../../core/widgets/access_denied_widget.dart';
import '../../../home/domain/services/permission_service.dart';
import '../../../home/presentation/manager/controllers/home_controller.dart';
import '../../../home/presentation/manager/controllers/user_controller.dart';
import '../../../home/presentation/widgets/user_information_widget.dart';
import '../manager/controllers/lot_controller.dart';

class AddUserLotScreen extends StatelessWidget {
  const AddUserLotScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<UserController>();
    final controllerLot = Get.find<LotController>();

    final Map<String, dynamic> args = Get.arguments ?? {};
    final bool isUpdate = args['isUpdate'] ?? false;
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

    return Scaffold(
      key: scaffoldKey,
      appBar: CustomAppBar(
        backButtonCallback: () => controller.clearData(),
        scaffoldKey: scaffoldKey,
      ),
      body: PermissionService(Get.find<HomeController>().permissionModel)
              .hasPermission('project_update')
          ? CustomStepper(
        isLoading: controller.isLoading,
        steps: [_step1(isUpdate, controller, context), ],
        onFinish: () {
          if (controller.user != null) {
            Navigator.pop(context, controller.user);
          }
        },
      ) : const AccessDeniedWidget(
        message: "Vous n'avez pas les droits nécessaires pour accéder à cette page.",
      ),
    );
  }

  CustomStepWidget _step1(bool isUpdate, UserController controller, BuildContext context) => CustomStepWidget(
        key: UniqueKey(),
        formKey: controller.step1FormKey,
        title: !isUpdate ? 'Ajouter un utilisateur.' : LanguageGlobalVar.UPDATE_PROJECT.tr,
        contentWidgets: [
          Obx(
            () => CustomDropdown(
              hint: controller.hint,
              label: 'Organisme',
              options: controller.organizationList.value.map((e) => e.name ?? '').toList(),
              ids: controller.organizationList.value.map((e) => e.id.toString() ?? '').toList(),
              onChanged: (idOrg) {
                controller.userList.clear();
                controller.userList.value = controller.allUserList.value.where((user) => user.organizationId == int.parse(idOrg!)).toList();
              },
            ),
          ),
          const SizedBox(
            height: 12,
          ),
          AutoCompleteInput(
            controller: controller.emailController,
            users: controller.userList,
            label: 'Email',
            hintText: 'Email',
            onSelect: (selectedUser) {
              controller.user = selectedUser!;
              controller.functionController.text = selectedUser.function ?? '';
              controller.hint.value = controller.organizationList.value.firstWhere((org) => org.id == selectedUser.organizationId).name ?? '';
            },
          ),
          const SizedBox(
            height: 12,
          ),
          CustomInputField(
            hintText: 'Fonction',
            label: 'Fonction',
            controller: controller.functionController,
            validator: (text) => Validators.validateNullOrEmpty(text!),
          ),
          const SizedBox(
            height: 12,
          ),
          InkWell(
            onTap: () => {
              Get.to(UserInformationWidget()),
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Droit d'utilisation",
                  style: AppTextStyles.stepWidgetStyle.copyWith(
                    color: Colors.black,
                    fontWeight: FontWeight.w400,
                    fontSize: 13,
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 15,
                )
              ],
            ),
          ),
          const SizedBox(
            height: 20,
          ),
          Text(
            "Les droit d'utilisation au sein d'un projet sont attribué selon le rôle assigné à l'utilisateur.",
            style: AppTextStyles.stepWidgetStyle.copyWith(
              color: Colors.black,
              fontWeight: FontWeight.w400,
              fontSize: 11,
            ),
          )
        ],
      );

}
