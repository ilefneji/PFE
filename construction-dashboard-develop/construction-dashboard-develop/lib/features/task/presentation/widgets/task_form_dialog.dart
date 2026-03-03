import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/task_controller.dart';
import '../controllers/task_control_controller.dart';
import '../../../../core/theme/app_colors.dart';

class TaskFormDialog extends StatelessWidget {
  final bool isEditing;
  final VoidCallback onSave;

  const TaskFormDialog({
    Key? key,
    required this.isEditing,
    required this.onSave,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final TaskController controller = Get.find<TaskController>();
    final TaskControlController taskControlController = Get.find<TaskControlController>();
    
    return AlertDialog(
      title: Text(isEditing ? 'edit_task'.tr : 'add_task'.tr),
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: controller.nameController,
              decoration: InputDecoration(
                labelText: 'task_name'.tr,
                hintText: 'enter_task_name'.tr,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                filled: true,
                fillColor: Colors.grey[50],
              ),
            ),
            const SizedBox(height: 16),
            const SizedBox(height: 16),
            TextField(
              controller: controller.descriptionController,
              decoration: InputDecoration(
                labelText: 'task_description'.tr,
                hintText: 'enter_task_description'.tr,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                filled: true,
                fillColor: Colors.grey[50],
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            Text('task_controls'.tr, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Container(
              height: 200,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
                color: Colors.grey[50],
              ),
              child: Obx(() {
                if (taskControlController.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                
                if (taskControlController.taskControls.isEmpty) {
                  return Center(child: Text('no_task_controls'.tr));
                }
                
                return SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: taskControlController.taskControls.map((taskControl) {
                      final taskControlId = taskControl.id!;
                      
                      return Obx(() {
                        final isSelected = controller.selectedTaskControlIds.contains(taskControlId);
                        
                        return CheckboxListTile(
                          title: Text(taskControl.name ?? "-"),
                          subtitle: Text(taskControl.description ?? "-"),
                          value: isSelected,
                          onChanged: (value) {
                            if (value == true) {
                              controller.selectedTaskControlIds.add(taskControlId);
                            } else {
                              controller.selectedTaskControlIds.remove(taskControlId);
                            }
                          },
                        );
                      });
                    }).toList(),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('cancel'.tr),
          style: TextButton.styleFrom(foregroundColor: Colors.grey[700]),
        ),
        Obx(() {
          return ElevatedButton(
            onPressed: controller.isLoading.value ? null : onSave,
            child: controller.isLoading.value
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(isEditing ? 'edit'.tr : 'save'.tr),
          );
        }),
      ],
    );
  }
}
