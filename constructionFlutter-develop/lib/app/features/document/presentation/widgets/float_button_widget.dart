import 'package:constructionflutter/app/config/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/app_text_styles.dart';
import '../../../../core/helpers/helpers.dart';
import '../../../home/domain/services/permission_service.dart';
import '../../../home/presentation/manager/controllers/home_controller.dart';
import '../manager/controllers/folder_controller.dart';

class CustomExpandableFloatButton extends StatefulWidget {
  final String newFilePath;
  final String newFolderPath;
  final int? idFolder;
  final String? slug;

  const CustomExpandableFloatButton({
    required this.newFilePath,
    required this.newFolderPath,
    required this.idFolder,
    required this.slug,
    super.key,
  });

  @override
  _CustomExpandableFloatButtonState createState() =>
      _CustomExpandableFloatButtonState();
}

class _CustomExpandableFloatButtonState
    extends State<CustomExpandableFloatButton>
    with SingleTickerProviderStateMixin {
  bool isExpanded = false;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  // Constants for button positions
  static const double _buttonSpacing = 60.0;
  static const double _mainButtonSize = 50.0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleExpand() {
    setState(() {
      isExpanded = !isExpanded;
      if (isExpanded) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) => Stack(
        alignment: Alignment.bottomRight,
        children: [
          if (isExpanded && widget.idFolder != null)
            _buildFloatingActionButton(
              label: 'Nouveau fichier',
              icon: Icons.insert_drive_file,
              onPressed: () {
                if (!PermissionService(Get.find<HomeController>().permissionModel)
                    .hasPermission('create_${widget.slug}')) {
                  Helper.showPermissionAlert(
                      "Vous n'avez pas la permission de créer un fichier");
                  return;
                }
                Get.toNamed(widget.newFilePath);
                Get.find<FolderController>().idFolder = widget.idFolder;
              },
              position: _buttonSpacing,
              heroTag: 'new_file_button',
            ),
          if (isExpanded)
            _buildFloatingActionButton(
              label: 'Nouveau dossier',
              icon: Icons.folder,
              onPressed: () {
                if (!PermissionService(Get.find<HomeController>().permissionModel)
                    .hasPermission('create_${widget.slug}')) {
                  Helper.showPermissionAlert(
                      "Vous n'avez pas la permission de créer un dossier");
                  return;
                }
                Get.toNamed(widget.newFolderPath);
                Get.find<FolderController>().idFolder = widget.idFolder;
              },
              position:
                  widget.idFolder == null ? _buttonSpacing : _buttonSpacing * 2,
              heroTag: 'new_folder_button',
            ),
          FloatingActionButton.small(
            shape: const CircleBorder(),
            heroTag: 'main_button',
            onPressed: _toggleExpand,
            backgroundColor: AppColors.primaryColor,
            child: Icon(
              isExpanded ? Icons.close : Icons.add,
              color: Colors.white,
              size: 20,
            ),
          ),
        ],
      );

  Widget _buildFloatingActionButton({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
    required double position,
    required String heroTag,
  }) {
    final textStyle = AppTextStyles.detailProjectStyle.copyWith(
      fontSize: MediaQuery.of(context).size.width < 360 ? 10 : 12,
      color: AppColors.white,
      fontWeight: FontWeight.w400,
    );

    return ScaleTransition(
      scale: _scaleAnimation,
      child: Padding(
        padding: EdgeInsets.only(bottom: position),
        child: FloatingActionButton.extended(
          heroTag: heroTag,
          onPressed: onPressed,
          backgroundColor: AppColors.primaryColor,
          icon: Icon(icon, color: Colors.white, size: 20),
          label: Text(label, style: textStyle),
          tooltip: label,
        ),
      ),
    );
  }
}
