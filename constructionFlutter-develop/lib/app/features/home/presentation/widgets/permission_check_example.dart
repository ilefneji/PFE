import 'package:constructionflutter/app/features/home/domain/services/permission_service.dart';
import 'package:constructionflutter/app/features/home/domain/services/permission_service_provider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Example widget that demonstrates how to use the PermissionService
class PermissionCheckExample extends StatefulWidget {
  final int projectId;
  final int userId;

  const PermissionCheckExample({
    Key? key,
    required this.projectId,
    required this.userId,
  }) : super(key: key);

  @override
  State<PermissionCheckExample> createState() => _PermissionCheckExampleState();
}

class _PermissionCheckExampleState extends State<PermissionCheckExample> {
  final PermissionServiceProvider _permissionProvider = PermissionServiceProvider();
  PermissionService? _permissionService;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPermissions();
  }

  Future<void> _loadPermissions() async {
    setState(() {
      _isLoading = true;
    });

    try {
      _permissionService = await _permissionProvider.getPermissionService(
        widget.projectId,
        widget.userId,
      );
    } catch (e) {
      debugPrint('Error loading permissions: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_permissionService == null) {
      return const Center(child: Text('Failed to load permissions'));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Project: ${_permissionService!.getProjectName() ?? 'Unknown'}',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        const Text('Available Permissions:', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ..._buildPermissionsList(),
        const SizedBox(height: 16),
        _buildActionButton('lot', 'Access Lots'),
        _buildActionButton('plans', 'View Plans'),
        _buildActionButton('activity', 'View Activity'),
        _buildActionButton('tasks', 'Manage Tasks'),
        _buildActionButton('control', 'Access Controls'),
        _buildActionButton('user_management', 'Manage Users'),
      ],
    );
  }

  List<Widget> _buildPermissionsList() {
    final permissions = _permissionService!.getAllPermissions();
    
    if (permissions.isEmpty) {
      return [const Text('No permissions available')];
    }
    
    return permissions.map((slug) => Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text('• $slug'),
    )).toList();
  }

  Widget _buildActionButton(String slug, String actionName) {
    final hasPermission = _permissionService!.hasPermission(slug);
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ElevatedButton(
        onPressed: hasPermission ? () {
          Get.snackbar(
            'Permission Granted',
            'You have permission to $actionName',
            snackPosition: SnackPosition.BOTTOM,
          );
        } : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: hasPermission ? Colors.blue : Colors.grey,
        ),
        child: Text(
          actionName,
          style: TextStyle(
            color: hasPermission ? Colors.white : Colors.black54,
          ),
        ),
      ),
    );
  }
}
