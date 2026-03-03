import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/task_control.dart';
import '../controllers/task_control_controller.dart';
import '../widgets/task_control_form_dialog.dart';

class TaskControlPage extends StatelessWidget {
  const TaskControlPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final TaskControlController controller = Get.find<TaskControlController>();
    
    return Scaffold(
      appBar: AppBar(
        title: Text('taches_de_controle'.tr),
        backgroundColor: AppColors.primaryColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: controller.fetchTaskControls,
            tooltip: 'refresh'.tr,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'taches_de_controle'.tr,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                
                if (controller.errorMessage.value.isNotEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          controller.errorMessage.value,
                          style: const TextStyle(color: Colors.red),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: controller.fetchTaskControls,
                          child: Text('retry'.tr),
                        ),
                      ],
                    ),
                  );
                }
                
                if (controller.taskControls.isEmpty) {
                  return Center(
                    child: Text(
                      'no_task_controls'.tr,
                      style: const TextStyle(fontSize: 18),
                    ),
                  );
                }
                
                return ListView.builder(
                  itemCount: controller.taskControls.length,
                  itemBuilder: (context, index) {
                    final taskControl = controller.taskControls[index];
                    return _buildTaskControlCard(context, taskControl, controller);
                  },
                );
              }),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          controller.clearForm();
          showDialog(
            context: context,
            builder: (context) => TaskControlFormDialog(
              isEditing: false,
              onSave: () async {
                final result = await controller.createTaskControl();
                if (result) {
                  Navigator.of(context).pop();
                  Get.snackbar(
                    'success'.tr,
                    'task_control_created'.tr,
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: Colors.green,
                    colorText: Colors.white,
                  );
                }
              },
            ),
          );
        },
        backgroundColor: AppColors.primaryColor,
        child: const Icon(Icons.add),
      ),
    );
  }
  
  Widget _buildTaskControlCard(
    BuildContext context,
    TaskControl taskControl,
    TaskControlController controller,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    taskControl.name ?? 'tache_de_controle'.tr,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () {
                        controller.setFormValues(taskControl);
                        showDialog(
                          context: context,
                          builder: (context) => TaskControlFormDialog(
                            isEditing: true,
                            onSave: () async {
                              final result = await controller.updateTaskControl(taskControl);
                              if (result) {
                                Navigator.of(context).pop();
                                Get.snackbar(
                                  'success'.tr,
                                  'task_control_updated'.tr,
                                  snackPosition: SnackPosition.BOTTOM,
                                  backgroundColor: Colors.green,
                                  colorText: Colors.white,
                                );
                              }
                            },
                          ),
                        );
                      },
                      tooltip: 'edit'.tr,
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: Text('confirm'.tr),
                            content: Text('confirm_delete_task_control'.tr),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: Text('cancel'.tr),
                              ),
                              ElevatedButton(
                                onPressed: () async {
                                  Navigator.of(context).pop();
                                  final result = await controller.deleteTaskControl(taskControl.id!);
                                  if (result) {
                                    Get.snackbar(
                                      'success'.tr,
                                      'task_control_deleted'.tr,
                                      snackPosition: SnackPosition.BOTTOM,
                                      backgroundColor: Colors.green,
                                      colorText: Colors.white,
                                    );
                                  }
                                },
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                child: Text('delete'.tr),
                              ),
                            ],
                          ),
                        );
                      },
                      tooltip: 'delete'.tr,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              taskControl.description ?? '',
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),
            if (taskControl.referencePath != null && taskControl.referencePath!.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'reference_path'.tr,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          taskControl.referencePath!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.blue,
                            decoration: TextDecoration.underline,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: () => controller.viewFile(taskControl.referencePath!),
                        icon: const Icon(Icons.visibility, size: 16),
                        label: Text('view'.tr),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: () => controller.downloadFile(taskControl.referencePath!),
                        icon: const Icon(Icons.download, size: 16),
                        label: Text('download'.tr),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
  
  Color _getStatusColor(String? status) {
    if (status == null) return Colors.grey;
    
    switch (status.toLowerCase()) {
      case 'completed':
      case 'terminé':
      case 'validé':
        return Colors.green;
      case 'pending':
      case 'en attente':
        return Colors.orange;
      case 'failed':
      case 'échoué':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
