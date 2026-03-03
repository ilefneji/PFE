import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/core.dart';
import '../../../../../core/helpers/helpers.dart';
import '../../../../home/data/models/organization.dart';
import '../../../../home/data/repositories/home_repo.dart';
import '../../../../notification/presentation/manager/controller/notification_controller.dart';
import '../../../data/repositories/register_repo.dart';
import '../../pages/register_screen_step_two.dart';
import '../../pages/validation_screen.dart';

class RegisterController extends GetxController {
  final currentStep = 0.obs;
  var verificationCode = RxInt(0);
  final isLoading = false.obs;
  final showError = false.obs;
  final isAccepted = false.obs;
  final organizationList = <OrganizationModel>[].obs;
  final selectedOrganization = Rxn<OrganizationModel>();

  // Text editing controllers
  final nameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final functionController = TextEditingController();
  final passwordController = TextEditingController();
  final organizationController = TextEditingController();
// Static organisme mapping (name -> id)
  final Map<String, int> organismeIdByName = const {
    'Bureau d’étude': 1,
    'Bureau de contrôle': 2,
    'Entreprise d’exécution': 3,
  };

// Selected organisme id
  final RxnInt selectedOrganismeId = RxnInt();

  // Form Keys - Create new instances when navigating back
  late final formKeyStep1 = GlobalKey<FormState>();
  late final formKeyStep2 = GlobalKey<FormState>();

  @override
  void onInit() {
    getAllOrganization();
    super.onInit();
  }

  void resetFormKeys() {
    // Reset form keys when navigating back
    formKeyStep1.currentState?.reset();
    formKeyStep2.currentState?.reset();
  }

  Future<void> register({required BuildContext context}) async {
    if ((formKeyStep2.currentState?.validate() ?? false) && isAccepted.value) {
      try {
        isLoading.value = true;
          print('selectedOrganization: ${selectedOrganization.value}');
          print('selectedOrganismeId: ${selectedOrganismeId.value}');
        final result = await injector<RegisterRepoImpl>().register(
          password: passwordController.text,
          email: emailController.text,
          lastName: lastNameController.text,
          firstName: nameController.text,
          userProjectPermissions: [],
          function: functionController.text,
          idOrganization:
              selectedOrganization.value?.id ?? selectedOrganismeId.value,
        );

        await result.fold(
          (failure) => FailureHelper.instance.handleFailures(failure, context),
          (user) async {
            if (user != null) {
              Helper.showSnackBar(
                'Votre compte a été crée avec succés',
                context,
                SnackBarType.success,
              );
              await Get.offNamed(AppRoutes.LOGIN);
            }
          },
        );
      } finally {
        isLoading.value = false;
        clearData();
      }
    }
  }

  Future<void> updateUser({required BuildContext context}) async {
    if (formKeyStep2.currentState?.validate() ?? false) {
      try {
        isLoading.value = true;
        final result = await injector<RegisterRepoImpl>().updateUser(
          lastName: lastNameController.text,
          firstName: nameController.text,
          userProjectPermissions: [],
          function: functionController.text,
          organizationId: selectedOrganization.value?.id ?? selectedOrganismeId.value,        );
        await result.fold(
          (failure) => FailureHelper.instance.handleFailures(failure, context),
          (user) async {
            if (user != null) {
              await injector<HiveHelper>().setToken(user.token!);
              await injector<HiveHelper>().setUser(user.user!);
              Get.lazyPut(() => NotificationController());
              await Get.offNamed(AppRoutes.HOME);
              Helper.showSnackBar(
                'Votre compte a été mis à jour avec succés',
                context,
                SnackBarType.success,
              );
            }
          },
        );
      } finally {
        isLoading.value = false;
        clearData();
      }
    }
  }

  Future<void> sendValidationCode({required BuildContext context}) async {
    try {
      isLoading.value = true;
      final result = await injector<RegisterRepoImpl>().sendValidationCode(
        password: passwordController.text,
        email: emailController.text,
      );

      await result.fold(
        (failure) {
          if (failure.message == 'User is already active') {
            Helper.showSnackBar(
              'Cet utilisateur est déjà actif. Veuillez vous connecter.',
              context,
              SnackBarType.error,
            );
            clearData();
            resetFormKeys();
            Get.offAllNamed(AppRoutes
                .LOGIN); // Use offAllNamed to clear the navigation stack
          } else {
            FailureHelper.instance.handleFailures(failure, context);
          }
        },
        (response) async {
          final int? statusCode = response?['statusCode'];
          final String message = response?['message'] ?? 'Erreur inconnue';

          if (statusCode == 200) {
            Get.to(() => const ValidationScreen());

            Helper.showSnackBar(
              "Un code d'activation a été envoyé à votre adresse email.",
              context,
              SnackBarType.success,
            );
          } else {
            Helper.showSnackBar(message, context, SnackBarType.error);
          }
        },
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> resendActivationCode({required BuildContext context}) async {
    try {
      isLoading.value = true;

      final result = await injector<RegisterRepoImpl>().resendActivationCode(
        email: emailController.text,
      );

      result.fold(
        (failure) => Helper.showSnackBar(
          "Échec de l'envoi du code de vérification. Veuillez réessayer.",
          context,
          SnackBarType.error,
        ),
        (response) => Helper.showSnackBar(
          'Le code de vérification a été renvoyé avec succès.',
          context,
          SnackBarType.success,
        ),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> validateActivationCode({required BuildContext context}) async {
    try {
      isLoading.value = true;
      final result = await injector<RegisterRepoImpl>().validateActivationCode(
        activationCode: verificationCode.value,
        email: emailController.text,
      );

      result.fold(
        (failure) => Helper.showSnackBar(
          'Le code de vérification est incorrect',
          context,
          SnackBarType.error,
        ),
        (response) async {
          if (response != null && response['data']?['token'] != null) {
            await injector<HiveHelper>().setToken(response['data']['token']);
            await Get.to(() => const RegisterScreenTwo());
          }
        },
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getAllOrganization() async {
    try {
      final result = await injector<HomeRepoImpl>().getAllOrganizations();
      result.fold(
        (failure) => null, // Silently handle failure
        (organizations) {
          if (organizations != null && organizations.isNotEmpty) {
            organizationList.assignAll(organizations);
          }
        },
      );
    } catch (e) {
      // Log error if needed
    }
  }

  void clearData() {
    currentStep.value = 0;
    verificationCode.value = 0;
    isLoading.value = false;
    showError.value = false;
    isAccepted.value = false;
    selectedOrganization.value = null;
    resetFormKeys();

    // Clear controllers
    nameController.clear();
    lastNameController.clear();
    emailController.clear();
    functionController.clear();
    passwordController.clear();
    organizationController.clear();

    // Reset forms
    formKeyStep1.currentState?.reset();
    formKeyStep2.currentState?.reset();
  }

  @override
  void onClose() {
    // Dispose controllers
    nameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    functionController.dispose();
    passwordController.dispose();
    organizationController.dispose();
    super.onClose();
  }
}
