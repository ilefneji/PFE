import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../../config/config.dart';
import '../../../../core/core.dart';

class FistScreen extends StatelessWidget {
  const FistScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final double height = constraints.maxHeight;
          final double width = constraints.maxWidth;

          return Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: width * 0.05), // Responsive padding
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: height * 0.12), // Responsive spacing
                  SvgPicture.asset(
                    AppImages.logo,
                    height: height * 0.15, // Responsive logo height
                  ),
                  SizedBox(height: height * 0.12), // Responsive spacing
                  Text(
                    'Bienvenue',
                    style: AppTextStyles.firstScreenTextStyle.copyWith(
                      fontSize: width * 0.065, // Responsive font size
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: height * 0.08), // Responsive spacing
                  Text(
                    'Bienvenue sur PI Project \nVotre espace digital pour piloter, maîtriser et centraliser tous vos projets.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.firstScreenTextStyle.copyWith(
                      fontSize: width * 0.04, // Responsive font size
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  SizedBox(height: height * 0.05), // Responsive spacing
                  CustomButton(
                    title: LanguageGlobalVar.REGISTER.tr,
                    onPressed: () {
                      Get.offNamed(AppRoutes.REGISTER);
                    },
                  ),
                  SizedBox(height: height * 0.02), // Responsive spacing between buttons
                  CustomButton(
                    hasBorder: true,
                    color: Colors.white,
                    title: LanguageGlobalVar.BTN_LOGIN.tr,
                    onPressed: () {
                      Get.offNamed(AppRoutes.LOGIN);
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
}
