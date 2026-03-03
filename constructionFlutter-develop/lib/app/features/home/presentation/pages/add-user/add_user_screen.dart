import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../config/app_colors.dart';
import '../../../../../config/app_text_styles.dart';
import '../../../../../core/core.dart';
import '../../../../../core/helpers/helpers.dart';
import '../../../../login/data/models/user.dart';
import '../../../home.dart';
import '../../widgets/user_information_widget.dart';

class AddUserScreen extends StatelessWidget {
  const AddUserScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<UserController>();
    final Map<String, dynamic> args = Get.arguments ?? {};
    final bool isUpdate = args['isUpdate'] ?? false;
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

    return Scaffold(
      key: scaffoldKey,
      appBar: CustomAppBar(
        backButtonCallback: () {
          controller.clearData();
          Get.back();
        },
        scaffoldKey: scaffoldKey,
        title: isUpdate ? 'Modifier l\'utilisateur' : 'Ajouter un utilisateur',
      ),
      body: CustomStepper(
        isLoading: controller.isLoading,
        steps: [_buildUserForm(isUpdate, controller)],
        onFinish: () async {
          if (_validateForm(controller)) {
            if (isUpdate) {
              await controller.updateUser(context);
            } else {
              await controller.updateProject(context);
            }
          }
        },
      ),
    );
  }

  CustomStepWidget _buildUserForm(bool isUpdate, UserController controller) => CustomStepWidget(
      key: UniqueKey(),
      formKey: controller.step1FormKey,
      title: isUpdate ? 'Modifier l\'utilisateur' : 'Ajouter un utilisateur',
      contentWidgets: [
        // User Email Autocomplete - Only input field
        AutoCompleteInput(
          controller: controller.emailController,
          users: controller.allUserList,
          label: 'Utilisateur',
          hintText: 'Email',
          onSelect: (val) {
            controller.user = val;
            controller.functionController.text = val.function ?? '';
            // Use firstWhereOrNull or try-catch to avoid 'Bad state: No element' error
            try {
              final org = controller.organizationList.value
                  .firstWhere((org) => org.id == val.organizationId);
              controller.hint.value = org.name ?? '';
            } catch (e) {
              // Handle case when no organization matches
              debugPrint('No matching organization found: ${e.toString()}');
            }
            // Update the controller to refresh the UI
            controller.update();
          },
        ),
        const SizedBox(height: 24),
        
        // User Information Display (shown only when a user is selected)
        GetBuilder<UserController>(
          builder: (controller) => controller.user != null
              ? _buildUserInfoDisplay(controller.user!)
              : const SizedBox(),
        ),
        
        const SizedBox(height: 24),

        // User Rights Section
        InkWell(
          onTap: () => Get.to(() => UserInformationWidget()),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.greyCard,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Droit d'utilisation",
                  style: AppTextStyles.stepWidgetStyle.copyWith(
                    color: Colors.black,
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: AppColors.primaryColor,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Information Text
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            "Les droits d'utilisation au sein d'un projet sont attribués selon le rôle assigné à l'utilisateur.",
            style: AppTextStyles.stepWidgetStyle.copyWith(
              color: AppColors.primaryColor,
              fontWeight: FontWeight.w400,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );

  bool _validateForm(UserController controller) {
    if (!controller.step1FormKey.currentState!.validate()) {
      return false;
    }
    
    if (controller.user == null) {
      Helper.showSnackBar(
        'Veuillez sélectionner un utilisateur',
        Get.context!,
        SnackBarType.error,
      );
      return false;
    }

    // Check if at least one permission is selected
    bool hasAnyPermission = false;
    controller.optionsMap.forEach((key, permissions) {
      if (permissions.values.any((selected) => selected)) {
        hasAnyPermission = true;
      }
    });

    if (!hasAnyPermission) {
      Helper.showSnackBar(
        "Veuillez sélectionner au moins un droit d'accès",
        Get.context!,
        SnackBarType.error,
      );
      return false;
    }

    return true;
  }
  
  // Widget to display user information after selection
  Widget _buildUserInfoDisplay(User user) => Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.greyCard.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primaryColor.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Informations utilisateur',
            style: AppTextStyles.stepWidgetStyle.copyWith(
              color: AppColors.primaryColor,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 12),

          // User Name
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.person, size: 18, color: AppColors.primaryColor.withOpacity(0.7)),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nom',
                      style: AppTextStyles.stepWidgetStyle.copyWith(
                        color: Colors.grey.shade700,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${user.firstname ?? ''} ${user.lastname ?? ''}',
                      style: AppTextStyles.stepWidgetStyle.copyWith(
                        color: Colors.black,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Organization
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.business, size: 18, color: AppColors.primaryColor.withOpacity(0.7)),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Organisme',
                      style: AppTextStyles.stepWidgetStyle.copyWith(
                        color: Colors.grey.shade700,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user.organization?.name ?? 'Non spécifié',
                      style: AppTextStyles.stepWidgetStyle.copyWith(
                        color: Colors.black,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Function
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.work, size: 18, color: AppColors.primaryColor.withOpacity(0.7)),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Fonction',
                      style: AppTextStyles.stepWidgetStyle.copyWith(
                        color: Colors.grey.shade700,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user.function ?? 'Non spécifié',
                      style: AppTextStyles.stepWidgetStyle.copyWith(
                        color: Colors.black,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
}
