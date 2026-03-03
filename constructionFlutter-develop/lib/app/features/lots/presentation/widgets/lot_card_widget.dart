import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/config.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/widgets/custom_avatar_widget.dart';
import '../../../../core/widgets/custom_avatars_list.dart';
import '../../../../core/widgets/reserve_count_widget.dart';
import '../../data/models/lot_model.dart';

class LotCardWidget extends StatelessWidget {
  final LotModel lot;

  const LotCardWidget({
    required this.lot,
    super.key,
  });

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: () {
          Get.toNamed(
            AppRoutes.LOT,
            arguments: {'lotModel': lot},
          );
        },
        child: Container(
          height: 120,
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
                _buildProjectRow(),
                const Spacer(),
                _buildReserveWidget(),
              ],
            ),
          ),
        ),
      );

  Widget _buildProjectRow() => Padding(
        padding: const EdgeInsets.only(left: 20, top: 10),
        child: Text(
          lot.name ?? '',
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
            ReserveCountWidget(countOfReserve: lot.countofReserve ?? 0),
            _buildAvatarStack(),
          ],
        ),
      );

  Widget _buildAvatarStack() {
    final avatars = lot.userProjects?.where((role) => role.user != null).map((role) {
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
