import 'package:constructionflutter/app/config/app_colors.dart';
import 'package:constructionflutter/app/config/app_raduis.dart';
import 'package:constructionflutter/app/config/app_text_styles.dart';
import 'package:constructionflutter/app/core/widgets/pdf_view_widget.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../config/app_images.dart';
import '../../features/events/data/models/event_model.dart';
import '../../features/events/presentation/manager/controllers/pv_controller.dart';
import '../../features/events/presentation/manager/controllers/rapport_event_controller.dart';
import '../core.dart';

class PvActivityWidget extends StatefulWidget {
  final Task task;

  const PvActivityWidget({required this.task, super.key});

  @override
  _PvActivityWidgetState createState() => _PvActivityWidgetState();
}

class _PvActivityWidgetState extends State<PvActivityWidget> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.98).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppBorderRadius.medium),
          boxShadow: [
            BoxShadow(
              color: AppColors.grey300.withOpacity(0.5),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('Les activités de contrôle associées'),
                  const SizedBox(height: 12),
                  ...?widget.task.taskControls.map(
                    (e) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _tilePV(e),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildSectionTitle(String title) => Row(
    children: [
      Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: AppColors.primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(
          Icons.assignment_outlined,
          color: AppColors.primaryColor,
          size: 16,
        ),
      ),
      const SizedBox(width: 10),
      Text(
        title,
        style: AppTextStyles.cardStyle.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.grey800,
        ),
      ),
    ],
  );

  Widget _buildHeader() => Container(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.white,
              AppColors.grey100.withOpacity(0.5),
            ],
          ),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(AppBorderRadius.medium),
            topRight: Radius.circular(AppBorderRadius.medium),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primaryColor,
                    AppColors.primaryColor.withOpacity(0.8),
                  ],
                ),
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryColor.withOpacity(0.3),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.assignment,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                widget.task.task?.name ?? '',
                style: AppTextStyles.cardStyle.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: AppColors.grey800,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
              ),
            ),
          ],
        ),
      );

  Widget _tilePV(TaskClass task) => Obx(() {
        // Determine status and text color
        Color statusColor;
        String statusText;
        IconData statusIcon;

        final status = DataStatusUtils.fromStringToDataStatus(
          Get.find<RapportEventController>().getStatusById(task.idTaskControlStatus) ??
              '',
        );

        switch (status) {
          case DataStatus.untreated:
            statusText = 'Non traité';
            statusColor = AppColors.grey600;
            statusIcon = Icons.pending_outlined;
            break;
          case DataStatus.compliant:
            statusText = 'Conforme';
            statusColor = AppColors.success;
            statusIcon = Icons.check_circle_outline;
            break;
          case DataStatus.nonCompliant:
            statusText = 'Non conforme';
            statusColor = AppColors.danger;
            statusIcon = Icons.cancel_outlined;
            break;
          default:
            statusText = 'Inconnu';
            statusColor = AppColors.grey600;
            statusIcon = Icons.help_outline;
        }

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppBorderRadius.medium),
            boxShadow: [
              BoxShadow(
                color: AppColors.grey300.withOpacity(0.4),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(AppBorderRadius.medium),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppBorderRadius.medium),
              onTap: () {
                HapticFeedback.lightImpact();
              },
              child: ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                title: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        statusIcon,
                        color: statusColor,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        task.name ?? 'Tâche inconnue',
                        style: AppTextStyles.cardStyle.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.grey800,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        statusText,
                        style: AppTextStyles.cardStyle.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: statusColor,
                        ),
                      ),
                    ),
                  ],
                ),
                iconColor: AppColors.primaryColor,
                collapsedIconColor: AppColors.grey600,
                shape: const Border(),
                expandedCrossAxisAlignment: CrossAxisAlignment.start,
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                const Divider(height: 24, thickness: 1),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'Changer le statut:',
                    style: AppTextStyles.cardStyle.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.grey700,
                    ),
                  ),
                ),
                Wrap(
spacing: 10,
                  runSpacing: 10,
                  children: [
                    _buildButton('Non traité', DataStatus.untreated, task),
                    _buildButton('Conforme', DataStatus.compliant, task),
                    _buildButton('Non conforme', DataStatus.nonCompliant, task),
                  ],
                ),
                const SizedBox(height: 16),
                if (status == DataStatus.compliant) ...[
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: AppColors.grey100,
                      borderRadius: BorderRadius.circular(AppBorderRadius.small),
                      border: Border.all(color: AppColors.grey300, width: 1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.description_outlined,
                                  color: AppColors.primaryColor,
                                  size: 16,
                                ),
                              ),
                              const SizedBox(width: 8),
                              InkWell(
                                onTap: () => Get.to(const PDFViewer(
                                  pdfUrl: 'https://construction.zetabox.tn/uploads/PLANNFIDHA.pdf',
                                )),
                                child: Text(
                                  'Document de référence',
                                  textAlign: TextAlign.start,
                                  style: AppTextStyles.cardStyle.copyWith(
                                    fontSize: 13,
                                    color: AppColors.primaryColor,
                                    fontWeight: FontWeight.w500,
                                    decoration: TextDecoration.underline,
                                    decorationColor: AppColors.primaryColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Divider(height: 1, color: AppColors.grey300),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12,horizontal: 3),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              InkWell(
                                onTap: () async {
                                  HapticFeedback.mediumImpact();
                                  await Get.find<RapportEventController>().uploadPreuveTaskControl(
                                      context, task.idTaskControlStatus);
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(AppBorderRadius.small),
                                    border: Border.all(color: AppColors.grey300),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.05),
                                        blurRadius: 2,
                                        offset: const Offset(0, 1),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.attach_file,
                                        color: AppColors.primaryColor,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Attacher un fichier (pdf, image...)',
                                        style: AppTextStyles.cardStyle.copyWith(
                                          fontSize: 12,
                                          color: AppColors.grey700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              CustomInputField(
                                hintText: 'Ajouter une description...',
                                label: 'Description',
                                onChanged: (val) {
                                  Get.find<RapportEventController>()
                                      .updateTaskDescription(task.idTaskControlStatus, val);
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (status == DataStatus.nonCompliant) ...[
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 16),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.danger.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(AppBorderRadius.small),
                      border: Border.all(color: AppColors.danger.withOpacity(0.3), width: 1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.warning_amber_rounded,
                              color: AppColors.danger,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Action requise',
                              style: AppTextStyles.cardStyle.copyWith(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.danger,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Cette tâche nécessite une attention particulière. Vous pouvez l\'ajouter aux réserves pour un suivi.',
                          style: AppTextStyles.cardStyle.copyWith(
                            fontSize: 13,
                            color: AppColors.grey700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            CustomButton(
                              onPressed: () => {
                                HapticFeedback.mediumImpact(),
                                Get.toNamed(AppRoutes.ADD_RESERVE),
                              },
                              title: 'Ajouter aux réserves',
                              hasBorder: false,
                              color: AppColors.danger,
                              width: 180,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ));
      });

  Widget _buildButton(
          String buttonText, DataStatus status, TaskClass taskControl) =>
      Obx(() {
        // Reactive computation of `isSelected`
        final bool isSelected = DataStatusUtils.fromStringToDataStatus(
              Get.find<RapportEventController>()
                      .getStatusById(taskControl.idTaskControlStatus) ??
                  '',
            ) ==
            status;

        // Get icon based on status
        IconData statusIcon;
        switch (status) {
          case DataStatus.untreated:
            statusIcon = Icons.pending_outlined;
            break;
          case DataStatus.compliant:
            statusIcon = Icons.check_circle_outline;
            break;
          case DataStatus.nonCompliant:
            statusIcon = Icons.cancel_outlined;
            break;
          default:
            statusIcon = Icons.help_outline;
        }

        // Style computations
        final Color color = _getColor(status);
        final Color textColor = isSelected ? color : AppColors.grey600;
        final Color bgColor = isSelected
            ? color.withOpacity(0.1)
            : Colors.transparent;
        final Color borderColor = isSelected
            ? color
            : AppColors.grey300;

        return Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppBorderRadius.medium),
            onTap: () {
              HapticFeedback.selectionClick();
              // Update status using GetX controller
              Get.find<RapportEventController>().updateTaskStatus(
                taskControl.idTaskControlStatus,
                DataStatusUtils.fromDataStatusToString(status) ?? '',
              );
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                color: bgColor,
                border: Border.all(color: borderColor, width: isSelected ? 2 : 1),
                borderRadius: BorderRadius.circular(AppBorderRadius.medium),
                boxShadow: isSelected ? [
                  BoxShadow(
                    color: color.withOpacity(0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ] : [],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    statusIcon,
                    color: textColor,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    buttonText,
                    style: AppTextStyles.cardStyle.copyWith(
                      fontSize: 13,
                      color: textColor,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      });

  Color _getColor(DataStatus status) {
    switch (status) {
      case DataStatus.untreated:
        return AppColors.grey600;
      case DataStatus.compliant:
        return AppColors.success;
      case DataStatus.nonCompliant:
        return AppColors.danger;
      default:
        return AppColors.grey600;
    }
  }
}
/***
    ExpandChild(
    collapsedVisibilityFactor: 1,
    indicatorBuilder: (context, onTap, expanded) => InkWell(
    onTap: onTap,
    child: const Text(
    'Voir moins', // You can switch this to 'Voir plus' based on expanded state
    style: AppTextStyles.uploadText,
    ),
    ),
    heigth: screenHeight * 0.4,
    child:
 */
