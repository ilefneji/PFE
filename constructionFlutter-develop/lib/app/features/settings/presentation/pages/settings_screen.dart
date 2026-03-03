import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_advanced_avatar/flutter_advanced_avatar.dart';
import 'package:get/get.dart';

import '../../../../config/config.dart';
import '../../../../core/core.dart';
import '../manager/controllers/settings_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    final controller = Get.find<SettingsController>();

    return Scaffold(
      key: scaffoldKey,
      backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        backButtonCallback: () {},
        scaffoldKey: scaffoldKey,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ProfileImage(controller: controller),
              const SizedBox(height: 20),
              CustomButton(
                onPressed: () async {
                  await controller.selectAndUploadProfileImage(context);
                },
                title: 'Modifier la photo du profil',
                color: AppColors.white,
                hasBorder: true,
                width: MediaQuery.of(context).size.width * 0.65,
              ),
              const SizedBox(height: 20),
              Form(
                key: controller.formKeySettings,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10.0),
                  child: Column(
                    children: [
                      CustomInputField(
                        label: 'Nom',
                        controller: controller.nameController,
                        validator: (value) =>
                            Validators.validateNullOrEmpty(value),
                      ),
                      const SizedBox(height: 3),
                      CustomInputField(
                        label: 'Prénom',
                        controller: controller.firstNameController,
                        validator: (value) =>
                            Validators.validateNullOrEmpty(value),
                      ),
                      const SizedBox(height: 3),

                      /// ✅ Always show CURRENT organization name (from DB via organizationId)
                      Obx(() {
                        final currentOrgId = controller.selectedOrganizationId.value;
                        final list = controller.organizations;

                        String currentOrgName = '—';
                        if (currentOrgId != null) {
                          for (final o in list) {
                            if ((o.id ?? 0) == currentOrgId) {
                              currentOrgName = o.name ?? '—';
                              break;
                            }
                          }
                        }

                        return CustomInputField(
                          label: 'Organisme actuel',
                          controller: TextEditingController(text: currentOrgName),
                          enabled: false,
                        );
                      }),

                      const SizedBox(height: 8),

                      /// ✅ Dropdown to choose NEW organization (saves ID)
                      Obx(() {
                        final list = controller.organizations;

                        return CustomDropdown(
                          hint: 'Sélectionner un organisme'.obs,
                          label: 'Changer organisme',
                          options: list.map((e) => e.name ?? '').toList(),
                          ids: list.map((e) => (e.id ?? 0).toString()).toList(),
                          onChanged: (val) {
                            final id = int.tryParse(val.toString());
                            if (id != null) {
                              controller.selectedOrganizationId.value = id;
                            }
                            controller.onOrganizationSelected(val);
                          },
                        );
                      }),

                      const SizedBox(height: 3),
                      CustomInputField(
                        label: 'Email',
                        controller: controller.emailController,
                        enabled: false,
                      ),
                      const SizedBox(height: 3),
                      CustomInputField(
                        label: 'Fonction',
                        controller: controller.roleController,
                        validator: (value) =>
                            Validators.validateNullOrEmpty(value),
                      ),
                      const Divider(height: 40),
                      CustomButton(
                        onPressed: () {
                          controller.updateUser(context: context);
                        },
                        title: 'Enregistrer',
                        isLoading: controller.isLoadingForm,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProfileImage extends StatelessWidget {
  final SettingsController controller;

  const ProfileImage({required this.controller, super.key});

  @override
  Widget build(BuildContext context) => Obx(
        () => controller.isLoading.value
            ? Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.black.withOpacity(0.3),
                    ),
                    height: 100,
                    width: 100,
                  ),
                  const CircularProgressIndicator(
                    strokeWidth: 1,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ],
              )
            : controller.imagePath.value.isNotEmpty
                ? CachedNetworkImage(
                    imageBuilder: (context, imageProvider) => CircleAvatar(
                      radius: 50,
                      backgroundImage: imageProvider,
                    ),
                    fit: BoxFit.cover,
                    height: 100,
                    width: 100,
                    imageUrl:
                        '${BaseUrlConfig.getBaseUrl}/${controller.imagePath.value}',
                    placeholder: (context, url) =>
                        const CircularProgressIndicator(strokeWidth: 1),
                    errorWidget: (context, url, error) =>
                        const Icon(Icons.error),
                  )
                : AdvancedAvatar(
                    size: 100,
                    statusSize: 4,
                    style: AppTextStyles.settingsStyle.copyWith(
                      fontSize: 17,
                      color: Colors.white,
                    ),
                    name:
                        '${controller.user?.firstname} ${controller.user?.lastname}',
                    decoration: const BoxDecoration(
                      color: AppColors.primaryColor,
                      shape: BoxShape.circle,
                    ),
                  ),
      );
}