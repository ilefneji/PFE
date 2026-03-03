import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../core/core.dart';
import '../../../../../core/helpers/helpers.dart';
import '../../../../../core/helpers/failure_helper.dart';
import '../../../../login/data/models/user.dart';
import '../../../../register/data/repositories/register_repo.dart';
import '../../../data/repositories/settings_repo.dart';

class SettingsController extends GetxController {
  final GlobalKey<FormState> formKeySettings = GlobalKey<FormState>();
  final GlobalKey<FormState> formChangePasswordKey = GlobalKey<FormState>();

  /// change password
  final TextEditingController currentPasswordController =
      TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  /// change profile data
  final TextEditingController nameController = TextEditingController();
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController organizationController =
      TextEditingController(); // display only
  final TextEditingController emailController = TextEditingController();
  final TextEditingController roleController = TextEditingController();

  final RxBool isLoading = false.obs; // image upload loader
  final RxBool isLoadingForm = false.obs; // update profile loader
  final RxString imagePath = ''.obs;

  /// list from DB
  final organizations = <Organization>[].obs;

  /// selected org id (for UI sync + sent to backend)
  final RxnInt selectedOrganizationId = RxnInt();

  final User? user = injector<HiveHelper>().getUser();

  @override
  void onInit() {
    super.onInit();

    if (user != null) {
      nameController.text = user?.lastname ?? '';
      firstNameController.text = user?.firstname ?? '';
      emailController.text = user?.email ?? '';
      roleController.text = user?.function ?? '';
      imagePath.value = user?.image?.path ?? '';

      selectedOrganizationId.value = user?.organizationId;
      organizationController.text = user?.organization?.name ?? '';
    }

    fetchOrganizations();
  }

  @override
  void onClose() {
    // profile
    nameController.dispose();
    firstNameController.dispose();
    organizationController.dispose();
    emailController.dispose();
    roleController.dispose();

    // password
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();

    super.onClose();
  }

  Future<void> fetchOrganizations() async {
    try {
      final result = await injector<SettingsRepoImpl>().getOrganizations();

      result.fold(
        (_) {},
        (data) {
          if (data == null) return;
          if (data is! Map<String, dynamic>) return;

          final payload = data['data'];

          List<dynamic> rawList = [];

          // Case A: { data: [ ... ] }
          if (payload is List) {
            rawList = payload;
          }
          // Case B: { data: { organizations: [ ... ] } }
          else if (payload is Map<String, dynamic> &&
              payload['organizations'] is List) {
            rawList = payload['organizations'] as List;
          }

          final parsed = rawList
              .whereType<Map>()
              .map((e) =>
                  Organization.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList();

          organizations.assignAll(parsed);

          // sync displayed name with selected orgId if exists
          final currentId = selectedOrganizationId.value;
          if (currentId != null && organizations.isNotEmpty) {
            final current = organizations.firstWhere(
              (o) => o.id == currentId,
              orElse: () => Organization(id: null, name: null),
            );
            organizationController.text =
                current.name ?? organizationController.text;
          }
        },
      );
    } catch (_) {}
  }

  Future<void> updateUser({required BuildContext context}) async {
    if (!(formKeySettings.currentState?.validate() ?? false)) return;

    final orgId = selectedOrganizationId.value ?? user?.organizationId;
    if (orgId == null) {
      Helper.showSnackBar(
        'Veuillez sélectionner un organisme.',
        context,
        SnackBarType.error,
      );
      return;
    }

    isLoadingForm.value = true;

    try {
      final result = await injector<RegisterRepoImpl>().updateUser(
        lastName: nameController.text.trim(),
        firstName: firstNameController.text.trim(),
        userProjectPermissions: null,
        function: roleController.text.trim(),
        organizationId: orgId,
      );

      await result.fold<Future<void>>(
        (l) async {
          FailureHelper.instance.handleFailures(l, context);
        },
        (r) async {
          if (r?.user == null) return;

          await injector<HiveHelper>().setUser(r!.user!);

          // refresh UI
          selectedOrganizationId.value = r.user!.organizationId;
          organizationController.text =
              r.user!.organization?.name ?? organizationController.text;

          Helper.showSnackBar(
            'Votre profil a été mis à jour avec succès',
            context,
            SnackBarType.success,
          );
        },
      );
    } catch (_) {
      Helper.showSnackBar(
        'Une erreur est survenue. Veuillez réessayer.',
        context,
        SnackBarType.error,
      );
    } finally {
      isLoadingForm.value = false;
    }
  }

  Future<void> selectAndUploadProfileImage(BuildContext context) async {
    final XFile? selectedImage = await Helper.getImageFromGallery();

    if (selectedImage == null) {
      Helper.showSnackBar(
        'Aucune image sélectionnée.',
        context,
        SnackBarType.error,
      );
      return;
    }

    isLoading.value = true;

    try {
      final resultImage = await Helper.uploadFile(selectedImage);
      final int imageId = resultImage['fileId'];

      final result = await injector<SettingsRepoImpl>().updateImageProfile(
        userId: user!.id!,
        imageId: imageId,
      );

      await result.fold<Future<void>>(
        (failure) async {
          Helper.showSnackBar(
            failure.message,
            context,
            SnackBarType.error,
          );
        },
        (jsonResponse) async {
          if (jsonResponse == null) return;

          final newPath = jsonResponse['data']['user']['image']['path'];
          imagePath.value = newPath;

          await injector<HiveHelper>()
              .setUser(User.fromJson(jsonResponse['data']['user']));

          Helper.showSnackBar(
            'Image de profil mise à jour avec succès.',
            context,
            SnackBarType.success,
          );
        },
      );
    } catch (e) {
      Helper.showSnackBar(
        "Erreur lors de l'upload de l'image: ${e.toString()}",
        context,
        SnackBarType.error,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Robust: supports dropdown returning ID ("1") or name ("Bureau d’étude")
 void onOrganizationSelected(dynamic selectedValue) {
  if (selectedValue == null) return;

  final v = selectedValue.toString().trim();
  if (v.isEmpty) return;

  // Case 1: dropdown returned an ID like "1"
  final int? maybeId = int.tryParse(v);
  if (maybeId != null) {
    selectedOrganizationId.value = maybeId;

    final found = organizations.firstWhere(
      (o) => o.id == maybeId,
      orElse: () => Organization(id: null, name: null),
    );

    organizationController.text = found.name ?? organizationController.text;

    debugPrint('[Settings] Org selected by ID => $maybeId / ${organizationController.text}');
    return;
  }

  // Case 2: dropdown returned a NAME like "Bureau d’étude"
  organizationController.text = v;

  final found = organizations.firstWhere(
    (o) => (o.name ?? '').trim() == v,
    orElse: () => Organization(id: null, name: null),
  );

  selectedOrganizationId.value = found.id;

  debugPrint('[Settings] Org selected by NAME => ${found.id} / $v');
}
}