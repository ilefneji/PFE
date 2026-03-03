import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/config.dart';
import '../../../../core/core.dart';
import '../manager/controllers/change_password_controller.dart';

class ChangePasswordScreen extends StatelessWidget {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    final controller = Get.find<ChangePasswordController>();

    return Scaffold(
      backgroundColor: Colors.white,
      key: scaffoldKey,
      appBar: CustomAppBar(
        backButtonCallback: () {},
        scaffoldKey: scaffoldKey,
        title: 'Changer le mot de passe',
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'votre mot de passe doit comporter au moins 8 caractères et doit inclure une combinaison de chiffres, de lettres et de caractères spéciaux (!@%)',
                        style: AppTextStyles.settingsStyle.copyWith(
                          fontSize: 16,
                          color: const Color(0xffA1A1AA),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Form(
                        key: controller.formChangePasswordKey,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10.0),
                          child: Column(
                            children: [
                              CustomInputField(
                                label: 'Mot de passe',
                                controller: controller.currentPasswordController,
                                obscureText: true,
                                validator: (p) => Validators.validatePassword(p),
                              ),
                              const SizedBox(height: 3),
                              CustomInputField(
                                label: 'Nouveau mot de passe',
                                controller: controller.newPasswordController,
                                obscureText: true,
                                validator: (p) => Validators.validatePassword(p),
                              ),
                              const SizedBox(height: 3),
                              CustomInputField(
                                label: 'Confirmer le nouveau mot de passe',
                                controller: controller.confirmPasswordController,
                                obscureText: true,
                                validator: (p) => Validators.validateConfirmPassword(p, controller.newPasswordController.text),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.only(bottom: 10.0),
                child: Column(
                  children: [
                    const Divider(height: 20),

                    CustomButton(
                      onPressed: () {
                        controller.changePassword(context);
                      },
                      title: 'Terminer',
                      isLoading: controller.isLoading,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
