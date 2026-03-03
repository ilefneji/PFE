import 'package:constructionflutter/app/features/home/presentation/pages/add-project/select_map_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../../config/config.dart';
import '../../../../../core/core.dart';
import '../../../../../core/widgets/access_denied_widget.dart';
import '../../../../../core/widgets/custom_time_widget.dart';
import '../../../../home/domain/services/permission_service.dart';
import '../../../../home/presentation/manager/controllers/home_controller.dart';
import '../../../../login/data/models/user.dart';
import '../../../../lots/presentation/manager/controllers/lot_controller.dart';
import '../../manager/controllers/event_controller.dart';
import '../../widgets/card_selected_widget.dart';

class AddEventScreen extends StatelessWidget {
  AddEventScreen({super.key});

  final controller = Get.find<EventController>();
  
  // Helper method to build section headers
  Widget _buildSectionHeader(BuildContext context, String title) => Padding(
      padding: const EdgeInsets.only(left: 4.0, bottom: 8.0, top: 10.0),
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
          final double padding =
              screenWidth * 0.01; // Example padding as 5% of screen width

          return PermissionService(Get.find<HomeController>().permissionModel)
                      .hasPermission('event_update') ||
                  PermissionService(Get.find<HomeController>().permissionModel)
                      .hasPermission('event_create')
              ? CustomStepper(
                  isLoading: controller.isLoading,
                  steps: [
                    _step1(isUpdate, padding, context),
                 //   _step2(isUpdate, padding, context)
                  ],
                  onFinish: () =>
                      !isUpdate ? controller.addEvent(context: context) : null,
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
        subTitle: "Détail de l'évènement.",
        formKey: controller.step1FormKey,
        title: !isUpdate
            ? LanguageGlobalVar.NEW_EVENT.tr
            : LanguageGlobalVar.UPDATE_EVENT.tr,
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
                  // Event type section header
                  const Padding(
                    padding: EdgeInsets.only(bottom: 8.0),
                    child: Row(
                      children: [
                        Icon(Icons.event_note, color: AppColors.primaryColor, size: 20),
                        SizedBox(width: 8),
                        Text(
                          "Order d'évènement",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.grey800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: padding * 0.3),
                  
                  // Dropdown for event type selection
                  CustomDropdown(
                    options: controller.predefinedEventTypes,
                    hint: controller.selectedEventType,
                    label: '',
                    onChanged: (val) {
                      controller.selectedEventType.value = val;
                      // Haptic feedback for better user experience
                      HapticFeedback.selectionClick();
                    },
                  ),
                  
                  // Show custom input field only when "Autre..." is selected
                  Obx(() => controller.isCustomEventSelected.value
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: padding * 0.5),
                          CustomInputField(
                            hintText: 'Entrez un nom personnalisé',
                            label: 'Nom personnalisé',
                            controller: controller.eventNameController,
                            validator: (text) => Validators.validateNullOrEmpty(text!),
                          ),
                        ],
                      )
                    : SizedBox.shrink(),
                  ),
                  SizedBox(height: padding * 0.5),
                  
                  CustomInputField(
                    isParagraph: true,
                    hintText: LanguageGlobalVar.INPUT_PROJECT_DESCRIPTION.tr,
                    label: LanguageGlobalVar.INPUT_PROJECT_DESCRIPTION.tr,
                    controller: controller.eventDescriptionController,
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
                  final selectedLocation =
                      await Get.to(() => const SelectMapScreen());
                  if (selectedLocation != null) {
                    controller.eventLocationController.text =
                        selectedLocation['name'];
                  }
                },
                child: CustomInputField(
                  hintText: LanguageGlobalVar.INPUT_PROJECT_LOCATION.tr,
                  label: LanguageGlobalVar.INPUT_PROJECT_LOCATION.tr,
                  suffixIcon: Icons.location_on,
                  controller: controller.eventLocationController,
                  validator: (text) => Validators.validateNullOrEmpty(text!),
                  enabled: false,
                ),
              ),
            ),
          ),
          
          // Section: Date et heure
          _buildSectionHeader(context, 'Date et heure'),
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
                    label: LanguageGlobalVar.INPUT_EVENT_DATE.tr,
                    hintText: LanguageGlobalVar.HINT_EVENT_DATE.tr,
                    context: context,
                    controller: controller.eventDateController,
                    validator: (text) => Validators.validateNullOrEmpty(text!),
                  ),
                  SizedBox(height: padding * 0.5),
                  
                  Row(
                    children: [
                      Expanded(
                        child: CustomTimePickerField(
                          validator: (text) => Validators.validateNullOrEmpty(text!),
                          label: LanguageGlobalVar.INPUT_EVENT_START_TIME.tr,
                          hintText: LanguageGlobalVar.HINT_EVENT_START_TIME.tr,
                          context: context,
                          controller: controller.eventStartTimeController,
                          onChanged: (time) {
                            controller.eventStartTimeController.text =
                                '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
                            controller.calculateDuration();
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: CustomTimePickerField(
                          validator: (text) => Validators.validateNullOrEmpty(text!),
                          label: LanguageGlobalVar.INPUT_EVENT_END_TIME.tr,
                          hintText: LanguageGlobalVar.HINT_EVENT_END_TIME.tr,
                          context: context,
                          controller: controller.eventEndTimeController,
                          onChanged: (time) {
                            controller.eventEndTimeController.text =
                                '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
                            controller.calculateDuration();
                          },
                        ),
                      ),
                    ],
                  ),
                  
                  Obx(() => controller.duration.value.isNotEmpty
                    ? Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          controller.duration.value,
                          style: AppTextStyles.activityCardStyle.copyWith(
                            color: const Color(0xff71717A),
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      )
                    : const SizedBox.shrink()
                  ),
                ],
              ),
            ),
          ),
          
          // Section: Activités associées
          _buildSectionHeader(context, 'Activités associées'),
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
                  CustomDropdown(
                    hint: LanguageGlobalVar.HINT_EVENT_ACTIVITY.tr.obs,
                    label: LanguageGlobalVar.INPUT_EVENT_ACTIVITY.tr,
                    options: controller.activityList
                            .map((e) => e.name!)
                            .toList() ??
                        [],
                    ids: controller.activityList.map((e) => e.id.toString()).toList() ??
                        [],
                    onChanged: (val) {
                      final selectedActivity = controller.activityList
                          .firstWhere((element) => element.id.toString() == val);
        
                      if (selectedActivity != null &&
                          !controller.listSelectActivities.contains(selectedActivity)) {
                        controller.listSelectActivities.add(selectedActivity);
                      }
                    },
                  ),
                  SizedBox(height: padding * 0.5),
                  
                  Obx(
                    () => controller.listSelectActivities.value.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8.0),
                          child: Text(
                            'Aucune activité sélectionnée',
                            style: TextStyle(color: AppColors.grey400),
                          ),
                        )
                      : Wrap(
                          spacing: 5,
                          runSpacing: 5,
                          children: controller.listSelectActivities.value
                              .map(
                                (e) => CardSelectedActivityWidget(
                                  activityModel: e,
                                  onDelete: () {
                                    controller.listSelectActivities.value.remove(e);
                                    controller.listSelectActivities
                                        .refresh(); // To update the UI
                                  },
                                ),
                              )
                              .toList(),
                        ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
/**
  CustomStepWidget _step2(
          bool isUpdate, double padding, BuildContext context) =>
      CustomStepWidget(
        key: UniqueKey(),
        stepNumber: 2,
        subTitle: 'Séléctionner les participant.',
        formKey: controller.step2FormKey,
        title: !isUpdate
            ? LanguageGlobalVar.NEW_EVENT.tr
            : LanguageGlobalVar.UPDATE_EVENT.tr,
        contentWidgets: [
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
              padding: const EdgeInsets.all(8.0),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height -
                      120, // Adjusted for card padding
                ),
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
                        userList: controller.listUsers,
                        onSelectionChanged: (List<User?> users) {
                          controller.listSelectUsers = users ?? [];
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );**/
}
