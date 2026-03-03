import 'package:flutter/material.dart';
import '../../../../config/config.dart';
import '../../../../core/widgets/custom_avatar_widget.dart';
import '../../../../core/widgets/custom_avatars_list.dart';
import '../../activity.dart';

class ActivityCardWidget extends StatefulWidget {
  final ActivityModel activityModel;

  const ActivityCardWidget({required this.activityModel, super.key});

  @override
  State<ActivityCardWidget> createState() => _ActivityCardWidgetState();
}

class _ActivityCardWidgetState extends State<ActivityCardWidget> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppBorderRadius.medium),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppBorderRadius.medium),
          onTap: () => setState(() => _expanded = !_expanded),
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppBorderRadius.medium),
              color: AppColors.greyCard,
              border: Border.all(color: AppColors.grey200, width: 1),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0F000000),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Accent bar
                    Container(
                      width: 4,
                      decoration: BoxDecoration(
                        color: AppColors.primaryColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Main content
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildProjectRow(),
                          if (_expanded) ...[
                            const SizedBox(height: 8),
                            _buildTaskControlsListWithCount(),
                          ],
                          const SizedBox(height: 8),
                          const Divider(height: 1, thickness: 0.6, color: AppColors.grey200),
                          const SizedBox(height: 8),
                          _footerWidget(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

  Widget _buildProjectRow() {
    final List<String?> taskNames = widget.activityModel.taskControls?.allTaskNames ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.activityModel.name ?? '',
                style: AppTextStyles.cardStyle.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            _buildTasksCountChip(),
            const SizedBox(width: 6),
            AnimatedRotation(
              turns: _expanded ? 0.5 : 0.0,
              duration: const Duration(milliseconds: 200),
              child: const Icon(Icons.expand_more_rounded, color: AppColors.grey600, size: 20),
            ),
          ],
        ),
        const SizedBox(height: 6),
        // Parent task names as simple chips (no icon)
        if (taskNames.isNotEmpty)
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: taskNames.map((name) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.grey100,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.grey200),
                ),
                child: Text(
                  name ?? '',
                  style: AppTextStyles.cardStyle.copyWith(
                    color: AppColors.grey800,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              )).toList(),
          ),
      ],
    );
  }

  Widget _footerWidget() => Align(
    alignment: Alignment.centerRight,
    child: _buildAvatarStack(),
  );

  Widget _buildTasksCountChip() {
    final int taskCount = widget.activityModel.taskControls?.length ?? 0;
    final bool hasTasks = taskCount > 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: hasTasks ? const Color(0xffEEF2FF) : const Color(0xffF1F5F9),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: hasTasks ? AppColors.primaryColor : AppColors.grey300),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.list_alt_rounded, size: 14, color: hasTasks ? AppColors.primaryColor : AppColors.grey600),
          const SizedBox(width: 6),
          Text(
            '$taskCount',
            style: AppTextStyles.cardStyle.copyWith(
              color: hasTasks ? AppColors.primaryColor : AppColors.grey700,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskControlsListWithCount() {
    final names = (widget.activityModel.taskControls?.allTaskControlActivities ?? [])
        .map((e) => e.name)
        .whereType<String>()
        .toList();

    if (names.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: names.map((name) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.grey100,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AppColors.grey300),
          ),
          child: Text(
            name,
            style: AppTextStyles.cardStyle.copyWith(
              color: AppColors.grey800,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        )).toList(),
    );
  }

  Widget _buildAvatarStack() {
    final avatars = widget.activityModel.activityUsers
            ?.where((role) => role.user != null)
            .map((role) {
          final user = role.user!;

          return CustomAvatar(
            firstname: user.firstname,
            lastname: user.lastname,
            path: user.image?.path,
            radius: 20,
          );
        }).toList() ??
        [];

    return AvatarRow(avatars: avatars);
  }
}
