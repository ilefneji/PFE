import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/widgets/search_field_widget.dart';
import '../controllers/user_controller.dart';
import '../../domain/entities/user.dart';

class UserListPage extends StatelessWidget {
  const UserListPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final UserController controller = Get.find<UserController>();
    
    return Scaffold(
      appBar: AppBar(
        title: Text('users'.tr),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SearchFieldWidget(
              controller: controller.searchController,
              onChanged: (value) {
                controller.searchUsers(value);
              },
              hintText: 'search_users'.tr,
            ),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
      
              if (controller.users.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.person_off, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        'no_users_found'.tr,
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                );
              }
              
              if (controller.filteredUsers.isEmpty && controller.searchController.text.isNotEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        'no_results_found'.tr,
                        style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'try_different_search'.tr,
                        style: TextStyle(color: Colors.grey[500]),
                      ),
                    ],
                  ),
                );
              }

        return Column(
          children: [
            // Error message display
            if (controller.errorMessage.value.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(8),
                color: Colors.red.shade100,
                width: double.infinity,
                child: Text(
                  controller.errorMessage.value,
                  style: TextStyle(color: Colors.red.shade900),
                ),
              ),
            
            // User list
            Expanded(
              child: ListView.builder(
                itemCount: controller.filteredUsers.length,
                itemBuilder: (context, index) {
                  final user = controller.filteredUsers[index];
                  return _buildUserListItem(context, user, controller);
                },
              ),
            ),
          ],
        );
      }),

    )]));
  }

  Widget _buildUserListItem(BuildContext context, UserModel user, UserController controller) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 1,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => Get.toNamed('/users/${user.id}'),
        child: Container(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: user.isActive! ? Colors.blue : Colors.grey, width: 4)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Modern avatar with gradient background
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: user.isActive! 
                            ? [Colors.blue.shade300, Colors.blue.shade600] 
                            : [Colors.grey.shade300, Colors.grey.shade500],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          '${(user.firstname?.isNotEmpty ?? false ? user.firstname![0] : '')}${(user.lastname?.isNotEmpty ?? false ? user.lastname![0] : '')}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // User info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "${user.firstname} ${user.lastname}",
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user.email ?? '',
                            style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          if (user.function != null && user.function!.isNotEmpty)
                            Text(
                              user.function!,
                              style: TextStyle(fontSize: 14, color: Colors.blue.shade700),
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                    // Status badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: user.isActive! ? Colors.green.shade50 : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: user.isActive! ? Colors.green.shade200 : Colors.grey.shade300),
                      ),
                      child: Text(
                        user.isActive! ? 'active'.tr : 'inactive'.tr,
                        style: TextStyle(
                          color: user.isActive! ? Colors.green.shade700 : Colors.grey.shade700,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 12),
                
                // Contact info with subtle divider
                Container(
                  padding: const EdgeInsets.only(top: 12),
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: Colors.grey.shade200, width: 1)),
                  ),
                  child: Row(
                    children: [
                      // Organization
                      if (user.organization != null)
                        Expanded(
                          child: Row(
                            children: [
                              Icon(Icons.business, size: 16, color: Colors.grey.shade500),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  user.organization!.name ?? 'N/A',
                                  style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      // Phone
                      if (user.phone != null && user.phone.toString().isNotEmpty)
                        Expanded(
                          child: Row(
                            children: [
                              Icon(Icons.phone, size: 16, color: Colors.grey.shade500),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  user.phone.toString(),
                                  style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                
                // Action buttons
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [

                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => _handleMenuAction(
                              user.isActive! ? 'deactivate' : 'activate', user, controller),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Row(
                              children: [
                                Icon(
                                  user.isActive! ? Icons.person_off_outlined : Icons.person_outlined,
                                  size: 16,
                                  color: user.isActive! ? Colors.grey.shade700 : Colors.green.shade700,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  user.isActive! ? 'deactivate'.tr : 'activate'.tr,
                                  style: TextStyle(
                                    color: user.isActive! ? Colors.grey.shade700 : Colors.green.shade700,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Delete button
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => _handleMenuAction('delete', user, controller),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Row(
                              children: [
                                Icon(Icons.delete_outline, size: 16, color: Colors.red.shade700),
                                const SizedBox(width: 4),
                                Text('delete'.tr, style: TextStyle(color: Colors.red.shade700, fontSize: 13)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleMenuAction(String action, UserModel user, UserController controller) async {
    switch (action) {
      case 'edit':
        Get.toNamed('/users/${user.id}/edit');
        break;
      case 'activate':
        final result = await controller.activateUser(user.id!);
        if (result) {
          Get.snackbar(
            'success'.tr,
            'user_activated'.tr,
            backgroundColor: Colors.green.shade100,
            colorText: Colors.green.shade900,
          );
        }
        break;
      case 'deactivate':
        final result = await controller.deactivateUser(user.id!);
        if (result) {
          Get.snackbar(
            'success'.tr,
            'user_deactivated'.tr,
            backgroundColor: Colors.green.shade100,
            colorText: Colors.green.shade900,
          );
        }
        break;
      case 'delete':
        Get.dialog(
          AlertDialog(
            title: Text('confirm_delete'.tr),
            content: Text('delete_user_confirmation'.tr),
            actions: [
              TextButton(
                onPressed: () => Get.back(),
                child: Text('cancel'.tr),
              ),
              TextButton(
                onPressed: () async {
                  Get.back();
                  final result = await controller.deleteUser(user.id!);
                  if (result) {
                    Get.snackbar(
                      'success'.tr,
                      'user_deleted'.tr,
                      backgroundColor: Colors.green.shade100,
                      colorText: Colors.green.shade900,
                    );
                  }
                },
                child: Text('delete'.tr, style: const TextStyle(color: Colors.red)),
              ),
            ],
          ),
        );
        break;
    }
  }
}
