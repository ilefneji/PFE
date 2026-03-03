import 'package:constructionflutter/app/config/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../features/home/domain/services/permission_service.dart';
import '../../features/home/home.dart';
import '../helpers/helpers.dart';

class CustomFloatButton extends StatelessWidget {
  final String path;
  final Function(dynamic)? onNavigateBack;
  final String slug;

  final String name;

  const CustomFloatButton({
    required this.path,
    required this.slug,
    required this.name,
    this.onNavigateBack,
    super.key,
  });

  @override
  Widget build(BuildContext context) => FloatingActionButton.small(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(50)),
        ),
        onPressed: () async {
          if (!PermissionService(Get.find<HomeController>().permissionModel)
              .hasPermission('${slug}_create') && slug != 'project') {
            Helper.showPermissionAlert(
                "Vous n'avez pas la permission de créer un $name");
            return;
          }
          final result = await Get.toNamed(path);
          if (onNavigateBack != null) {
            onNavigateBack!(result);
          }
        },
        backgroundColor: AppColors.primaryColor,
        child: const Icon(
          Icons.add,
          color: Colors.white,
          size: 20,
        ),
      );
}
