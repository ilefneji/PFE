import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/config.dart';
import '../../../../core/core.dart';
import '../manager/controllers/change_password_controller.dart';
import 'change_password_screen.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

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
        title: 'Sécurité et gestion de compte',
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildMenuItem(Icons.password, 'Changer le mot de passe', () {
            Get.to(ChangePasswordScreen());
          }),
          const SizedBox(
            height: 15,
          ),
          _buildMenuItem(Icons.person, 'Supprimer le compte', () => {
            controller.showDeleteProfileDialog(context),
          }),
        ],
      ),
    );
  }
}

Widget _buildMenuItem(
  IconData icon,
  String itemName,
  VoidCallback onPressed,
) {
  final colorText = icon == Icons.person ? const Color(0xffEE3124) : Colors.black;
  final colorIcon = icon == Icons.person ? const Color(0xffEE3124) : AppColors.grey700;

  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 15),
    child: SizedBox(
      height: 40,
      width: 260,
      child: TextButton(
        onPressed: onPressed,
        child: Row(
          children: [
            Icon(
              icon,
              color: colorIcon,
              size: 20,
            ),
            const SizedBox(width: 10),
            Text(
              itemName,
              style: AppTextStyles.settingsStyle.copyWith(
                fontSize: 14,
                color: colorText,
                fontWeight: icon == Icons.person ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
