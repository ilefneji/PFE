import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/config.dart';
import '../../../../core/core.dart';
import '../../../../core/widgets/custom_avatars_list.dart';
import '../../data/models/control_rapport_model.dart';

class EventRapportCard extends StatelessWidget {
  final EventRapportModel pv;

  const EventRapportCard({required this.pv, super.key});

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final double height = MediaQuery.of(context).size.height;

    return InkWell(
      onTap: () {
        Get.toNamed(AppRoutes.DETAILS_RE, arguments: {
          'pvModel': pv,
        });
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.greyCard,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(color: AppColors.borderGrey),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProjectRow(context, width),
            const SizedBox(height: 12),
            _buildReserveWidget(width, height),
          ],
        ),
      ),
    );
  }

  Widget _buildProjectRow(BuildContext context, double width) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 36,
            width: 36,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.borderGrey),
            ),
            child: const Icon(Icons.fact_check_outlined, color: AppColors.primaryColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pv.nom ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.cardStyle.copyWith(
                    fontSize: 14.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  pv.zone ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.cardStyle.copyWith(
                    fontSize: 12.0,
                    fontWeight: FontWeight.w400,
                    color: AppColors.grey700,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.grey700),
        ],
      );

  Widget _buildReserveWidget(double width, double height) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(child: approvedBuild()),
          const SizedBox(width: 8),
          _buildAvatarStack(),
        ],
      );

  Widget approvedBuild() {
    final int objections = pv.listObjections?.length ?? 0;
    final int files = pv.parcourir.length;
    final int participants = pv.pvUsers?.length ?? 0;

    Widget chip({required IconData icon, required String label, Color? fg, Color? bg, Color? iconColor}) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: bg ?? AppColors.grey100,
            borderRadius: BorderRadius.circular(8.0),
            border: Border.all(color: AppColors.borderGrey),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: iconColor ?? AppColors.grey700),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppTextStyles.cardStyle.copyWith(
                  color: fg ?? AppColors.grey700,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        chip(
          icon: Icons.check_circle_outline_rounded,
          label: 'Approuvé',
          fg: AppColors.success,
          iconColor: AppColors.success,
          bg: const Color(0xffDCFCE7),
        ),
        chip(icon: Icons.place_outlined, label: pv.zone?.isNotEmpty == true ? pv.zone! : 'Zone -'),
        chip(icon: Icons.report_gmailerrorred_outlined, label: 'Objections: $objections'),
        chip(icon: Icons.attach_file_outlined, label: 'Fichiers: $files'),
        chip(icon: Icons.group_outlined, label: 'Participants: $participants'),
      ],
    );
  }

  Widget _buildAvatarStack() {
    /*final avatars = project.userProjectRoles?.where((role) => role.user != null).map((role) {
          final user = role.user!;
          final String? imageUrl = user.image?.path != null ? '${BaseUrlConfig.getBaseUrl}/${user.image!.path}' : null;
          return imageUrl != null
              ? CachedNetworkImage(
                  imageBuilder: (context, imageProvider) => CircleAvatar(
                    radius: 50,
                    backgroundImage: imageProvider,
                  ),
                  fit: BoxFit.cover,
                  imageUrl: imageUrl,
                  placeholder: (context, url) => const CircularProgressIndicator(strokeWidth: 1),
                  errorWidget: (context, url, error) => const Icon(Icons.error),
                )
              : AdvancedAvatar(
                  style: const TextStyle(fontSize: 7.0),
                  statusSize: 7.0,
                  size: 24,
                  name: '${user.firstname} ${user.lastname}',
                  decoration: const BoxDecoration(
                    color: AppColors.primaryColor,
                    shape: BoxShape.circle,
                  ),
                );
        }).toList() ??
        [];

*/
    return AvatarRow(
      avatars: [],
    );
  }
}
