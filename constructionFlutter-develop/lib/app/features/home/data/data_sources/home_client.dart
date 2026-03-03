import '../../../login/data/models/user.dart';
import '../../../subscription/data/models/subscription_model.dart';
import '../models/config_model.dart';
import '../models/organization.dart';
import '../models/permission_model.dart';
import '../models/planning.dart';
import '../models/project.dart';
import '../models/role.dart';
import '../models/user-project-payment-model.dart';

abstract class HomeDataSource {
  Future<List<ProjectModel?>?> getAllProject();

  Future<Map<String, dynamic>> addProject(ProjectModel projectModel);

  Future<Map<String, dynamic>> updateProject(ProjectModel projectModel);

  Future<Map<String, dynamic>> archiveProject(int idProject);

  Future<Map<String, dynamic>> deleteProject(int idProject);

  Future<Map<String, dynamic>> getProjectById(int idProject);

  Future<Map<String, dynamic>> addPlanning(Planning planning);

  Future<Map<String, dynamic>> updatePlanning(Planning planning);

  Future<Map<String, dynamic>> deletePlanning(int idPlanning);

  Future<List<RoleModel?>?> getAllRoles();

  Future<List<OrganizationModel?>?> getAllOrganizations();
  Future<List<UserProjectPaymentModel?>?> getUserProjectPaymentStatus(int userId);

  Future<List<User?>?> getAllUsers();

  Future<Map<String, dynamic>> addUserProjectRole({
    required int projectId,
    required int userId,
    required List<String> listSlugs,
  });

  Future<Map<String, dynamic>> addRole({
    required String nameRole,
    required String slugRole,
    required List<String> permissionSlugs,
  });
  
  Future<ConfigModel?> getDefaultConfig();
  
  Future<Map<String, dynamic>> updatePayment(UserSubscriptionModel paymentData);
  Future<PermissionProjectModel> getProjectNameAndPermissions(int projectId , int userId);
}
