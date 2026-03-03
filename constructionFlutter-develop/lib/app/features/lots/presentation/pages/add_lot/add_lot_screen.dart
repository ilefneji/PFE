import 'package:constructionflutter/app/features/home/presentation/pages/add-project/select_map_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../../config/config.dart';
import '../../../../../core/core.dart';
import '../../../../../core/helpers/helpers.dart';
import '../../../../../core/widgets/access_denied_widget.dart';
import '../../../../home/domain/services/permission_service.dart';
import '../../../../home/presentation/manager/controllers/home_controller.dart';
import '../../manager/controllers/lot_controller.dart';

class AddLotScreen extends StatelessWidget {
  AddLotScreen({super.key});

  final controller = Get.find<LotController>();
  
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
          final double padding =
              screenWidth * 0.01; // Example padding as 5% of screen width

          return PermissionService(Get.find<HomeController>().permissionModel)
                  .hasPermission('lot_update')
              ? CustomStepper(
                  isLoading: controller.isLoading,
                  steps: [_step1(isUpdate, padding, context)],
                  onFinish: () => !isUpdate
                      ? controller.addLot(context: context)
                      : controller.updateLot(context),
                )
              : const AccessDeniedWidget(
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
        formKey: controller.step1FormKey,
        title: !isUpdate
            ? LanguageGlobalVar.NEW_LOT.tr
            : LanguageGlobalVar.UPDATE_LOT.tr,
        subTitle: 'Détail du lot',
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
                  // Lot name section header
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Row(
                      children: [
                        Icon(Icons.category_outlined, color: AppColors.primaryColor, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Nom du lot',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.grey800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: padding * 0.3),
                  
                  // Dropdown for lot type selection
                  CustomDropdown(
                    options: controller.predefinedLotNames,
                    hint: controller.selectedLotName,
                    label: '',
                    onChanged: (val) {
                      controller.selectedLotName.value = val;
                      // Haptic feedback for better user experience
                      HapticFeedback.selectionClick();
                    },
                  ),
                  
                  // Show custom input field only when "Autre..." is selected
                  Obx(() => controller.isCustomNameSelected.value
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: padding * 0.5),
                          CustomInputField(
                            hintText: 'Entrez un nom personnalisé',
                            label: 'Nom personnalisé',
                            controller: controller.lotNameController,
                            validator: (text) => Validators.validateNullOrEmpty(text!),
                          ),
                        ],
                      )
                    : SizedBox.shrink(),
                  ),
                  SizedBox(height: padding * 0.5),
                  
                  CustomInputField(
                    isParagraph: true,
                    hintText: 'Intitulé du marché',
                    label:'Intitulé du marché',
                    controller: controller.lotDescriptionController,
                    validator: (text) => Validators.validateNullOrEmpty(text!),
                  ),
                  SizedBox(height: padding * 0.5),
                  
                  CustomInputField(
                    hintText: 'Montant du projet contractuel',
                    label:'Montant du projet contractuel',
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
              child: InkWell(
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
                  hintText: 'Localisation du Lot',
                  label: 'Localisation du Lot',
                  suffixIcon: Icons.location_on,
                  controller: controller.projectLocationController,
                  validator: (text) => Validators.validateNullOrEmpty(text!),
                  enabled: false,
                ),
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
                    label: 'Date Ordre de service',
                    hintText: 'Date Ordre de service',
                    context: context,
                    controller: controller.lotStartDateController,
                    validator: (e) => Validators.validateNullOrEmpty(e),
                    onChanged: (e) {
                      controller.lotStartDateController.text = e.toIso8601String();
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
                          hintText: 'Délais Contractuel',
                          label: 'Délais Contractuel',
                          controller: controller.lotDurationController,
                          textInputFormatter: <TextInputFormatter>[
                            FilteringTextInputFormatter.digitsOnly
                          ],
                          isNumber: true,
                          validator: (text) => Validators.validateNullOrEmpty(text!),
                        ),
                      ),
                      SizedBox(width: padding * 0.3),
                      // 5% of padding as space between fields
                      Flexible(
                        child: CustomDropdown(
                          hint: LanguageGlobalVar.DAY.tr.obs,
                          label: '',
                          options: [
                            LanguageGlobalVar.DAY.tr,
                            LanguageGlobalVar.MONTH.tr,
                            LanguageGlobalVar.YEAR.tr
                          ],
                          onChanged: (val) => controller.selectedDurationUnit = val,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      );
}
