import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../config/config.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/helpers/helpers.dart';
import '../../../../core/routes/app_routes.dart';
import '../../data/models/event_model.dart';

class EventPreviewScreen extends StatelessWidget {
  final EventModel eventModel;

  const EventPreviewScreen({required this.eventModel, super.key});

  @override
  Widget build(BuildContext context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildEventPreview(context),
            const SizedBox(height: 15),
            _buildActivityList(),
          ],
        ),
      ),
    );

  /// Builds the event preview section
  Widget _buildEventPreview(BuildContext context) => Container(
        decoration: const BoxDecoration(
          color: Color(0XFFFAFAFA),
          borderRadius: BorderRadius.all(
            Radius.circular(AppBorderRadius.medium),
          ),
        ),
        // Removed fixed height to prevent overflow
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 7.0, horizontal: 15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader('Aperçu', Icons.edit),
              const SizedBox(height: 6),
              _buildDataRow('Nom :', eventModel.name ?? ''),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildDataRow(
                    'Date :',
                    eventModel.date != null ? Helper.formatDateEvent(DateTime.parse(eventModel.date!)) ?? '' : 'Date non disponible',
                  ),
                  _buildDataRow(
                    'Heure :',
                    '${eventModel.startHour ?? ''}-${eventModel.endHour ?? ''}',
                  ),
                  _buildDurationBox(eventModel.duration ?? ''),
                ],
              ),
              _buildDataRow('Localisation :', eventModel.zone ?? ''),
              _buildDataRow('Description :', eventModel.description ?? ''),
            ],
          ),
        ),
      );

  /// Builds the header for sections
  Widget _buildHeader(String title, IconData icon) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: AppTextStyles.detailProjectStyle.copyWith(
              fontSize: 14,
              color: AppColors.primaryColor,
            ),
          ),
          Icon(
            icon,
            size: 20,
            color: Colors.grey.withOpacity(0.6),
          ),
        ],
      );

  /// Builds a data row with label and value
  Widget _buildDataRow(String label, String value, {bool underline = false}) => Padding(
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

  /// Builds the duration box
  Widget _buildDurationBox(String duration) => Container(
        height: 24,
        width: 65,
        decoration: const BoxDecoration(
          color: Color(0xffF4F4F5),
          borderRadius: BorderRadius.all(
            Radius.circular(AppBorderRadius.small),
          ),
        ),
        child: Center(
          child: Text(
            duration,
            style: AppTextStyles.cardStyle.copyWith(
              fontWeight: FontWeight.w400,
              fontSize: 10,
              color: const Color(0xff52525B),
            ),
          ),
        ),
      );

  /// Builds the activity list with fallback if empty
  Widget _buildActivityList() {
    final activities = eventModel.activities;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Color(0XFFFAFAFA),
        borderRadius: BorderRadius.all(
          Radius.circular(AppBorderRadius.medium),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7.0, horizontal: 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(
              'Liste des Activités',
              Icons.edit,
            ),
            const SizedBox(height: 6),
            if (activities == null || activities.isEmpty)
              Center(
                child: Text(
                  "Pas d'activités",
                  style: AppTextStyles.cardStyle.copyWith(
                    fontSize: 12,
                    color: AppColors.grey700,
                  ),
                ),
              )
            else
              ...activities.map((activity) => Column(
                children: [
                  _buildActivityCard(activity),
                  const SizedBox(height: 10),
                ],
              )),
          ],
        ),
      ),
    );
  }

  /// Builds an activity card
  Widget _buildActivityCard(ActivityElement eventActivity) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.all(
            Radius.circular(AppBorderRadius.medium),
          ),
        ),
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min, // Wraps the content
          children: [
            ListTile(
              onTap: () => Get.toNamed(
                AppRoutes.PROCESS_VERBAL_DETAIL,
                arguments: eventActivity,
              ),
              contentPadding: EdgeInsets.zero,
              title: Text(
                eventActivity.activity?.name ?? '',
                style: AppTextStyles.cardStyle.copyWith(
                  fontWeight: FontWeight.w400,
                  fontSize: 14,
                ),
              ),
              subtitle: Text(
                eventActivity.activity?.description ?? '',
                style: AppTextStyles.cardStyle.copyWith(
                  fontWeight: FontWeight.w400,
                  fontSize: 12,
                  color: const Color(0xff52525B),
                ),
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 18,
              ),
            ),
            Text(
              'Activités de contrôle',
              style: AppTextStyles.cardStyle.copyWith(
                fontWeight: FontWeight.w400,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildTaskStatus(DataStatus.untreated, eventActivity.statusCounts?.notTraited ?? 0),
                _buildTaskStatus(DataStatus.compliant, eventActivity.statusCounts?.conforme ?? 0),
                _buildTaskStatus(DataStatus.nonCompliant, eventActivity.statusCounts?.notConforme ?? 0),
              ],
            ),
            const SizedBox(height: 6),

            //  ...?eventActivity.activity?.taskControls.map((control) => _taskWidget(control)),
          ],
        ),
      );

  /// Builds a task widget
  Widget _taskWidget(dynamic activityTaskControl) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              activityTaskControl.task?.name ?? '',
              style: AppTextStyles.cardStyle.copyWith(
                fontWeight: FontWeight.w400,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildTaskStatus(DataStatus.untreated, activityTaskControl.notTraited ?? 0),
                _buildTaskStatus(DataStatus.compliant, activityTaskControl.conforme ?? 0),
                _buildTaskStatus(DataStatus.nonCompliant, activityTaskControl.notConforme ?? 0),
              ],
            ),
          ],
        ),
      );

  /// Builds the task status row
  Widget _buildTaskStatus(DataStatus state, int nbrOfTask) {
    Color statusColor;
    String statusText;

    switch (state) {
      case DataStatus.compliant:
        statusText = 'Conforme';
        statusColor = Colors.green;
        break;
      case DataStatus.nonCompliant:
        statusText = 'Non conforme';
        statusColor = Colors.red;
        break;
      case DataStatus.untreated:
        statusText = 'Non traité';
        statusColor = const Color(0xffD9D9D9);
        break;
    }

    return Row(
      children: [
        Container(
          height: 8,
          width: 8,
          decoration: BoxDecoration(
            color: statusColor,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          nbrOfTask.toString(),
          style: AppTextStyles.cardStyle.copyWith(
            fontWeight: FontWeight.w400,
            fontSize: 11,
            color: Colors.black,
          ),
        ),
        const SizedBox(width: 2),
        Text(
          statusText,
          style: AppTextStyles.cardStyle.copyWith(
            fontWeight: FontWeight.w400,
            fontSize: 11,
            color: Colors.black,
          ),
        ),
      ],
    );
  }
}
