import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../../config/config.dart';
import '../../../../core/helpers/helpers.dart';
import '../../../../core/widgets/custom_avatar_widget.dart';
import '../../data/models/folder_model.dart';
import '../manager/controllers/folder_controller.dart';
import '../pages/folder/show_details_folder_screen.dart';

class FolderCardWidget extends StatelessWidget {
  final FolderModel? folderModel;
  final bool fileSelectionMode;

  const FolderCardWidget({
    required this.folderModel, 
    this.fileSelectionMode = false,
    super.key
  });

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => FolderDetailScreen(
                folderModel: folderModel!,
                fileSelectionMode: fileSelectionMode,
              ),
            ),
          );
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
          const Icon(
            Icons.folder_copy_outlined,
            color: AppColors.grey,
            size: 22,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              folderModel?.name ?? '',
              style: AppTextStyles.cardStyle,
            ),
          ),
          PopupMenuButton<String>(
            color: Colors.white,
            elevation: 0,
            onSelected: (value) {
              if (value == 'supprimer') {
                Helper.showDeleteConfirmationDialog(context, () {
                  Get.find<FolderController>().deleteFolder(folderModel?.id, context);
                });
              } else if (value == 'modifier') {
                Helper.updatePopUp(
                  context: context,
                  actualName: folderModel?.name ?? '',
                  label: 'Nom du nouveau fichier',
                  isLoading: Get.find<FolderController>().isLoading,
                  onUpdate: (newName) async => await Get.find<FolderController>().updateFolder(
                    folderModel!.id!,
                    newName,
                    context,
                  ),
                );
              }
            },
            itemBuilder: (BuildContext context) => [
              PopupMenuItem(
                value: 'modifier',
                child: Row(
                  children: [
                    const Icon(Icons.drive_file_rename_outline_rounded),
                    const SizedBox(
                      width: 8,
                    ),
                    Text(
                      'Renommer',
                      style: AppTextStyles.activityCardStyle.copyWith(
                        fontSize: 12,
                        color: AppColors.black,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'supprimer',
                child: Row(
                  children: [
                    const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.danger,
                    ),
                    const SizedBox(
                      width: 8,
                    ),
                    Text(
                      'Supprimer',
                      style: AppTextStyles.activityCardStyle.copyWith(
                        fontSize: 12,
                        color: AppColors.danger,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            icon: SvgPicture.asset(
              AppImages.moreIcon,
              height: 30,
              width: 30,
            ),
          ),
        ],
      );

  Widget _bodyWidget() => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${(folderModel?.count?.files ?? 0) + (folderModel?.count?.children ?? 0)} Fichiers',
            style: AppTextStyles.activityCardStyle.copyWith(
              fontSize: 10,
            ),
          ),
          const Spacer(),
          Row(
            children: [
              Text(
                'Dernière mise à jour ${Helper.formatDate(folderModel!.updatedAt!)}',
                style: AppTextStyles.activityCardStyle.copyWith(
                  fontSize: 10,
                ),
              ),
              const SizedBox(width: 8),
              const CustomAvatar(
                borderWidth: 2,
                radius: 12,
                isActive: false,
              ),
            ],
          ),
        ],
      );
}
