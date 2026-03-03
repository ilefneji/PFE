import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';

import '../../domain/entities/task_control.dart';
import '../../domain/repositories/task_repository.dart';
import '../../../../core/helper/helper.dart';

class TaskControlController extends GetxController {
  final TaskRepository _taskRepository;
  
  TaskControlController(this._taskRepository);
  
  final RxList<TaskControl> taskControls = <TaskControl>[].obs;
  final RxList<TaskControl> filteredTaskControls = <TaskControl>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;  // For list screen errors
  final RxString formErrorMessage = ''.obs;  // For form validation errors
  final TextEditingController searchController = TextEditingController();
  
  // Form controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController referencePathController = TextEditingController();
  final RxInt selectedTaskId = 0.obs;
  
  // File related variables
  final RxBool isFileUploading = false.obs;
  final RxBool isFileViewing = false.obs;
  final RxBool isFileDownloading = false.obs;
  final RxString uploadedFileName = ''.obs;
  final RxString uploadedFilePath = ''.obs;
  final RxInt uploadedFileId = 0.obs;
  final RxString fileError = ''.obs;
  
  @override
  void onInit() {
    super.onInit();
    fetchTaskControls();
  }
  
  @override
  void onClose() {
    nameController.dispose();
    descriptionController.dispose();
    referencePathController.dispose();
    searchController.dispose();
    super.onClose();
  }
  
  Future<void> fetchTaskControls() async {
    isLoading.value = true;
    errorMessage.value = '';
    
    try {
      final result = await _taskRepository.getTaskControls();
      taskControls.assignAll(result);
      filteredTaskControls.assignAll(result);
    } catch (e) {
      errorMessage.value = 'Failed to load task controls: $e';
    } finally {
      isLoading.value = false;
    }
  }
  
  Future<bool> createTaskControl() async {
    isLoading.value = true;
    formErrorMessage.value = '';
    
    // Validate task selection
    if (selectedTaskId.value == 0) {
      formErrorMessage.value = 'please_select_task'.tr;
      isLoading.value = false;
      return false;
    }
    
    // Validate name is not empty
    if (nameController.text.trim().isEmpty) {
      formErrorMessage.value = 'task_control_name_required'.tr;
      isLoading.value = false;
      return false;
    }
    
    try {
      // Check for duplicate names
      final duplicateName = taskControls.any((control) => 
        control.name?.toLowerCase() == nameController.text.trim().toLowerCase());
      
      if (duplicateName) {
        formErrorMessage.value = 'task_control_name_duplicate'.tr;
        isLoading.value = false;
        return false;
      }
      
      final taskControl = TaskControl(
        name: nameController.text,
        description: descriptionController.text,
        referencePath: uploadedFilePath.value,
        taskId: selectedTaskId.value,
      );
      
      final result = await _taskRepository.createTaskControl(taskControl);
      
      if (result != null) {
        taskControls.add(result);
        clearForm();
        return true;
      }
      
      errorMessage.value = 'Failed to create task control';
      return false;
    } catch (e) {
      errorMessage.value = 'Error creating task control: $e';
      return false;
    } finally {
      isLoading.value = false;
    }
  }
  
  Future<bool> updateTaskControl(TaskControl taskControl) async {
    isLoading.value = true;
    formErrorMessage.value = '';
    
    // Validate name is not empty
    if (nameController.text.trim().isEmpty) {
      formErrorMessage.value = 'task_control_name_required'.tr;
      isLoading.value = false;
      return false;
    }
    
    try {
      // Check for duplicate names (excluding the current task control)
      final duplicateName = taskControls.any((control) => 
        control.id != taskControl.id && 
        control.name?.toLowerCase() == nameController.text.trim().toLowerCase());
      
      if (duplicateName) {
        formErrorMessage.value = 'task_control_name_duplicate'.tr;
        isLoading.value = false;
        return false;
      }
      
      // Update with the uploaded file path if available
      final updatedTaskControl = taskControl.copyWith(
        name: nameController.text,
        description: descriptionController.text,
        referencePath: uploadedFilePath.value.isNotEmpty ? uploadedFilePath.value : taskControl.referencePath,
      );
      
      final result = await _taskRepository.updateTaskControl(updatedTaskControl);
      
      if (result) {
        final index = taskControls.indexWhere((t) => t.id == updatedTaskControl.id);
        if (index != -1) {
          taskControls[index] = updatedTaskControl;
        }
        return true;
      }
      
      errorMessage.value = 'Failed to update task control';
      return false;
    } catch (e) {
      errorMessage.value = 'Error updating task control: $e';
      return false;
    } finally {
      isLoading.value = false;
    }
  }
  
