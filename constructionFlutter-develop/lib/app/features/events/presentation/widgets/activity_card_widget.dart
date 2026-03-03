import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../config/config.dart';
import '../../../../core/enums/enums.dart';
import '../../data/models/event_model.dart';
import 'task_card_widget.dart';

class ActivityCard extends StatefulWidget {
  final Task task;


  const ActivityCard({
    required this.task,

    super.key,
  });

  @override
  _ActivityCardState createState() => _ActivityCardState();
}

class _ActivityCardState extends State<ActivityCard> with SingleTickerProviderStateMixin {
  bool _isExpanded = true;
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
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(10),
    child: AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) => Transform.scale(
        scale: _scaleAnimation.value,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
          onTapDown: (_) {
            _animationController.forward();
            HapticFeedback.lightImpact();
          },
          onTapUp: (_) {
            _animationController.reverse();
            setState(() {
              _isExpanded = !_isExpanded;
            });
          },
          borderRadius: BorderRadius.circular(AppBorderRadius.medium),
          onTapCancel: () {
            _animationController.reverse();
          },
          child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              constraints: const BoxConstraints(
                minHeight: 124, // Default height when collapsed
              ),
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
                        _buildTaskStatusRow(),
                        if (_isExpanded) ...[
                          const SizedBox(height: 16),
                          AnimatedOpacity(
                            opacity: _isExpanded ? 1.0 : 0.0,
                            duration: const Duration(milliseconds: 300),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Divider(height: 1, color: AppColors.grey300),
                                const SizedBox(height: 16),
                                Text(
                                  'Contrôles',
                                  style: AppTextStyles.cardStyle.copyWith(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.grey800,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                ...widget.task.taskControls.map((taskControl) =>
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: TaskCard(
                                      title: taskControl.name ?? '',
                                      state: DataStatusUtils.fromStringToDataStatus(taskControl.status ?? ''),
                                    ),
                                  ),
                                ).toList(),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );


  Widget _buildHeader() => Container(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        width: double.infinity,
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
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Row(
                mainAxisSize: MainAxisSize.min,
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
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.task.task?.name ?? '',
                      style: AppTextStyles.cardStyle.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: AppColors.grey800,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 28,
              height: 28,
              child: AnimatedRotation(
                turns: _isExpanded ? 0.0 : 0.5,
                duration: const Duration(milliseconds: 300),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.grey100,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Icon(
                    Icons.keyboard_arrow_up,
                    color: AppColors.grey600,
                    size: 20,
                  ),
                ),
              ),
            ),
          ],
        ),
      );

  Widget _buildTaskStatusRow() => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.grey100.withOpacity(0.5),
          borderRadius: BorderRadius.circular(AppBorderRadius.small),
        ),
        child: IntrinsicHeight(
          child: Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: _buildTaskStatus(DataStatus.untreated, widget.task.taskControlCounts?.notTraited ?? 0),
              ),
              _buildVerticalDivider(),
              Expanded(
                child: _buildTaskStatus(DataStatus.compliant, widget.task.taskControlCounts?.conforme ?? 0),
              ),
              _buildVerticalDivider(),
              Expanded(
                child: _buildTaskStatus(DataStatus.nonCompliant, widget.task.taskControlCounts?.notConforme ?? 0),
              ),
            ],
          ),
        ),
      );
      
  Widget _buildVerticalDivider() => Container(
        height: 24,
        width: 1,
        color: AppColors.grey300,
      );

  Widget _buildTaskStatus(DataStatus state, int nbrOfTask) {
    Color statusColor;
    String statusText;
    IconData statusIcon;

    switch (state) {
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
      case DataStatus.untreated:
        statusText = 'Non traité';
        statusColor = AppColors.grey600;
        statusIcon = Icons.pending_outlined;
        break;
    }

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 32,
            height: 32,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(
                statusIcon,
                color: statusColor,
                size: 16,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            nbrOfTask.toString(),
            textAlign: TextAlign.center,
            style: AppTextStyles.cardStyle.copyWith(
              fontWeight: FontWeight.w600, 
              fontSize: 14, 
              color: statusColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            statusText,
            textAlign: TextAlign.center,
            style: AppTextStyles.cardStyle.copyWith(
              fontWeight: FontWeight.w400, 
              fontSize: 11, 
              color: AppColors.grey700,
            ),
          ),
        ],
      ),
    );
  }
}
