import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';

class TaskController extends GetxController {
  final TaskRepository _taskRepository;
  
  TaskController(this._taskRepository);
  
  final RxList<Task> tasks = <Task>[].obs;
  final RxList<Task> filteredTasks = <Task>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  
  // Form controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController searchController = TextEditingController();
  final RxList<int> selectedTaskControlIds = <int>[].obs;
  
  @override
  void onInit() {
    super.onInit();
    fetchTasks();
  }
  
  @override
  void onClose() {
    nameController.dispose();
    descriptionController.dispose();
    searchController.dispose();
    super.onClose();
  }
  
  Future<void> fetchTasks() async {
    isLoading.value = true;
    errorMessage.value = '';
    
    try {
      final result = await _taskRepository.getTasks();
      tasks.assignAll(result);
      filteredTasks.assignAll(result);
    } catch (e) {
      errorMessage.value = 'Failed to load tasks: $e';
    } finally {
      isLoading.value = false;
    }
  }
  
  Future<bool> createTask() async {
    isLoading.value = true;
    errorMessage.value = '';
    
    try {
      final task = Task(
        name: nameController.text,
        description: descriptionController.text,
        taskControlIds: selectedTaskControlIds,
      );
      
      final result = await _taskRepository.createTask(task);
      
      if (result != null) {
        tasks.add(result);
        clearForm();
        return true;
      }
      
      errorMessage.value = 'Failed to create task';
      return false;
    } catch (e) {
      errorMessage.value = 'Error creating task: $e';
      return false;
    } finally {
      isLoading.value = false;
    }
  }
  
  Future<bool> updateTask(Task task) async {
    isLoading.value = true;
    errorMessage.value = '';
    
    try {
      final result = await _taskRepository.updateTask(task.copyWith(name: nameController.text, description: descriptionController.text, taskControlIds: selectedTaskControlIds));
      
      if (result) {
        fetchTasks();

        return true;
      }
      
      errorMessage.value = 'Failed to update task';
      return false;
    } catch (e) {
      errorMessage.value = 'Error updating task: $e';
      return false;
    } finally {
      isLoading.value = false;
    }
  }
  
  Future<bool> deleteTask(int id) async {
    isLoading.value = true;
    errorMessage.value = '';
    
    try {
      final result = await _taskRepository.deleteTask(id);
      
      if (result) {
        tasks.removeWhere((task) => task.id == id);
        return true;
      }
      
      errorMessage.value = 'Failed to delete task';
      return false;
    } catch (e) {
      errorMessage.value = 'Error deleting task: $e';
      return false;
    } finally {
      isLoading.value = false;
    }
  }
  
  void clearForm() {
    nameController.clear();
    descriptionController.clear();
    selectedTaskControlIds.clear();
  }
  
  void setFormValues(Task task) {
    nameController.text = task.name;
    descriptionController.text = task.description;
    selectedTaskControlIds.assignAll(task.taskControlIds);
  }
  
  void searchTasks(String query) {
    if (query.isEmpty) {
      filteredTasks.assignAll(tasks);
      return;
    }
    
    final lowercaseQuery = query.toLowerCase();
    filteredTasks.assignAll(tasks.where((task) {
      return task.name.toLowerCase().contains(lowercaseQuery) ||
             task.description.toLowerCase().contains(lowercaseQuery);
    }).toList());
  }
}