  Future<bool> deleteTaskControl(int id) async {
    isLoading.value = true;
    errorMessage.value = '';
    
    try {
      final result = await _taskRepository.deleteTaskControl(id);
      
      if (result) {
        taskControls.removeWhere((taskControl) => taskControl.id == id);
        return true;
      }
      
      errorMessage.value = 'Failed to delete task control';
      return false;
    } catch (e) {
      errorMessage.value = 'Error deleting task control: $e';
      return false;
    } finally {
      isLoading.value = false;
    }
  }
  
  void clearForm() {
    nameController.clear();
    descriptionController.clear();
    referencePathController.clear();
    selectedTaskId.value = 0;
    uploadedFileName.value = '';
    uploadedFilePath.value = '';
    uploadedFileId.value = 0;
    formErrorMessage.value = '';
  }
  
  void setFormValues(TaskControl taskControl) {
    nameController.text = taskControl.name!;
    descriptionController.text = taskControl.description!;
    referencePathController.text = taskControl.referencePath!;
    selectedTaskId.value = taskControl.taskId!;
    uploadedFilePath.value = taskControl.referencePath ?? '';
    uploadedFileName.value = taskControl.referencePath != null ? taskControl.referencePath!.split('/').last : '';
  }
  
  void searchTaskControls(String query) {
    if (query.isEmpty) {
      filteredTaskControls.assignAll(taskControls);
      return;
    }
    
    final lowercaseQuery = query.toLowerCase();
    filteredTaskControls.assignAll(taskControls.where((taskControl) {
      return (taskControl.name?.toLowerCase().contains(lowercaseQuery) ?? false) ||
             (taskControl.description?.toLowerCase().contains(lowercaseQuery) ?? false);
    }).toList());
  }
  
  // File upload functionality
  Future<void> pickAndUploadFile() async {
    try {
      // Reset state before starting
      errorMessage.value = '';
      fileError.value = '';
      
      // Configure FilePicker for cross-platform compatibility
      final result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        allowMultiple: false,
        withData: true, // Critical for web platform to ensure bytes are loaded
        withReadStream: false, // Avoid using read streams which can cause issues on web
        onFileLoading: (FilePickerStatus status) => print('File picking status: $status'),
      );
      
      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        uploadedFileName.value = file.name;
        
        // Verify we have the necessary data for upload
        if (file.bytes == null && file.path == null) {
          errorMessage.value = 'File data is not available';
          return;
        }
        
        isFileUploading.value = true;
        
        try {
          // Upload the file using the Helper class
          final uploadResult = await Helper.uploadFile(file);
          
          if (uploadResult['filePath'] != null && uploadResult['filePath'].isNotEmpty) {
            // Success - update all relevant fields
            uploadedFilePath.value = uploadResult['filePath'];
            uploadedFileId.value = uploadResult['fileId'] ?? 0;
            referencePathController.text = uploadedFilePath.value;
            print('File uploaded successfully: ${uploadedFilePath.value}');
          } else {
            errorMessage.value = 'Server returned empty file path';
          }
        } catch (uploadError) {
          errorMessage.value = 'Upload failed: $uploadError';
          print('Upload error: $uploadError');
        }
      } else {
        print('No file selected or file picker was cancelled');
      }
    } catch (e) {
      errorMessage.value = 'File selection error: $e';
      print('File picker error: $e');
    } finally {
      isFileUploading.value = false;
    }
  }
  
  // Helper method to check if a path has a file extension
  bool hasFileExtension(String path) {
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
  
  // View file functionality
  Future<void> viewFile(String filePath) async {
    if (filePath.isEmpty) {
      fileError.value = 'No file path provided';
      return;
    }
    
    if (!hasFileExtension(filePath)) {
      fileError.value = 'Invalid file format or no file extension';
      return;
    }
    
    try {
      isFileViewing.value = true;
      fileError.value = '';
      
      final result = await Helper.viewFile(filePath);
      
      if (!result['success']) {
        fileError.value = result['error'] ?? 'Failed to view file';
      }
    } catch (e) {
      fileError.value = 'Error viewing file: $e';
      print('View file error: $e');
    } finally {
      isFileViewing.value = false;
    }
  }
  
  // Download file functionality
  Future<void> downloadFile(String filePath) async {
    if (filePath.isEmpty) {
      fileError.value = 'No file path provided';
      return;
    }
    
    if (!hasFileExtension(filePath)) {
      fileError.value = 'Invalid file format or no file extension';
      return;
    }
    
    try {
      isFileDownloading.value = true;
      fileError.value = '';
      
      final result = await Helper.downloadFile(filePath);
      
      if (!result['success']) {
        fileError.value = result['error'] ?? 'Failed to download file';
      }
    } catch (e) {
      fileError.value = 'Error downloading file: $e';
      print('Download file error: $e');
    } finally {
      isFileDownloading.value = false;
    }
  }
}
