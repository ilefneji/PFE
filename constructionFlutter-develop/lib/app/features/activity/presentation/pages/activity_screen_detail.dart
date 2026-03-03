import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart'; // Import the Get package

import '../../../../config/app_colors.dart';
import '../../../../config/app_text_styles.dart';
import '../../../../core/core.dart';
import '../../data/models/activity.dart';
import '../../data/models/task.dart';
import '../manager/controllers/activity_controller.dart';
import '../pages/add_activity/add_activity_screen.dart';

class ActivityDetailScreen extends StatelessWidget {
  const ActivityDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    final Map<String, dynamic> args = Get.arguments ?? {};
    Get.find<ActivityController>().activityModelDetail.value = args['activityModel'];

    return Scaffold(
      key: scaffoldKey,
      resizeToAvoidBottomInset: true,
      // Set this to true
      appBar: CustomAppBar(
        scaffoldKey: scaffoldKey,
        isMainMenu: true,
        title: 'Activité',
      ),
      backgroundColor: Colors.white,
      body: Obx(
        () => Padding(
          padding: const EdgeInsets.all(10.0),
          child: SingleChildScrollView(
            child: Column(
              children: [
                _buildDetails(
                    Get.find<ActivityController>().activityModelDetail.value),
                const SizedBox(height: 8),
                _buildListActivity(
                    Get.find<ActivityController>().activityModelDetail.value),
                const SizedBox(height: 8),
                _buildListTasks(
                    Get.find<ActivityController>().activityModelDetail.value),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetails(ActivityModel activityModel) => Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.greyCard,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader('Aperçu', Icons.edit,
                onTap: () => {
                      print('Edit Activity'),
                      Get.find<ActivityController>().activityModel =
                          activityModel,
                      Get.find<ActivityController>()..updateRedirection(),
                    }),
            const SizedBox(height: 6),
            _buildDataRow('Nom :', activityModel.name ?? ''),
            _buildDataRow('Zone :', activityModel.zone ?? ''),
            _buildDataRow('Description :', activityModel.description ?? ''),
            _buildDataRow('Délais prévisionnel :',
                '${activityModel.delai}  ${activityModel.delaiUnity}'),
          ],
        ),
      );

  Widget _buildListActivity(ActivityModel activityModel) => Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.greyCard,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader('Liste des Tâches', null),
            const SizedBox(height: 6),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: activityModel.taskControls?.allTaskNames
                      .map((e) => Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 5),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                color: Colors.white),
                            child: Text(
                              e ?? '',
                              style: AppTextStyles.detailProjectStyle.copyWith(
                                fontSize: 12,
                                color: const Color(0xff52525B),
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ))
                      .toList() ??
                  [],
            )
          ],
        ),
      );

  Widget _buildListTasks(ActivityModel activityModel) => Container(
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.greyCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _buildHeader('Liste des contrôles associés.', null),
        const SizedBox(height: 6),
        Wrap(
          spacing: 4,
          runSpacing: 4,
          children: activityModel.taskControls?.allTaskControlActivities
                  .map((e) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 5),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.white),
                        child: Text(
                          e.name ?? '',
                          style: AppTextStyles.detailProjectStyle.copyWith(
                            fontSize: 12,
                            color: const Color(0xff52525B),
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ))
                  .toList() ??
              [],
        )
      ]));
}

Widget _buildHeader(String title, IconData? icon, {Function()? onTap}) => Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: AppTextStyles.detailProjectStyle.copyWith(
              fontSize: 14,
              color: AppColors.primaryColor,
              fontWeight: FontWeight.bold),
        ),
        icon != null
            ? GestureDetector(
                onTap: onTap,
                child: Icon(
                  icon,
                  size: 20,
                  color: Colors.grey.withOpacity(0.6),
                ),
              )
            : SizedBox(),
      ],
    );

/// Builds a data row with label and value
Widget _buildDataRow(String label, String value, {bool underline = false}) =>
    Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.detailProjectStyle.copyWith(
              fontSize: 12,
              color: AppColors.grey700,
            ),
          ),
          Text(
            value,
            style: AppTextStyles.detailProjectStyle.copyWith(
              fontSize: 12,
              color: AppColors.greyColor400,
              fontWeight: FontWeight.w400,
              decoration: underline ? TextDecoration.underline : null,
            ),
          ),
        ],
      ),
    );
