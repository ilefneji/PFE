
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../data/models/organisme_type.dart';
import '../../../../config/config.dart';
import '../../../../core/core.dart';
import '../manager/controllers/complete_profile_controller.dart';

class CompleteProfileScreen extends StatelessWidget {
  const CompleteProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CompleteProfileController>();

    return Scaffold(
      body: Center(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;

            return SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: height * 0.07),
                  SvgPicture.asset(
                    AppImages.logo,
                    height: width * 0.25,
                  ),
                  SizedBox(height: height * 0.05),
                  _buildStepForm(context, controller, width),
                  SizedBox(height: height * 0.02),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildStepForm(BuildContext context, CompleteProfileController controller, double width) => SizedBox(
      width: width * 0.85,
      child: Form(
        key: controller.formKeyStep2,
        child: Column(
          children: [
            Text(
              'Complétez votre profil pour finaliser votre inscription',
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
            Obx(
              () => DropdownButtonFormField<OrganismeType>(
                value: controller.selectedOrganisme.value,
                decoration: InputDecoration(
                  labelText: "Organisme",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                ),
                hint: const Text("Sélectionner un organisme"),
                isExpanded: true,
                items: [
                  DropdownMenuItem<OrganismeType>(
                    value: OrganismeType.bureauEtude,
                    child: Text("Bureau d'étude"),
                  ),
                  DropdownMenuItem<OrganismeType>(
                    value: OrganismeType.bureauControle,
                    child: Text("Bureau de contrôle"),
                  ),
                  DropdownMenuItem<OrganismeType>(
                    value: OrganismeType.entrepriseExecution,
                    child: Text("Entreprise d'exécution"),
                  ),
                ],
                onChanged: (OrganismeType? value) {
                  controller.selectedOrganisme.value = value;
                },
                validator: (value) =>
                    value == null ? "Veuillez choisir un organisme" : null,
              ),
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
