import 'package:flutter/material.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../../config/config.dart';
import '../../../../core/core.dart';
import '../manager/controllers/forget_password_controller.dart';

class ForgetPasswordScreen extends StatelessWidget {
  const ForgetPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ForgetPasswordController()); // Initialize ForgetPasswordController
    final double height = MediaQuery.of(context).size.height;
    final double width = MediaQuery.of(context).size.width;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.white,
      body: Obx(
            () => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: IntrinsicHeight(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(height: height * 0.08), // Top spacing

                  // Logo Section
                  SvgPicture.asset(
                    AppImages.logo,
                    width: width * 0.35, // Logo size relative to screen width
                  ),

                  SizedBox(height: height * 0.02), // Space between logo and text

                  // Text Section - Varies depending on step
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: width * 0.1),
                    child: Column(
                      children: [
                        Text(
                          _getStepTitle(controller.step.value),
                          textAlign: TextAlign.center,
                          style: AppTextStyles.firstScreenTextStyle.copyWith(
                            fontSize: width * 0.06, // Responsive font size
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: height * 0.015), // Space between text
                        Text(
                          _getStepDescription(controller.step.value),
                          textAlign: TextAlign.center,
                          style: AppTextStyles.firstScreenTextStyle.copyWith(
                            fontSize: width * 0.04, // Responsive font size
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),


                  // Form Section - Switches based on step
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: width * 0.08),
                    child: _getStepForm(controller, context),
                  ),

                  SizedBox(height: height * 0.04), // Bottom spacing
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Get step title based on the current step
  String _getStepTitle(int step , ) {
    switch (step) {
      case 0:
        return 'Vous avez oublié votre mot de passe ?';
      case 1:
        return 'Confirmez votre compte';
      case 2:
        return 'Nouveau mot de passe';
      case 3:
        return 'Mot de passe modifié';
      default:
        return '';
    }
  }

  // Get step description based on the current step
  String _getStepDescription(int step) {
    switch (step) {
      case 0:
        return 'Ne vous inquiétez pas, ça arrive. Veuillez saisir l’adresse Email associée à votre compte';
      case 1:
        return 'Un email vient de vous être envoyé à l’adresse renseignée avec un code. Merci de renseigné ce code ici pour confirmer votre compte';
      case 2:
        return '';
      case 3:
        return 'votre mot de passe a été modifié avec succés';

      default:
        return '';
    }
  }

  // Get form widget based on the current step
  Widget _getStepForm(ForgetPasswordController controller, BuildContext context) {
    switch (controller.step.value) {
      case 0:
        return _emailForm(controller, context); // Email input form
      case 1:
        return _codeVerificationForm(controller, context); // Code verification form
      case 2:
        return _newPasswordForm(controller, context); //
      case 3:
        return _redirectWidget(controller, context); // New password form
      default:
        return Container();
    }
  }

  // Step 1: Email form
  Widget _emailForm(ForgetPasswordController controller, BuildContext context) => Form(
      key: controller.formKeyEmail,
      child: Column(
        children: [
          CustomInputField(
            label: 'Email',
            controller: controller.emailController,
            validator: (value) => Validators.validateEmail(value),
          ),
          const SizedBox(height: 20),
           CustomButton(
            title: 'Suivant',
            onPressed: () {
              controller.sendResetCode(context);
              controller.startCountdown();
            },
            isLoading: controller.isLoading,
          ),
        ],
      ),
    );

  // Step 2: Code verification form
  Widget _codeVerificationForm(ForgetPasswordController controller, BuildContext context) {
    final double height = MediaQuery.of(context).size.height;
    final double width = MediaQuery.of(context).size.width;
    return Form(
      key: controller.formKeyCode,
      child: Column(
        children: [
          OtpTextField(
            alignment: Alignment.topCenter,
            borderColor: AppColors.greyColor400,
            fieldHeight: height * 0.08, // Adjust height as a percentage of screen height
            fieldWidth: height * 0.08, // Adjust width as a percentage of screen width
            focusedBorderColor: AppColors.primaryColor,
            showFieldAsBox: true,
            contentPadding: EdgeInsets.only(bottom: height * 0.015), // Adjust padding as a percentage of screen height
            borderRadius: const BorderRadius.all(Radius.circular(AppBorderRadius.small)),
            onCodeChanged: (String code) {
              // Handle validation or checks here
            },
            textStyle: AppTextStyles.textStyleButton.copyWith(
              color: Colors.black,
              fontSize: width * 0.04, // Adjust font size as a percentage of screen width
            ),
            // Runs when every text field is filled
            onSubmit: (String verificationCode) {
              controller.verificationCode.value = verificationCode;
            },
          ),

          const SizedBox(height: 20),
          Obx(() => Opacity(
            opacity: controller.countdown.value == 0 ? 1.0 : 0.5, // Full opacity when countdown is 0, reduced when active
            child: CustomButton(
              hasBorder: true,
              color: Colors.white,
              title: 'Renvoyer le code (${controller.countdown.value}s)',
              onPressed: controller.countdown.value == 0
                  ? () {
                controller.resendCode(context); // Restart the countdown
                // Logic to resend code (API call) here
              }
                  : null, // Disable button while countdown is active
            ),
          ),),

          const SizedBox(height: 10),

          CustomButton(
            title: 'Vérifier',
            onPressed: () {
              controller.verifyCode(context);
            },
            isLoading: controller.isLoading,
          ),
        ],
      ),
    );
  }

  // Step 3: New password form
  Widget _newPasswordForm(ForgetPasswordController controller, BuildContext context) {
    return Form(
      key: controller.formKeyNewPassword,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomInputField(
            label: 'Nouveau mot de passe',
            controller: controller.newPasswordController,
            obscureText: true,
            validator: (value) => Validators.validatePassword(value),
          ),
          const SizedBox(height: 20),
          CustomInputField(
            label: 'Confirmer le mot de passe',
            controller: controller.confirmPasswordController,
            obscureText: true,
            validator: (value) {
              if (value != controller.newPasswordController.text) {
                return 'Les mots de passe ne correspondent pas';
              }
              return null;
            },
          ),
          const SizedBox(height: 10),
          // Password requirements section
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Le mot de passe doit contenir :',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[700],
                  ),
                ),
                const SizedBox(height: 5),
                _buildRequirement('Au moins 8 caractères'),
                _buildRequirement('Au moins une lettre majuscule'),
                _buildRequirement('Au moins une lettre minuscule'),
                _buildRequirement('Au moins un chiffre'),
                _buildRequirement('Au moins un caractère spécial (!@#\$%^&*(),.?":{}|<>)'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          CustomButton(
            title: 'Réinitialiser le mot de passe',
            onPressed: () => controller.resetPassword(context),
            isLoading: controller.isLoading,
          ),
        ],
      ),
    );
  }

  Widget _buildRequirement(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 16,
            color: Colors.grey[600],
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _redirectWidget(ForgetPasswordController controller, BuildContext context) => Form(
      key: controller.formKeyNewPassword,
      child: Column(
        children: [


          CustomButton(
            title: 'Retour au la connexion',
            onPressed: () {
              Get.offAllNamed(AppRoutes.LOGIN);
            },
          ),
        ],
      ),
    );
}
