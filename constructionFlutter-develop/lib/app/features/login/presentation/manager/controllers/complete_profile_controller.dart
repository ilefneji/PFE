import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/core.dart';
import '../../../../../core/helpers/helpers.dart';
import '../../../../register/data/repositories/register_repo.dart';
import '../../../data/models/organisme_type.dart';
import '../../../data/models/user.dart';

class CompleteProfileController extends GetxController {
  final HiveHelper _hiveHelper = injector<HiveHelper>();
  User? get user => _hiveHelper.getUser();

  // Form key for validation
  final formKeyStep2 = GlobalKey<FormState>();

  // Controllers
  final nameController = TextEditingController();
  final lastNameController = TextEditingController();
  final functionController = TextEditingController();

  // Organisme dropdown (3 choix fixes)
  final selectedOrganisme = Rxn<OrganismeType>();
  final RxBool isLoading = false.obs;

  @override
  void onClose() {
    nameController.dispose();
    lastNameController.dispose();
    functionController.dispose();
    super.onClose();
  }

  // Update user profile
  Future<void> updateUser({required BuildContext context}) async {
    if (!(formKeyStep2.currentState?.validate() ?? false)) return;

    final org = selectedOrganisme.value;
    if (org == null) {
      Helper.showSnackBar(
        'Veuillez choisir un organisme',
        context,
        SnackBarType.error,
      );
      return;
    }

    if (user == null) {
      Helper.showSnackBar(
        'Utilisateur introuvable',
        context,
        SnackBarType.error,
      );
      return;
    }

    isLoading.value = true;

    try {
      final result = await injector<RegisterRepoImpl>().updateUser(
        lastName: lastNameController.text.trim(),
        firstName: nameController.text.trim(),
        function: functionController.text.trim(),
        organizationId: int.tryParse(org.apiValue) ?? 1,
        isActive: true,
      );

      await result.fold(
        (failure) {
          FailureHelper.instance.handleFailures(failure, context);
        },
        (response) async {
          if (response != null && response.user != null) {
            final updatedUser = response.user!;
            await _hiveHelper.setUser(updatedUser);

            Helper.showSnackBar(
              'Votre profil a été mis à jour avec succès',
              context,
              SnackBarType.success,
            );

            await Get.offAllNamed(AppRoutes.HOME);
          }
        },
      );
    } catch (e) {
      debugPrint('Error updating user: $e');
      Helper.showSnackBar(
        'Une erreur est survenue. Veuillez réessayer.',
        context,
        SnackBarType.error,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
