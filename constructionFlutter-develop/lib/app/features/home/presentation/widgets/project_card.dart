import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/config.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/widgets/custom_avatar_widget.dart';
import '../../../../core/widgets/custom_avatars_list.dart';
import '../../../../core/widgets/reserve_count_widget.dart';
import '../../home.dart';

class CustomProjectCard extends StatelessWidget {
  final ProjectModel project;
  final VoidCallback? onDelete;
  final VoidCallback? onUpdate;

  const CustomProjectCard({
    required this.project,
    super.key,
    this.onDelete,
    this.onUpdate,
  });

  @override
  Widget build(BuildContext context) {
    final bool isArchived = project.isActive ?? false;

    return InkWell(
      onTap: () async {
        if (isArchived) {
          final homeController = Get.find<HomeController>();
          homeController.selectedItem.value = 0;
          homeController.selectedIdProject = project.id ?? 0;
          homeController.projectModel = project;
         await homeController.getProjectNameAndPermissions();
          await Get.toNamed(
            AppRoutes.PROJECT,
            arguments: {'projectModel': project},
          );
        }
      },
      child: Opacity(
        opacity: isArchived ? 1.0 : 0.5,
        child: Container(
          height: isArchived ? 90 : 120,
          margin: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AppColors.greyCard,
            borderRadius: BorderRadius.circular(16.0),
          ),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!isArchived) _buildArchivedLabel(),
                _buildProjectRow(),
                const Spacer(),
                _buildReserveWidget(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildArchivedLabel() => Padding(
      padding: const EdgeInsets.only(left: 20, top: 10),
      child: Align(
        alignment: Alignment.topRight,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(5),
          ),
          child:  Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
            child: Text(
              'Archivé',
              style: AppTextStyles.cardStyle.copyWith(
                fontSize: 10.0,
                fontWeight: FontWeight.w400,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );

  Widget _buildProjectRow() => Padding(
      padding: const EdgeInsets.only(left: 20, top: 10),
      child: Text(
        project.name ?? '',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.cardStyle.copyWith(
          fontSize: 14.0,
          fontWeight: FontWeight.w500,
        ),
      ),
    );

  Widget _buildReserveWidget() => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ReserveCountWidget(countOfReserve: project.countofReserve ?? 0),
          _buildAvatarStack(),
        ],
      ),
    );

  Widget _buildAvatarStack() {
    final avatars = project.userProjects?.where((role) => role.user != null).map((role) {
      final user = role.user!;

      return CustomAvatar(
        firstname: user.firstname,
        lastname: user.lastname,
        path: user.image?.path,
        radius: 10,
      );
    }).toList() ??
        [];

    return AvatarRow(avatars: avatars);
  }
}
