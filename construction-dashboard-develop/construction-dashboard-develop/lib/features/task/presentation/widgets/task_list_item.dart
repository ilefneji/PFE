import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../domain/entities/task.dart';
import '../../../../core/theme/app_colors.dart';

class TaskListItem extends StatelessWidget {
  final Task task;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const TaskListItem({
    Key? key,
    required this.task,
    required this.onEdit,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    task.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: onEdit,
                      tooltip: 'edit_task'.tr,
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: onDelete,
                      tooltip: 'delete_task'.tr,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              task.description,
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),
            if (task.taskControlIds.isNotEmpty) ...[
              Text(
                'task_controls'.tr + ':',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: task.taskControlIds.map((controlId) {
                  return Chip(
                    label: Text('$controlId'),
                    backgroundColor: Colors.blue.shade100,
                    padding: const EdgeInsets.all(4),
                    avatar: const Icon(Icons.check_circle_outline, size: 16),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
