import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../../config/config.dart';
import '../../../../core/core.dart';
import '../manager/controllers/register_controller.dart';

class RegisterScreenTwo extends StatelessWidget {
  const RegisterScreenTwo({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<RegisterController>();

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final height = constraints.maxHeight;

          return SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                SizedBox(height: height * 0.07),
                SvgPicture.asset(
                  AppImages.logo,
                  height: width * 0.25,
                ),
                SizedBox(height: height * 0.05),
                _buildStepForm(context, controller, width),
                SizedBox(height: height * 0.02),
                _buildLoginLink(width, height),
                SizedBox(height: height * 0.02),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStepForm(
    BuildContext context,
    RegisterController controller,
    double width,
  ) {
    return SizedBox(
      width: width * 0.85,
      child: Form(
        key: controller.formKeyStep2,
        child: Column(
          children: [
            Text(
              'Parlez-nous de vous',
              style: AppTextStyles.inputTextStyle.copyWith(
                color: Colors.black,
                fontSize: width * 0.05,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: width * 0.02),

            CustomInputField(
              label: LanguageGlobalVar.NAME.tr,
              controller: controller.nameController,
              validator: (m) => Validators.validateNullOrEmpty(m),
              hintText: '',
              keyboardType: TextInputType.name,
              textInputAction: TextInputAction.next,
            ),
            SizedBox(height: width * 0.02),

            CustomInputField(
              label: LanguageGlobalVar.LAST_NAME.tr,
              controller: controller.lastNameController,
              validator: (m) => Validators.validateNullOrEmpty(m),
              hintText: '',
              keyboardType: TextInputType.name,
              textInputAction: TextInputAction.next,
            ),
            SizedBox(height: width * 0.02),

            CustomDropdown(
              hint: 'Sélectionner un organisme'.obs,
              label: 'Organisme',
              options: const [
                'Bureau d’étude',
                'Bureau de contrôle',
                'Entreprise d’exécution',
              ],
              ids: const ['1', '2', '3'],
              onChanged: (val) {
                if (val == null) return;
                controller.organizationController.text = val;
                controller.selectedOrganismeId.value = controller.organismeIdByName[val];
                // Met à jour selectedOrganization pour lier l'objet complet
                final org = controller.organizationList.firstWhereOrNull((o) => o.name == val);
                controller.selectedOrganization.value = org;
              },
            ),

            SizedBox(height: width * 0.02),

            CustomInputField(
              label: LanguageGlobalVar.FUNCTION.tr,
              controller: controller.functionController,
              validator: (m) => Validators.validateNullOrEmpty(m),
              hintText: '',
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.done,
            ),

            SizedBox(height: width * 0.03),

            CustomButton(
              width: width * 0.85,
              title: LanguageGlobalVar.FINISH.tr,
              onPressed: () => controller.updateUser(context: context),
              isLoading: controller.isLoading,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginLink(double width, double height) => Padding(
        padding: EdgeInsets.symmetric(vertical: height * 0.02),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Vous avez déjà un compte ? ',
              style: AppTextStyles.connectWithStyle.copyWith(
                fontSize: width * 0.03,
                color: Colors.black,
              ),
            ),
            GestureDetector(
              onTap: () => Get.offAllNamed(AppRoutes.LOGIN),
              child: Text(
                'Se Connecter',
                style: AppTextStyles.connectWithStyle.copyWith(
                  fontSize: width * 0.03,
                ),
              ),
            ),
          ],
        ),
      );
}
