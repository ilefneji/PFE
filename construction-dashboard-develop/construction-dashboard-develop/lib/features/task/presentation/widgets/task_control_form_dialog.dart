import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/task_controller.dart';
import '../controllers/task_control_controller.dart';
import '../../../../core/theme/app_colors.dart';

class TaskControlFormDialog extends StatelessWidget {
  final bool isEditing;
  final VoidCallback onSave;

  const TaskControlFormDialog({
    Key? key,
    required this.isEditing,
    required this.onSave,
  }) : super(key: key);
  
  // Helper method to check if a path has a file extension
  bool _hasFileExtension(String path) {
    if (path.isEmpty) return false;
    
    // Split the path by '/' to get the filename
    final parts = path.split('/');
    final filename = parts.isNotEmpty ? parts.last : '';
    
    // Check if the filename has a dot and it's not at the beginning (hidden files)
    if (!filename.contains('.') || filename.startsWith('.')) {
      return false;
    }
    
    // Get the extension
    final extension = filename.split('.').last.toLowerCase();
    
    // List of supported file extensions (add more as needed)
    final supportedExtensions = [
      'pdf', 'doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx',
      'txt', 'csv', 'jpg', 'jpeg', 'png', 'gif', 'bmp',
      'zip', 'rar', 'odf', 'odt', 'ods', 'odp', 'odg'
    ];
    
    return supportedExtensions.contains(extension);
  }

  @override
  Widget build(BuildContext context) {
    final TaskControlController controller = Get.find<TaskControlController>();
    final TaskController taskController = Get.find<TaskController>();
    
    return AlertDialog(
      title: Text(isEditing ? 'edit_task_control'.tr : 'add_task_control'.tr),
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
                labelText: 'task_control_name'.tr,
                hintText: 'task_control_name'.tr,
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
                labelText: 'task_control_description'.tr,
                hintText: 'task_control_description'.tr,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                filled: true,
                fillColor: Colors.grey[50],
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller.referencePathController,
                    decoration: InputDecoration(
                      labelText: 'reference_path'.tr,
                      hintText: 'upload_file_to_see_path'.tr,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      filled: true,
                      fillColor: Colors.grey[100],
                      suffixIcon: Obx(() => controller.isFileUploading.value
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.file_present)
                      ),
                      enabled: false,
                    ),
                    readOnly: true,
                    enabled: false,
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: controller.pickAndUploadFile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Icon(Icons.upload_file),
                ),
              ],
            ),
            
            // File action buttons (view and download)
            Obx(() => (controller.uploadedFilePath.value.isNotEmpty || 
                    (isEditing && controller.referencePathController.text.isNotEmpty)) &&
                    _hasFileExtension(controller.referencePathController.text)
                ? Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // View file button
                        Obx(() => ElevatedButton.icon(
                          onPressed: controller.isFileViewing.value 
                            ? null 
                            : () => controller.viewFile(controller.referencePathController.text),
                          icon: controller.isFileViewing.value
                            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.visibility, size: 16),
                          label: Text('view'.tr),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                        )),
                        const SizedBox(width: 8),
                        // Download file button
                        Obx(() => ElevatedButton.icon(
                          onPressed: controller.isFileDownloading.value 
                            ? null 
                            : () => controller.downloadFile(controller.referencePathController.text),
                          icon: controller.isFileDownloading.value
                            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.download, size: 16),
                          label: Text('download'.tr),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                        )),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
            ),
            Obx(() => controller.uploadedFileName.value.isNotEmpty
              ? Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Uploaded: ${controller.uploadedFileName.value}',
                    style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                  ),
                )
              : const SizedBox.shrink(),
            ),
            
            // Display file operation errors if any
            Obx(() => controller.fileError.value.isNotEmpty
              ? Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    controller.fileError.value,
                    style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                  ),
                )
              : const SizedBox.shrink(),
            ),
            const SizedBox(height: 16),
            
            // Display controller error messages
            Obx(() => controller.formErrorMessage.value.isNotEmpty
              ? Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: Colors.red[200]!),
                    ),
                    child: Text(
                      controller.formErrorMessage.value,
                      style: TextStyle(color: Colors.red[700]),
                    ),
                  ),
                )
              : const SizedBox.shrink(),
            ),
            
            Text('select_task'.tr, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Obx(() {
              if (taskController.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              
              if (taskController.tasks.isEmpty) {
                return Center(child: Text('no_tasks'.tr));
              }
              
              return DropdownButtonFormField<int>(
                decoration: InputDecoration(
                  labelText: 'select_task'.tr,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  filled: true,
                  fillColor: Colors.grey[50],
                ),
                value: controller.selectedTaskId.value == 0 ? null : controller.selectedTaskId.value,
                items: taskController.tasks.map((task) {
                  return DropdownMenuItem<int>(
                    value: task.id,
                    child: Text(task.name),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    controller.selectedTaskId.value = value;
                  }
                },
              );
            }),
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
