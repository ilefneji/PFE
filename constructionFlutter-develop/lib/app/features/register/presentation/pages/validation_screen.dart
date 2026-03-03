import 'package:flutter/material.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../../config/config.dart';
import '../../../../core/core.dart';
import '../manager/controllers/register_controller.dart';

class ValidationScreen extends StatelessWidget {
  const ValidationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<RegisterController>();

    return Scaffold(
      body: Center(
        // Use Center widget to ensure everything is centered
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double height = constraints.maxHeight;
            final double width = constraints.maxWidth;

            return SingleChildScrollView(
              child: SizedBox(
                width: width * 0.85,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: height * 0.12),
                    // Adjust height as a percentage of screen height
                    SvgPicture.asset(
                      AppImages.logo,
                      height: width *
                          0.25, // Adjust height as a percentage of screen width
                    ),
                    SizedBox(height: height * 0.10),
                    // Adjust height as a percentage of screen height
                    Text(
                      'Activation code membre',
                      style: AppTextStyles.firstScreenTextStyle.copyWith(
                        fontSize: width * 0.06,
                        // Adjust font size as a percentage of screen width
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: height * 0.03),
                    // Adjust height as a percentage of screen height
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: width * 0.04),
                      // Adjust padding as a percentage of screen width
                      child: Text(
                        'Un email vient de vous être envoyé à l’adresse renseignée avec un code. Merci de renseigné ce code ici pour finaliser votre inscription',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.firstScreenTextStyle.copyWith(
                          fontSize: width * 0.035,
                          // Adjust font size as a percentage of screen width
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    SizedBox(height: height * 0.03),
                    // Adjust height as a percentage of screen height
                    OtpTextField(
                      alignment: Alignment.topCenter,
                      borderColor: AppColors.greyColor400,
                      fieldHeight: height * 0.08,
                      // Adjust height as a percentage of screen height
                      fieldWidth: height * 0.08,
                      // Adjust width as a percentage of screen width
                      focusedBorderColor: AppColors.primaryColor,
                      showFieldAsBox: true,
                      contentPadding: EdgeInsets.only(bottom: height * 0.015),
                      // Adjust padding as a percentage of screen height
                      borderRadius: const BorderRadius.all(
                          Radius.circular(AppBorderRadius.small)),
                      onCodeChanged: (String code) {
                        // Handle validation or checks here if needed
                      },
                      textStyle: AppTextStyles.textStyleButton.copyWith(
                        color: Colors.black,
                        fontSize: width *
                            0.04, // Adjust font size as a percentage of screen width
                      ),
                      onSubmit: (String verificationCode) {
                        controller.verificationCode.value =
                            int.parse(verificationCode);
                      },
                    ),
                    SizedBox(height: height * 0.10),
                    // Adjust height as a percentage of screen height
                    CustomButton(
                      hasBorder: true,
                      color: Colors.white,
                      title: 'Renvoyer le code',
                      onPressed: () {
                        controller.resendActivationCode(context: context);
                      },
                    ),
                    SizedBox(height: height * 0.02),
                    // Adjust height as a percentage of screen height
                    CustomButton(
                      title: 'Valider',
                      onPressed: () {
                        controller.validateActivationCode(context: context);
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
