import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/widgets/search_field_widget.dart';
import '../controllers/task_control_controller.dart';
import '../controllers/task_controller.dart';
import '../widgets/task_control_form_dialog.dart';
import '../widgets/task_control_list_item.dart';
import '../../domain/entities/task_control.dart';
import '../../../../core/theme/app_colors.dart';

class TaskControlListScreen extends StatefulWidget {
  const TaskControlListScreen({Key? key}) : super(key: key);

  @override
  State<TaskControlListScreen> createState() => _TaskControlListScreenState();
}

class _TaskControlListScreenState extends State<TaskControlListScreen> {
  late TaskControlController controller;
  late TaskController taskController;

  @override
  void initState() {
    super.initState();
    controller = Get.find<TaskControlController>();
    taskController = Get.find<TaskController>();
    
    // Load data when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchTaskControls();
      taskController.fetchTasks();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('taches_de_controle'.tr),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'refresh'.tr,
            onPressed: controller.fetchTaskControls,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => await controller.fetchTaskControls(),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              // Search widget
              SearchFieldWidget(
                controller: controller.searchController,
                onChanged: (value) {
                  controller.searchTaskControls(value);
                },
                hintText: 'search_task_controls'.tr,
              ),
              const SizedBox(height: 16),
              // Main content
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
                    Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                    const SizedBox(height: 16),
                    Text(
                      controller.errorMessage.value,
                      style: TextStyle(color: Colors.red[700]),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: controller.fetchTaskControls,
                      icon: const Icon(Icons.refresh),
                      label: Text('retry'.tr),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[700],
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              );
            }
            
            if (controller.taskControls.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle_outline, size: 64, color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    Text('no_task_controls'.tr, style: TextStyle(fontSize: 18, color: Colors.grey[600])),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () => _showCreateTaskControlDialog(context),
                      icon: const Icon(Icons.add),
                      label: Text('add_task_control'.tr),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[700],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ],
                ),
              );
            }
            
            if (controller.filteredTaskControls.isEmpty && controller.searchController.text.isNotEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    Text('no_results_found'.tr, style: TextStyle(fontSize: 18, color: Colors.grey[600])),
                    const SizedBox(height: 8),
                    Text('try_different_search'.tr, style: TextStyle(color: Colors.grey[500])),
                  ],
                ),
              );
            }
            
            return ListView.separated(
              itemCount: controller.filteredTaskControls.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final taskControl = controller.filteredTaskControls[index];
                return Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  child: TaskControlListItem(
                    taskControl: taskControl,
                    onEdit: () => _showEditTaskControlDialog(context, taskControl.id!),
                    onDelete: () => _showDeleteConfirmation(context, taskControl.id!),
                  ),
                );
              },
            );
          }),
        ),
      ],
    ),
  ),
),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateTaskControlDialog(context),
        backgroundColor: Colors.blue[700],
        tooltip: 'add_task_control'.tr,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _showCreateTaskControlDialog(BuildContext context) {
    controller.clearForm();
    showDialog(
      context: context,
      builder: (context) => TaskControlFormDialog(
        isEditing: false,
        onSave: () async {
          final success = await controller.createTaskControl();
          if (success) {
            Navigator.of(context).pop();
          }
        },
      ),
    );
  }

  void _showEditTaskControlDialog(BuildContext context, int taskControlId) {
    final taskControl = controller.taskControls.firstWhere((t) => t.id == taskControlId);
    controller.setFormValues(taskControl);
    showDialog(
      context: context,
      builder: (context) => TaskControlFormDialog(
        isEditing: true,
        onSave: () async {
          final success = await controller.updateTaskControl(taskControl);
          if (success) {
            Navigator.of(context).pop();
          }
        },
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, int taskControlId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('delete_task_control'.tr),
        content: Text('confirm_delete_task_control'.tr),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('cancel'.tr),
            style: TextButton.styleFrom(foregroundColor: Colors.grey[700]),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              controller.deleteTaskControl(taskControlId);
            },
            child: Text('delete'.tr),
            style: TextButton.styleFrom(foregroundColor: Colors.red[700]),
          ),
        ],
      ),
    );
  }
}
