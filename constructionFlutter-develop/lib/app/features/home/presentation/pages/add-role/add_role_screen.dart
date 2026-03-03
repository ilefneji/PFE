import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/core.dart';
import '../../manager/controllers/role_controller.dart';
import '../../widgets/role_permission_widget.dart';

class AddRoleScreen extends StatelessWidget {
  const AddRoleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<RoleController>();


    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

    return Scaffold(
      key: scaffoldKey,
      appBar: CustomAppBar(
        isMainMenu: false,
        backButtonCallback: () => controller.clearData(),
        scaffoldKey: scaffoldKey,
      ),
      body: CustomStepper(
        isLoading: controller.isLoading,
        steps: [_step1(controller),],
        onFinish: () =>  controller.addRole(context) ,
      ),
    );
  }

  CustomStepWidget _step1( RoleController controller) => CustomStepWidget(
        key: UniqueKey(),
        formKey: controller.step1FormKey,
        title:  'Créer un nouveau Rôle.',
        contentWidgets: [
          CustomInputField(
            hintText: 'Nom du rôle',
            label: 'Nom du rôle',
            controller: controller.roleController,
            validator: (text) => Validators.validateNullOrEmpty(text!),
          ),
          const UserRoleWidget()

        ],
      );

}
