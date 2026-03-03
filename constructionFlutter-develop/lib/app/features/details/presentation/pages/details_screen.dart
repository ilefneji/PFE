import 'package:constructionflutter/app/config/app_colors.dart';
import 'package:constructionflutter/app/config/app_images.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart'; // Import the Get package

import '../../../../config/app_text_styles.dart';
import '../../../../core/widgets/custom_appbar.dart';
import '../manager/controllers/details_controller.dart';
import '../widgets/costum_tile.dart';

class DetailsScreen extends StatelessWidget {
  const DetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<DetailsController>();
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

    return Scaffold(
      key: scaffoldKey,
      resizeToAvoidBottomInset: true,
      // Set this to true
      appBar:  CustomAppBar(
        scaffoldKey: scaffoldKey,
        isMainMenu: true,
        title: 'Détails',
      ),
      backgroundColor: Colors.white,
      body: Column(
        children: [
          const SizedBox(
            height: 30,
          ),
          const SizedBox(
            width: 70,
            height: 70,
            child: CircleAvatar(
              backgroundImage: AssetImage(AppImages.profileImage),
            ),
          ),

          Text(
            "Roronoa.Zoro@gmail.com",
            textAlign: TextAlign.center,
            style: AppTextStyles.settingsStyle.copyWith(fontSize: 12, color: AppColors.greyColor400),
          ),
          Text(
            "+216 20 000 000",
            textAlign: TextAlign.center,
            style: AppTextStyles.settingsStyle.copyWith(fontSize: 12, color: AppColors.greyColor400),
          ),
          SizedBox(
            height: 10,
          ),
          const CustomTileDetails(
            title: 'Paramètres',
          ),
          const CustomTileDetails(
            title: 'Information',
          ),
          const CustomTileDetails(
            title: 'Adhésion',
          ),
          CustomTileDetails(
            title: 'Déconnexion',
            hasIcon: false,
            onTap: () => controller.logout(),
          ),
        ],
      ),
    );
  }
}
