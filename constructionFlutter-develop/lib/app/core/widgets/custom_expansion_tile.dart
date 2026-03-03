import 'package:flutter/material.dart';

import '../../config/config.dart';
import '../../features/activity/data/models/task.dart';
import 'custom_checkbox.dart';

class CustomExpansionTile extends StatefulWidget {
  final List<TaskModel> tasks; // Changed from activities to tasks
  final void Function(List<int> selectedIds) onSelectionChanged;
  final List<int>? selectList;

  const CustomExpansionTile({
    required this.tasks,
    required this.onSelectionChanged,
    super.key,
    this.selectList,
  });

  @override
  CustomExpansionTileState createState() => CustomExpansionTileState();
}

class CustomExpansionTileState extends State<CustomExpansionTile> {
  final Map<int, List<TaskModel>> _groupedTasks = {}; // Grouping by task family ID
  final Map<int, Map<int, bool>> _taskSelectionState = {}; // Tracking selection state by task control ID

  @override
  void initState() {
    super.initState();
    _groupTasks();
    _initializeSelectionState();
    _selectInitialTasks();
  }

  // Group tasks by family ID (or a similar attribute you might have in TaskModel)
  void _groupTasks() {
    _groupedTasks.clear();
    for (var task in widget.tasks) {
      final taskFamilyId = task.id ?? -1; // Assuming the ID is used as the grouping key
      if (!_groupedTasks.containsKey(taskFamilyId)) {
        _groupedTasks[taskFamilyId] = [];
      }
      _groupedTasks[taskFamilyId]!.add(task);
    }
  }

  // Initialize the selection state for each task control
  void _initializeSelectionState() {
    for (var taskFamilyId in _groupedTasks.keys) {
      _taskSelectionState[taskFamilyId] = {};
      for (var task in _groupedTasks[taskFamilyId]!) {
        for (var taskControl in task.taskControls) {
          _taskSelectionState[taskFamilyId]![taskControl.id ?? -1] = false;
        }
      }
    }
  }

  // Select initial tasks based on the provided selectList
  void _selectInitialTasks() {
    if (widget.selectList != null) {
      for (var taskFamilyId in _groupedTasks.keys) {
        for (var task in _groupedTasks[taskFamilyId]!) {
          for (var taskControl in task.taskControls) {
            if (widget.selectList!.contains(taskControl.id)) {
              _taskSelectionState[taskFamilyId]![taskControl.id ?? -1] = true;
            }
          }
        }
      }
    }
  }

  // Get all selected task control IDs
  List<int> getSelectedTaskControlIds() {
    final List<int> selectedIds = [];
    _taskSelectionState.forEach((familyId, tasks) {
      tasks.forEach((taskControlId, isSelected) {
        if (isSelected) {
          selectedIds.add(taskControlId);
        }
      });
    });
    return selectedIds;
  }

  @override
  Widget build(BuildContext context) => Theme(
    data: Theme.of(context).copyWith(
      dividerColor: Colors.transparent,
      listTileTheme: ListTileTheme.of(context).copyWith(
        dense: true,
        minVerticalPadding: 0,
      ),
    ),
    child: _groupedTasks.isEmpty
        ? const Text(
      'Pas de catégorie',
      style: AppTextStyles.activityCardStyle,
    )
        : Column(
      children: _groupedTasks.keys.map((taskFamilyId) {
        final tasks = _groupedTasks[taskFamilyId]!;
        final selectedCount = tasks
            .expand((task) => task.taskControls)
            .where((taskControl) =>
        _taskSelectionState[taskFamilyId]?[taskControl.id ?? -1] ?? false)
            .length;
        final isSelected = selectedCount == tasks.expand((task) => task.taskControls).length && selectedCount > 0;
        return ExpansionTile(
          childrenPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), // Symmetric padding
          tilePadding: EdgeInsets.zero,
          iconColor: AppColors.black,
          leading: CustomCheckBox(
            value: isSelected,
            onChanged: (value) {
              setState(() {
                for (var task in tasks) {
                  for (var taskControl in task.taskControls) {
                    _taskSelectionState[taskFamilyId]![taskControl.id ?? -1] = value;
                  }
                }
              });
              widget.onSelectionChanged(getSelectedTaskControlIds());
            },
          ),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    tasks.first.name ?? 'No Category',
                    style: AppTextStyles.costumExpansionTileStyle.copyWith(fontSize: 14),
                  ),
                  SizedBox(width: 8),
                ],
              ),
              Container(
                height: 20,
                width: 20,
                decoration: const BoxDecoration(
                  color: AppColors.primaryColor,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    selectedCount.toString(),
                    style: AppTextStyles.costumExpansionTileStyle.copyWith(fontSize: 10, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
          children: tasks.expand((task) => task.taskControls.map((taskControl) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                title: Row(
                  children: <Widget>[
                    CustomCheckBox(
                      value: _taskSelectionState[taskFamilyId]?[taskControl.id ?? -1] ?? false,
                      onChanged: (value) {
                        setState(() {
                          _taskSelectionState[taskFamilyId]![taskControl.id ?? -1] = value;
                        });
                        widget.onSelectionChanged(getSelectedTaskControlIds());
                      },
                    ),
                    SizedBox(width: 16),
                    Center(
                      child: Text(
                        taskControl.name ?? '',
                        style: AppTextStyles.costumExpansionTileStyle.copyWith(fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),
            );
          })).toList(),
        );
      }).toList(),
    ),
  );
}
