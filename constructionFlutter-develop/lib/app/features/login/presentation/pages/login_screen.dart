import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../../config/config.dart';
import '../../../../core/core.dart';
import '../../../../core/services/microsoft_auth_service.dart';
import '../manager/controllers/login_controller.dart';
import '../widgets/connect_with_widget.dart';
import '../widgets/or_widget.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<LoginController>();
    final height = MediaQuery.of(context).size.height;

    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: SizedBox(
            height: height - MediaQuery.of(context).padding.top,
            child: Column(
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      connectWithWidgets(controller, context),
                      formWidget(controller, context),
                      dontHaveAccountWidget(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget formWidget(LoginController controller, BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final double height = MediaQuery.of(context).size.height;

    return Container(
      width: width * 0.85,
      child: Form(
        key: controller.formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomInputField(
              label: LanguageGlobalVar.EMAIL.tr,
              controller: controller.emailController,
              validator: (m) => Validators.validateEmail(m),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
            ),
            SizedBox(height: height * 0.02),
            CustomInputField(
              label: LanguageGlobalVar.PASSWORD.tr,
              controller: controller.passwordController,
              validator: (m) => Validators.validatePassword(m),
              obscureText: true,
              textInputAction: TextInputAction.done,
            ),
            SizedBox(height: height * 0.02),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                GestureDetector(
                  onTap: () => Get.toNamed(AppRoutes.FORGOT_PASSWORD),
                  child: Text(
                    'Mot de passe oublié ?',
                    style: AppTextStyles.connectWithStyle.copyWith(fontSize: 12),
                  ),
                ),
              ],
            ),
            SizedBox(height: height * 0.03),
          CustomButton(
              title: LanguageGlobalVar.BTN_LOGIN.tr,
              onPressed: () => controller.login(context: context),
              isLoading: controller.isLoading,
            ),
          ],
        ),
      ),
    );
  }

  Widget connectWithWidgets(LoginController controller, BuildContext context) {
    final double height = MediaQuery.of(context).size.height;
    final double width = MediaQuery.of(context).size.width;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(height: height * 0.02),
        SvgPicture.asset(
          AppImages.logo,
          width: width * 0.4,
        ),
        SizedBox(height: height * 0.04),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ConnectWithWidget(
              onPressed: () => controller.handleGoogleSignIn(context: context,isLogin: true),
              icon: AppImages.googleIcon,
            ),
            SizedBox(width: width * 0.05),
            ConnectWithWidget(
              onPressed: () async {
                await controller.handleMicrosoftSignIn(context: context);
              },
              icon: AppImages.microsoftIcon,
            ),
            SizedBox(width: width * 0.05),
            if (Platform.isIOS || Platform.isMacOS)
              ConnectWithWidget(
                onPressed: () => controller.handleAppleSignIn(context: context),
                icon: AppImages.appleIcon,
              )
            else
              Opacity(
                opacity: 0.5,
                child: ConnectWithWidget(
                  onPressed: (){}, // Disabled for non-Apple platforms
                  icon: AppImages.appleIcon,
                ),
              ),
          ],
        ),
        SizedBox(height: height * 0.03),
        const DividerWithOr(),
      ],
    );
  }

  Widget dontHaveAccountWidget() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Vous n'avez pas de compte ? ",
              style: AppTextStyles.connectWithStyle.copyWith(
                fontSize: 12,
                color: Colors.black,
              ),
            ),
            GestureDetector(
              onTap: () => Get.offNamed(AppRoutes.REGISTER),
              child: Text(
                "S'inscrire",
                style: AppTextStyles.connectWithStyle.copyWith(fontSize: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
      ],
    );
  }
}
