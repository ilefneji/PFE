import 'package:constructionflutter/app/features/home/presentation/pages/add-project/select_map_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../../config/config.dart';
import '../../../../../core/core.dart';
import '../../../../../core/helpers/helpers.dart';
import '../../../../../core/widgets/access_denied_widget.dart';
import '../../../domain/services/permission_service.dart';
import '../../../home.dart';

class AddProjectScreen extends StatelessWidget {
  AddProjectScreen({super.key});

  final controller = Get.find<HomeController>();

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic> args = Get.arguments ?? {};
    final bool isUpdate = args['isUpdate'] ?? false;
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    controller.isLoading.value = false; // Reset loading state
    return Scaffold(
      key: scaffoldKey,
      appBar: CustomAppBar(
        backButtonCallback: () => controller.clearData(),
        scaffoldKey: scaffoldKey,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final double screenWidth = constraints.maxWidth;
          final double padding =
              screenWidth * 0.01; // Example padding as 5% of screen width

          return CustomStepper(
                  isLoading: controller.isLoading,
                  steps: [_step1(isUpdate, padding, context)],
                  onFinish: () => !isUpdate
                      ? controller.addProject(context: context)
                      : controller.updateProject(context),
                );
        },
      ),
    );
  }
  
  // Helper method to build section headers
  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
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
  }

  CustomStepWidget _step1(
          bool isUpdate, double padding, BuildContext context) =>
      CustomStepWidget(
        key: UniqueKey(),
        formKey: controller.step1FormKey,
        title: !isUpdate
            ? LanguageGlobalVar.NEW_PROJECT.tr
            : LanguageGlobalVar.UPDATE_PROJECT.tr,
        subTitle: 'Détails du projet.',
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
                    hintText: LanguageGlobalVar.INPUT_PROJECT_NAME.tr,
                    label: LanguageGlobalVar.INPUT_PROJECT_NAME.tr,
                    controller: controller.projectNameController,
                    validator: (text) => Validators.validateNullOrEmpty(text!),
                  ),
                  SizedBox(height: padding * 0.5),
                  
                  CustomInputField(
                    isParagraph: true,
                    hintText: LanguageGlobalVar.INPUT_PROJECT_DESCRIPTION.tr,
                    label: LanguageGlobalVar.INPUT_PROJECT_DESCRIPTION.tr,
                    controller: controller.projectDescriptionController,
                    validator: (text) => Validators.validateNullOrEmpty(text!),
                  ),
                  SizedBox(height: padding * 0.5),
                  
                  CustomInputField(
                    hintText: LanguageGlobalVar.INPUT_PROJECT_COST.tr,
                    label: LanguageGlobalVar.INPUT_PROJECT_COST.tr,
                    controller: controller.budgetController,
                    textInputFormatter: <TextInputFormatter>[
                      FilteringTextInputFormatter.digitsOnly
                    ],
                    isNumber: true,
                    suffixText: 'TND',
                    onChanged: (val) => controller.budgetController.text =
                        Helper.formatWithPeriods(val),
                    validator: (text) => Validators.validateNullOrEmpty(text!),
                  ),
                ],
              ),
            ),
          ),
          
          // Section: Localisation
          _buildSectionHeader(context, 'Localisation'),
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
                  InkWell(
                    onTap: () async {
                      final selectedLocation = await Get.to(const SelectMapScreen());
                      if (selectedLocation != null) {
                        controller.projectLocationController.text =
                            selectedLocation['name'];
                        controller.latitude = selectedLocation['latitude'].toString();
                        controller.longitude = selectedLocation['longitude'].toString();
                      }
                    },
                    child: CustomInputField(
                      hintText: LanguageGlobalVar.INPUT_PROJECT_LOCATION.tr,
                      label: LanguageGlobalVar.INPUT_PROJECT_LOCATION.tr,
                      suffixIcon: Icons.location_on,
                      controller: controller.projectLocationController,
                      validator: (text) => Validators.validateNullOrEmpty(text!),
                      enabled: false,
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Section: Calendrier
          _buildSectionHeader(context, 'Calendrier'),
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
                  CustomDatePickerField(
                    label: LanguageGlobalVar.INPUT_PROJECT_STARTDATE.tr,
                    hintText: LanguageGlobalVar.HINT_PROJECT_STARTDATE.tr,
                    context: context,
                    controller: controller.projectStartDateController,
                    validator: (e) => Validators.validateNullOrEmpty(e),
                    onChanged: (e) {
                      controller.projectStartDateController.text = e.toIso8601String();
                      controller.calculateEndDate();
                    },
                  ),
                  SizedBox(height: padding * 0.5),
                  
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        flex: 2,
                        child: CustomInputField(
                          hintText: LanguageGlobalVar.INPUT_PROJECT_DEADLINE.tr,
                          label: LanguageGlobalVar.INPUT_PROJECT_DEADLINE.tr,
                          controller: controller.projectDurationController,
                          textInputFormatter: <TextInputFormatter>[
                            FilteringTextInputFormatter.digitsOnly
                          ],
                          isNumber: true,
                          validator: (text) =>
                              Validators.validateNullOrEmpty(text!),
                          onChanged: (val) => controller.calculateEndDate()
                        )
                      ),
                      SizedBox(width: padding * 0.3),
                      Flexible(
                        child: CustomDropdown(
                          hint: LanguageGlobalVar.DAY.tr.obs,
                          label: '',
                          options: [
                            LanguageGlobalVar.DAY.tr,
                            LanguageGlobalVar.MONTH.tr,
                            LanguageGlobalVar.YEAR.tr
                          ],
                          onChanged: (val) =>
                              controller.selectedDurationUnit = val
                        )
                      )
                    ]
                  ),
                ],
              ),
            ),
          ),
          
         
        ],
      );
}
