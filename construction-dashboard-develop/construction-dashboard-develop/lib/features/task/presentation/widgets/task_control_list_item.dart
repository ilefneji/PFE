import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../domain/entities/task_control.dart';
import '../controllers/task_control_controller.dart';
import '../../../../core/theme/app_colors.dart';

class TaskControlListItem extends StatelessWidget {
  final TaskControl taskControl;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const TaskControlListItem({
    Key? key,
    required this.taskControl,
    required this.onEdit,
    required this.onDelete,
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
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 0,
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with name and actions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    taskControl.name ?? '-',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Row(
                  children: [
                    InkWell(
                      onTap: onEdit,
                      borderRadius: BorderRadius.circular(4),
                      child: const Padding(
                        padding: EdgeInsets.all(6),
                        child: Icon(Icons.edit_outlined, size: 18, color: Colors.blue),
                      ),
                    ),
                    const SizedBox(width: 4),
                    InkWell(
                      onTap: onDelete,
                      borderRadius: BorderRadius.circular(4),
                      child: const Padding(
                        padding: EdgeInsets.all(6),
                        child: Icon(Icons.delete_outline, size: 18, color: Colors.red),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            
            // Description
            if (taskControl.description != null && taskControl.description!.isNotEmpty) ...[                
              const SizedBox(height: 6),
              Text(
                taskControl.description ?? '',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[700],
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            
            const SizedBox(height: 8),
            
            // Bottom row with ID and reference path
            Row(
              children: [
                // Task ID
                if (taskControl.taskId != null) ...[                  
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: Text(
                      'ID: ${taskControl.taskId}',
                      style: TextStyle(fontSize: 11, color: Colors.grey[700]),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                
                // Reference Path with actions
                if (taskControl.referencePath != null && taskControl.referencePath!.isNotEmpty) ...[                  
                  Expanded(
                    child: Row(
                      children: [
                        Icon(Icons.link, size: 12, color: Colors.blue[300]),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            taskControl.referencePath!,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[500],
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        // Only show view and download buttons if the path has a file extension
                        if (_hasFileExtension(taskControl.referencePath!)) ...[                        
                          InkWell(
                            onTap: () {
                              final controller = Get.find<TaskControlController>();
                              controller.viewFile(taskControl.referencePath!);
                            },
                            borderRadius: BorderRadius.circular(4),
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Icon(Icons.visibility_outlined, size: 16, color: Colors.blue[400]),
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              final controller = Get.find<TaskControlController>();
                              controller.downloadFile(taskControl.referencePath!);
                            },
                            borderRadius: BorderRadius.circular(4),
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Icon(Icons.download_outlined, size: 16, color: Colors.green[400]),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
