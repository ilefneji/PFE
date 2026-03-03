import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../domain/entities/lot.dart';
import '../../domain/repositories/lot_repository.dart';
import '../../../task/domain/entities/task.dart';
import '../../../task/domain/repositories/task_repository.dart';

class LotController extends GetxController {
  final LotRepository _lotRepository;
  final TaskRepository _taskRepository;
  
  LotController(this._lotRepository, this._taskRepository);
  
  final RxList<Lot> lots = <Lot>[].obs;
  final RxList<Lot> filteredLots = <Lot>[].obs;
  final RxList<Task> tasks = <Task>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  
  // Form controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController searchController = TextEditingController();
  
  // Task affectation
  final RxList<int> selectedTaskIds = <int>[].obs;
  
  @override
  void onInit() {
    super.onInit();
    fetchLots();
    fetchTasks();
  }
  
  @override
  void onClose() {
    nameController.dispose();
    descriptionController.dispose();
    searchController.dispose();
    super.onClose();
  }
  
  Future<void> fetchLots() async {
    isLoading.value = true;
    errorMessage.value = '';
    
    try {
      final result = await _lotRepository.getLots();
      lots.assignAll(result);
      filteredLots.assignAll(result);
    } catch (e) {
      errorMessage.value = 'Failed to load lots: $e';
    } finally {
      isLoading.value = false;
    }
  }
  
  Future<void> fetchTasks() async {
    try {
      final result = await _taskRepository.getTasks();
      tasks.assignAll(result);
    } catch (e) {
      print('Error fetching tasks: $e');
    }
  }
  
  Future<bool> createLot() async {
    isLoading.value = true;
    errorMessage.value = '';
    
    try {
      final lot = Lot(
        name: nameController.text,
        description: descriptionController.text,
      );
      
      final result = await _lotRepository.createLot(lot);
      
      if (result != null) {
        lots.add(result);
        clearForm();
        return true;
      }
      
      errorMessage.value = 'Failed to create lot';
      return false;
    } catch (e) {
      errorMessage.value = 'Error creating lot: $e';
      return false;
    } finally {
      isLoading.value = false;
    }
  }
  
  Future<bool> updateLot(Lot lot) async {
    isLoading.value = true;
    errorMessage.value = '';
    
    try {
      final result = await _lotRepository.updateLot(lot.copyWith(
        name: nameController.text,
        description: descriptionController.text,
      ));
      
      if (result) {
        fetchLots();
        return true;
      }
      
      errorMessage.value = 'Failed to update lot';
      return false;
    } catch (e) {
      errorMessage.value = 'Error updating lot: $e';
      return false;
    } finally {
      isLoading.value = false;
    }
  }
  
  Future<bool> deleteLot(int id) async {
    isLoading.value = true;
    errorMessage.value = '';
    
    try {
      final result = await _lotRepository.deleteLot(id);
      
      if (result) {
        lots.removeWhere((lot) => lot.id == id);
        return true;
      }
      
      errorMessage.value = 'Failed to delete lot';
      return false;
    } catch (e) {
      errorMessage.value = 'Error deleting lot: $e';
      return false;
    } finally {
      isLoading.value = false;
    }
  }
  
  Future<bool> affectTask(int lotId, int taskId) async {
    isLoading.value = true;
    errorMessage.value = '';
    
    try {
      final result = await _lotRepository.affectTask(lotId, taskId);
      
      if (result) {
        fetchLots();
        return true;
      }
      
      errorMessage.value = 'Failed to affect task to lot';
      return false;
    } catch (e) {
      errorMessage.value = 'Error affecting task to lot: $e';
      return false;
    } finally {
      isLoading.value = false;
    }
  }
  
  Future<bool> affectTasks(int lotId, List<int> taskIds) async {
    isLoading.value = true;
    errorMessage.value = '';
    
    try {
      // Validate input
      if (taskIds.isEmpty) {
        errorMessage.value = 'No tasks selected to affect';
        return false;
      }
      
      print('Controller: Affecting ${taskIds.length} tasks to lot $lotId');
      print('Task IDs: $taskIds');
      
      final result = await _lotRepository.affectTasks(lotId, taskIds);
      
      if (result) {
        // Refresh lots data to get the updated tasks
        await fetchLots();
        return true;
      }
      
      errorMessage.value = 'Failed to affect tasks to lot';
      return false;
    } catch (e) {
      print('Error in affectTasks controller: $e');
      errorMessage.value = 'Error affecting tasks to lot: $e';
      return false;
    } finally {
      isLoading.value = false;
    }
  }
  
  Future<bool> removeTask(int lotId, int taskId) async {
    isLoading.value = true;
    errorMessage.value = '';
    
    try {
      print('Controller: Removing task $taskId from lot $lotId');
      
      final result = await _lotRepository.removeTask(lotId, taskId);
      
      if (result) {
        await fetchLots();
        return true;
      }
      
      errorMessage.value = 'Failed to remove task from lot';
      return false;
    } catch (e) {
      print('Error in removeTask controller: $e');
      errorMessage.value = 'Error removing task from lot: $e';
      return false;
    } finally {
      isLoading.value = false;
    }
  }
  
  Future<bool> syncTasks(int lotId, List<int> taskIds, List<int> originalTaskIds) async {
    isLoading.value = true;
    errorMessage.value = '';
    
    try {
      print('Controller: Syncing tasks for lot $lotId');
      print('Original task IDs: $originalTaskIds');
      print('New task IDs: $taskIds');
      
      // Compare original and new task IDs to determine what changed
      final List<int> addedTasks = taskIds.where((id) => !originalTaskIds.contains(id)).toList();
      final List<int> removedTasks = originalTaskIds.where((id) => !taskIds.contains(id)).toList();
      
      print('Tasks to add: $addedTasks');
      print('Tasks to remove: $removedTasks');
      
      if (addedTasks.isEmpty && removedTasks.isEmpty) {
        print('No changes to tasks');
        return true; // No changes needed
      }
      
      bool success = true;
      
      // Add new tasks if any
      if (addedTasks.isNotEmpty) {
        success = await _lotRepository.affectTasks(lotId, addedTasks);
        if (!success) {
          errorMessage.value = 'Failed to add tasks to lot';
          return false;
        }
      }
      
      // Remove tasks if any
      for (final taskId in removedTasks) {
        final removeSuccess = await _lotRepository.removeTask(lotId, taskId);
        if (!removeSuccess) {
          success = false;
          errorMessage.value = 'Failed to remove some tasks from lot';
          // Continue with other removals even if one fails
        }
      }
      
      // Refresh lots data
      await fetchLots();
      return success;
    } catch (e) {
      print('Error in syncTasks controller: $e');
      errorMessage.value = 'Error syncing tasks: $e';
      return false;
    } finally {
      isLoading.value = false;
    }
  }
  
  void clearForm() {
    nameController.clear();
    descriptionController.clear();
    selectedTaskIds.clear();
  }
  
  void setFormValues(Lot lot) {
    nameController.text = lot.name;
    descriptionController.text = lot.description;
    selectedTaskIds.assignAll(lot.taskIds);
  }
  
  void searchLots(String query) {
    if (query.isEmpty) {
      filteredLots.assignAll(lots);
      return;
    }
    
    final lowercaseQuery = query.toLowerCase();
    filteredLots.assignAll(lots.where((lot) {
      return lot.name.toLowerCase().contains(lowercaseQuery) ||
             lot.description.toLowerCase().contains(lowercaseQuery);
    }).toList());
  }
}
