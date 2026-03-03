import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';
import '../../features/home/data/models/project.dart';
import '../../features/home/data/models/user-project-payment-model.dart';
import '../../features/home/presentation/manager/controllers/home_controller.dart';
import '../../features/konnetpayment/presentation/pages/konnect_payment_form.dart';
import '../../features/login/data/models/user.dart';
import '../../features/subscription/presentation/manager/controllers/subscription_controller.dart';
import '../core.dart';

class PaymentRequiredScreen extends StatelessWidget {
  final ProjectModel? projectModel;
  
  const PaymentRequiredScreen({super.key, this.projectModel});

  @override
  Widget build(BuildContext context) {
    final HomeController controller = Get.find<HomeController>();
    final User? currentUser = injector<HiveHelper>().getUser();
    
    // If projectModel is null, try to get it from Get.arguments
    final ProjectModel? currentProject = projectModel ?? 
        (Get.arguments != null ? Get.arguments['projectModel'] : null);
    
    // Check if current user is the project owner
    bool isProjectOwner = false;
    if (currentUser != null && currentProject != null && currentProject.userProjects != null) {
      final userProject = currentProject.userProjects!.firstWhereOrNull(
        (up) => up.userId == currentUser.id && (up.role?.toLowerCase() == 'owner' || up.role?.toLowerCase() == 'propriétaire')
      );
      isProjectOwner = userProject != null;
    }
    
    // If user is project owner, show a button to continue without payment
    if (isProjectOwner) {
      return Center(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.verified_user,
                size: 40,
                color: AppColors.primaryColor,
              ),
              const SizedBox(height: 10),
              Text(
                'Accès Propriétaire',
                textAlign: TextAlign.center,
                style: AppTextStyles.appBarStyle.copyWith(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppColors.black,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'En tant que propriétaire du projet, vous pouvez accéder aux données sans paiement requis.',
                textAlign: TextAlign.center,
                style: AppTextStyles.appBarStyle.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  height: 1.5,
                  color: Color(0xff71717A),
                ),
              ),
              const SizedBox(height: 30),
              CustomButton(
                width: 150,
                title: 'Continuer',
                onPressed: () async {
                  // Add the project to payment status list to bypass payment check
                  if (currentProject?.id != null) {
                    controller.paymentStatusList.add(
                      UserProjectPaymentModel(
                        projectId: currentProject!.id,
                        month: DateTime.now().month,
                        year: DateTime.now().year,
                      ),
                    );
                  }
                  // Update UI
                  controller.update();
                },
              ),
            ],
          ),
        ),
      );
    }
    
    // Regular payment required screen for non-owners
    return Center(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.lock,
              size: 40,
              color: Color(0xff71717A),
            ),
            const SizedBox(height: 10),
            Text(
              'Contenu Verrouillé',
              textAlign: TextAlign.center,
              style: AppTextStyles.appBarStyle.copyWith(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.black,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Vous ne pouvez accéder aux données de ce projet qu\'après avoir payé votre abonnement.',
              textAlign: TextAlign.center,
              style: AppTextStyles.appBarStyle.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                height: 1.5,
                color: Color(0xff71717A),
              ),
            ),
            const SizedBox(height: 30),
            CustomButton(
                width: 150,
                title: 'Payer Maintenant',
                onPressed: () async {
                  final userId = injector<HiveHelper>().getUser()?.id;
                  if (userId != null) {
                    // Create a subscription controller if it doesn't exist
                    if (!Get.isRegistered<SubscriptionController>()) {
                      Get.lazyPut(() => SubscriptionController());
                    }
                    // Get subscriptions by user ID
                    final int organizationId = injector<HiveHelper>().getUser()?.organizationId ?? -1;

                    await Get.find<SubscriptionController>()
                        .getSubscriptionsByUserId(userId, organizationId);
                    // Navigate to subscription screen and wait for result
                    await Get.toNamed(AppRoutes.SUBSCRIPTION);
                    // Refresh payment status when coming back
                    await controller.getUserProjectPaymentStatus();
                  }
                }),
          ],
        ),
      ),
    );
  }
}
