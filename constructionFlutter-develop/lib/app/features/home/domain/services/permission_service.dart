import 'package:constructionflutter/app/features/home/data/models/permission_model.dart';

import '../../../../core/core.dart';

class PermissionService {
  final PermissionProjectModel _permissionProject;

  PermissionService(this._permissionProject);

  final currentUser = injector<HiveHelper>().getUser();

  bool hasPermission(String slug) {
    if (currentUser?.id == _permissionProject.idOwner) {
      return true;
    }

    if (_permissionProject.permissionSlugs?.isEmpty ?? true) {
      return false;
    }

    // Check if the exact slug exists in the permission slugs
    return _permissionProject.permissionSlugs?.contains(slug) ?? false;
  }

  bool hasAnyPermission(List<String> slugs) {
    if (_permissionProject.permissionSlugs?.isEmpty ?? false || slugs.isEmpty) {
      return false;
    }

    return slugs.any(
        (slug) => _permissionProject.permissionSlugs?.contains(slug) ?? false);
  }

  bool hasAllPermissions(List<String> slugs) {
    if (_permissionProject.permissionSlugs?.isEmpty ?? false || slugs.isEmpty) {
      return false;
    }

    return slugs.every(
        (slug) => _permissionProject.permissionSlugs?.contains(slug) ?? false);
  }

  String? getProjectName() => _permissionProject.projectName;

  List<String> getAllPermissions() =>
      List.from(_permissionProject.permissionSlugs ?? []);

  bool hasPermissionForCategory(String category) {
    if (_permissionProject.permissionSlugs?.isEmpty ?? true) {
      return false;
    }

    // Check if any permission slug contains the category
    return _permissionProject.permissionSlugs
            ?.any((slug) => slug.contains(category)) ??
        false;
  }
}
