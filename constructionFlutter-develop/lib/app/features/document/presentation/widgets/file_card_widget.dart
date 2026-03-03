import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as p;
import 'package:image_picker/image_picker.dart';

import '../../../../config/config.dart';
import '../../../../core/helpers/helpers.dart';
import '../../../reserves/presentation/manager/controllers/reserve_controller.dart';
import '../../data/models/file_model.dart';
import '../manager/controllers/file_controller.dart';
import '../manager/controllers/folder_controller.dart';

class FileCardWidget extends StatelessWidget {
  final FileModel? fileModel;
  final bool fileSelectionMode;

  const FileCardWidget(
      {required this.fileModel, this.fileSelectionMode = false, super.key});

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: () {
          // Normal behavior - open the file
          Get.find<FileController>().openOrDownloadPdf(
              fileModel?.path, fileModel?.name ?? '-', context);
        },
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppBorderRadius.medium),
            color: AppColors.greyCard,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildProjectRow(context),
                const SizedBox(height: 16),
                _bodyWidget(),
              ],
            ),
          ),
        ),
      );

  Widget _buildProjectRow(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Get.find<FolderController>().getIconFromPath(fileModel?.path ?? ''),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              fileModel?.name ?? '',
              style: AppTextStyles.cardStyle,
            ),
          ),
          Positioned(
            top: -10,
            right: -3,
            child: IconButton(
              icon: SvgPicture.asset(
                AppImages.moreIcon,
                height: 20,
                width: 20,
              ),
              onPressed: () {
                _showOptionsMenu(context);
              },
            ),
          ),
        ],
      );

  Widget _bodyWidget() => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            fileModel?.size ?? 'N/A',
            style: AppTextStyles.activityCardStyle.copyWith(
              fontSize: 10,
            ),
          ),
        ],
      );

  void _showOptionsMenu(BuildContext contextCard) {
    final RenderBox button = contextCard.findRenderObject() as RenderBox;
    final RenderBox overlay =
        Overlay.of(contextCard).context.findRenderObject() as RenderBox;
    final RelativeRect position = RelativeRect.fromRect(
      Rect.fromPoints(
        button.localToGlobal(Offset.zero, ancestor: overlay),
        button.localToGlobal(button.size.bottomRight(Offset.zero),
            ancestor: overlay),
      ),
      Offset.zero & overlay.size,
    );

    showModalBottomSheet(
      context: contextCard,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 8),
              height: 4,
              width: 40,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                fileModel?.name ?? 'Options',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const Divider(height: 1),
            _buildOptionItem(
              icon: Icons.download,
              iconColor: AppColors.primaryColor,
              label: 'Télécharger',
              onTap: () {
                Navigator.pop(context);
                Get.find<FileController>().downloadFile(
                    fileModel?.path ?? '', fileModel?.name ?? '-', context);
              },
            ),
            _buildOptionItem(
              icon: Icons.visibility,
              iconColor: AppColors.primaryColor,
              label: 'Afficher',
              onTap: () {
                Navigator.pop(context);
                Get.find<FileController>().viewFile(fileModel?.path ?? '');
              },
            ),
            _buildOptionItem(
              icon: Icons.copy,
              iconColor: AppColors.primaryColor,
              label: 'Transférer vers plan',
              onTap: () {
                Navigator.pop(context);
                Get.find<FileController>().transfertToPlan(
                    context: contextCard,
                    name: fileModel?.name ?? '',
                    fileId: fileModel?.id ?? 0);
              },
            ),
            _buildOptionItem(
              icon: Icons.delete,
              iconColor: Colors.red,
              label: 'Supprimer',
              onTap: () {
                Navigator.pop(context);
                Get.find<FileController>()
                    .deleteFile(fileModel?.id ?? 0, context);
              },
              isLast: true,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionItem({
    required IconData icon,
    required Color iconColor,
    required String label,
    required VoidCallback onTap,
    bool isLast = false,
  }) =>
      InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.cardStyle.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: isLast && iconColor == Colors.red
                        ? Colors.red
                        : Colors.black87,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}
