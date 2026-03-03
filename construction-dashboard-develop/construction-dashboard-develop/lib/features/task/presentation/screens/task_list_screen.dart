import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/widgets/search_field_widget.dart';
import '../controllers/task_controller.dart';
import '../controllers/task_control_controller.dart';
import '../widgets/task_form_dialog.dart';
import '../widgets/task_list_item.dart';
import '../../../../core/theme/app_colors.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({Key? key}) : super(key: key);

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  late TaskController controller;
  late TaskControlController taskControlController;

  @override
  void initState() {
    super.initState();
    controller = Get.find<TaskController>();
    taskControlController = Get.find<TaskControlController>();
    
    // Load data when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchTasks();
      taskControlController.fetchTaskControls();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('tasks'.tr),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'refresh'.tr,
            onPressed: controller.fetchTasks,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => await controller.fetchTasks(),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              SearchFieldWidget(
                controller: controller.searchController,
                onChanged: (value) {
                  controller.searchTasks(value);
                },
                hintText: 'search_tasks'.tr,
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
                    Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                    const SizedBox(height: 16),
                    Text(
                      controller.errorMessage.value,
                      style: TextStyle(color: Colors.red[700]),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: controller.fetchTasks,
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

            if (controller.tasks.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.assignment_outlined, size: 64, color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    Text('no_tasks'.tr, style: TextStyle(fontSize: 18, color: Colors.grey[600])),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () => _showCreateTaskDialog(context),
                      icon: const Icon(Icons.add),
                      label: Text('add_task'.tr),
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
            
            if (controller.filteredTasks.isEmpty && controller.searchController.text.isNotEmpty) {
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
              itemCount: controller.filteredTasks.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final task = controller.filteredTasks[index];
                return Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  child: TaskListItem(
                    task: task,
                    onEdit: () => _showEditTaskDialog(context, task.id!),
                    onDelete: () => _showDeleteConfirmation(context, task.id!),
                  ),
                );
              },
            );
          }),
        ),
            ] ))),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateTaskDialog(context),
        backgroundColor: Colors.blue[700],
        tooltip: 'add_task'.tr,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _showCreateTaskDialog(BuildContext context) {
    controller.clearForm();
    showDialog(
      context: context,
      builder: (context) => TaskFormDialog(
        isEditing: false,
        onSave: () async {
          final success = await controller.createTask();
          if (success) {
            Navigator.of(context).pop();
          }
        },
      ),
    );
  }

  void _showEditTaskDialog(BuildContext context, int taskId) {
    final task = controller.tasks.firstWhere((t) => t.id == taskId);
    controller.setFormValues(task);
    showDialog(
      context: context,
      builder: (context) => TaskFormDialog(
        isEditing: true,
        onSave: () async {
          final success = await controller.updateTask(task);
          if (success) {
            Navigator.of(context).pop();
          }
        },
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, int taskId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('delete_task'.tr),
        content: Text('confirm_delete_task'.tr),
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
              controller.deleteTask(taskId);
            },
            child: Text('delete'.tr),
            style: TextButton.styleFrom(foregroundColor: Colors.red[700]),
          ),
        ],
      ),
    );
  }
}
