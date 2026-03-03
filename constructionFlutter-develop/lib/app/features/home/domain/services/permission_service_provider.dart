import 'package:constructionflutter/app/features/home/data/models/permission_model.dart';
import 'package:constructionflutter/app/features/home/data/repositories/home.dart';
import 'package:constructionflutter/app/features/home/domain/services/permission_service.dart';
import 'package:get/get.dart';

/// Provider for the PermissionService that makes it easy to access throughout the app
class PermissionServiceProvider {
  /// Singleton instance of the PermissionServiceProvider
  static final PermissionServiceProvider _instance = PermissionServiceProvider._internal();
  
  /// Private constructor for singleton pattern
  PermissionServiceProvider._internal();
  
  /// Factory constructor that returns the singleton instance
  factory PermissionServiceProvider() => _instance;
  
  /// Cache of permission services by project ID
  final Map<int, PermissionService> _permissionServiceCache = {};
  
  /// Creates or returns a cached PermissionService for the given project and user
  /// 
  /// [projectId] - The ID of the project
  /// [userId] - The ID of the user
  /// Returns a Future that resolves to a PermissionService
  Future<PermissionService> getPermissionService(int projectId, int userId) async {
    // Check if we already have a cached service for this project
    if (_permissionServiceCache.containsKey(projectId)) {
      return _permissionServiceCache[projectId]!;
    }
    
    try {
      // Get the HomeRepository to fetch permissions
      final homeRepo = Get.find<HomeRepository>();
      
      // Fetch project permissions
      final result = await homeRepo.getProjectNameAndPermissions(projectId, userId);
      
      return result.fold(
        (failure) {
          // On failure, return a service with empty permissions
          final emptyPermissions = PermissionProjectModel(
            projectName: null,
            permissionSlugs: [],
          );
          return PermissionService(emptyPermissions);
        },
        (permissionProject) {
          // Create a new permission service with the fetched permissions
          final permissionService = PermissionService(permissionProject);
          
          // Cache the service for future use
          _permissionServiceCache[projectId] = permissionService;
          
          return permissionService;
        }
      );
    } catch (e) {
      // Handle any exceptions and return a service with empty permissions
      final emptyPermissions = PermissionProjectModel(
        projectName: null,
        permissionSlugs: [],
      );
      return PermissionService(emptyPermissions);
    }
  }
  
  /// Clears the cache for a specific project
  void clearCache(int projectId) {
    _permissionServiceCache.remove(projectId);
  }
  
  /// Clears the entire cache
  void clearAllCache() {
    _permissionServiceCache.clear();
  }
}
