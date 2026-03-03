import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';

class UserController extends GetxController {
  final UserRepository _userRepository;
  
  UserController(this._userRepository);

  final RxList<UserModel> users = <UserModel>[].obs;
  final RxList<UserModel> filteredUsers = <UserModel>[].obs;
  final Rx<UserModel?> selectedUser = Rx<UserModel?>(null);
  final RxBool isLoading = false.obs;
  final RxBool isProcessing = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isCreatingUser = false.obs;
  final RxBool isEditingUser = false.obs;
  final TextEditingController searchController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    fetchUsers();
  }

  Future<void> fetchUsers() async {
    isLoading.value = true;
    errorMessage.value = '';
    
    try {
      final result = await _userRepository.getUsers();
      users.value = result;
      filteredUsers.value = result;
    } catch (e) {
      errorMessage.value = 'Failed to load users: $e';
      print('Error fetching users: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getUserById(int id) async {
    isLoading.value = true;
    errorMessage.value = '';
    
    try {
      final result = await _userRepository.getUserById(id);
      if (result != null) {
        selectedUser.value = result;
      } else {
        errorMessage.value = 'User not found';
      }
    } catch (e) {
      errorMessage.value = 'Failed to load user: $e';
      print('Error fetching user: $e');
    } finally {
      isLoading.value = false;
    }
  }




  Future<bool> deleteUser(int id) async {
    isProcessing.value = true;
    errorMessage.value = '';
    
    try {
      final result = await _userRepository.deleteUser(id);
      
      if (result) {
        // Remove the user from the list
        users.removeWhere((user) => user.id == id);
        
        // Clear selected user if it's the same
        if (selectedUser.value?.id == id) {
          selectedUser.value = null;
        }
        
        return true;
      } else {
        errorMessage.value = 'Failed to delete user';
        return false;
      }
    } catch (e) {
      errorMessage.value = 'Error deleting user: $e';
      print('Error deleting user: $e');
      return false;
    } finally {
      isProcessing.value = false;
    }
  }

  Future<bool> activateUser(int id) async {
    isProcessing.value = true;
    errorMessage.value = '';
    
    try {
      final result = await _userRepository.activateUser(id);
      
      if (result) {
        // Update the user status in the list
        final index = users.indexWhere((user) => user.id == id);
        if (index != -1) {
          users[index] = users[index].copyWith(isActive: true);
          users.refresh();
        }
        
        // Update selected user if it's the same
        if (selectedUser.value?.id == id) {
          selectedUser.value = selectedUser.value!.copyWith(isActive: true);
        }
        
        return true;
      } else {
        errorMessage.value = 'Failed to activate user';
        return false;
      }
    } catch (e) {
      errorMessage.value = 'Error activating user: $e';
      print('Error activating user: $e');
      return false;
    } finally {
      isProcessing.value = false;
    }
  }

  Future<bool> deactivateUser(int id) async {
    isProcessing.value = true;
    errorMessage.value = '';
    
    try {
      final result = await _userRepository.deactivateUser(id);
      
      if (result) {
        // Update the user status in the list
        final index = users.indexWhere((user) => user.id == id);
        if (index != -1) {
          users[index] = users[index].copyWith(isActive: false);
          users.refresh();
        }
        
        // Update selected user if it's the same
        if (selectedUser.value?.id == id) {
          selectedUser.value = selectedUser.value!.copyWith(isActive: false);
        }
        
        return true;
      } else {
        errorMessage.value = 'Failed to deactivate user';
        return false;
      }
    } catch (e) {
      errorMessage.value = 'Error deactivating user: $e';
      print('Error deactivating user: $e');
      return false;
    } finally {
      isProcessing.value = false;
    }
  }
  
  void setCreatingUser(bool value) {
    isCreatingUser.value = value;
  }
  
  void setEditingUser(bool value, [UserModel? user]) {
    isEditingUser.value = value;
    if (user != null) {
      selectedUser.value = user;
    }
  }
  
  void clearSelectedUser() {
    selectedUser.value = null;
  }
  
  void searchUsers(String query) {
    if (query.isEmpty) {
      filteredUsers.value = users;
      return;
    }
    
    final lowercaseQuery = query.toLowerCase();
    filteredUsers.assignAll(users.where((user) {
      return (user.firstname?.toLowerCase().contains(lowercaseQuery) ?? false) ||
             (user.lastname?.toLowerCase().contains(lowercaseQuery) ?? false) ||
             (user.email?.toLowerCase().contains(lowercaseQuery) ?? false) ||
             (user.function?.toLowerCase().contains(lowercaseQuery) ?? false);
    }).toList());
  }
  
  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
