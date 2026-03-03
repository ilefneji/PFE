import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../config/app_colors.dart';
import '../../../../../config/app_text_styles.dart';
import '../../../../../core/core.dart';
import '../../../../../core/helpers/helpers.dart';
import '../../../../login/data/models/user.dart';
import '../../../data/repositories/settings_repo.dart';

class ChangePasswordController extends GetxController {
  final GlobalKey<FormState> formChangePasswordKey = GlobalKey<FormState>();

  ///change password
  final TextEditingController currentPasswordController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  final User? user = injector<HiveHelper>().getUser();

  RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onClose() {
    currentPasswordController.dispose();
    confirmPasswordController.dispose();
    newPasswordController.dispose();

    super.onClose();
  }

  Future<void> changePassword(BuildContext context) async {
    if (formChangePasswordKey.currentState!.validate()) {
      isLoading.value = true; // Start loading state
      try {
        // Call the forgetPassword method from the repository
        final result = await injector<SettingsRepoImpl>().changePassword(oldPassword: currentPasswordController.text, newPassword: newPasswordController.text, userId: user!.id!);

        result.fold(
          (failure) => Helper.showSnackBar(
            failure.message,
            context,
            SnackBarType.error,
          ),
          (response) async {
            final int? statusCode = response['statusCode'];
            final String message = response['message'] ?? 'Erreur inconnue';

            if (statusCode == 200) {
              await Get.offAllNamed(AppRoutes.HOME);
              Helper.showSnackBar(
                'Votre mot de passe a été changé avec succès.',
                context,
                SnackBarType.success,
              );
            } else {
              Helper.showSnackBar(message, context, SnackBarType.error);
            }
          },
        );
      } catch (e) {
        print('fdfdfdf');
      } finally {
        isLoading.value = false; // End loading state
      }
    }
  }

  Future<void> deleteUser(BuildContext context) async {
    isLoading.value = true; // Start loading state
    try {
      // Call the deleteUser method from the repository
      final result = await injector<SettingsRepoImpl>().deleteUser(userId: user!.id!);

      result.fold(
        (failure) => Helper.showSnackBar(
          failure.message,
          context,
          SnackBarType.error,
        ),
        (response) async {
          final int? statusCode = response['statusCode'];
          final String message = response['message'] ?? 'Erreur inconnue';

          if (statusCode == 200) {
            await injector<HiveHelper>().logout();
            await Get.offAllNamed(AppRoutes.LOGIN);
            Helper.showSnackBar(
              'Votre compte a été supprimé avec succès.', // New success message
              context,
              SnackBarType.success,
            );
          } else {
            Helper.showSnackBar(message, context, SnackBarType.error);
          }
        },
      );
    } finally {
      isLoading.value = false; // End loading state
    }
  }

  void showDeleteProfileDialog(
    BuildContext context,
  ) {
    Get.dialog(
      Dialog(
        elevation: 0,
        backgroundColor: Colors.black.withOpacity(0.5), // Black background with opacity
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4.0)), // No radius
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Icon(Icons.error_outline_rounded, color: Colors.red, size: 22), // Icon next to the title
                  const SizedBox(width: 10),
                  Text(
                    "Suppression du compte",
                    style: AppTextStyles.navMenuStyle.copyWith(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Text(
                'Vous êtes sur le point de supprimer votre compte. Cela entraînera la désactivation immédiate de votre compte. Votre compte sera désactivé pendant 3 mois, et vous pourrez le réactiver à tout moment pendant cette période en vous reconnectant. Passé ce délai de 3 mois, toutes vos données seront définitivement supprimées et ne pourront pas être récupérées. Pendant la période de désactivation, votre profil sera invisible et vous ne recevrez plus de notifications. Êtes-vous sûr de vouloir continuer ?',
                style: AppTextStyles.navMenuStyle.copyWith(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 20),
              _buildDialogButtons(
                context,
              ),
            ],
          ),
        ),
      ),
      barrierColor: Colors.black.withOpacity(0.5), // Dims the background behind the dialog
      barrierDismissible: true, // Allow dismiss by tapping outside
    );
  }

  Row _buildDialogButtons(
    BuildContext context,
  ) =>
      Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          CustomButton(
            width: 150,
            title: 'Supprimer le compte',
            color: AppColors.danger,
            onPressed: () {
              deleteUser(context);
            },
          ),
          const SizedBox(width: 10),
          CustomButton(
            width: 80,
            title: 'Annuler',
            onPressed: () {
              // Close the dialog
              Get.back();
            },
          ),
        ],
      );
}
