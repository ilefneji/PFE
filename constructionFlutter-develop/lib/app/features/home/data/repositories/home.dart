import 'package:constructionflutter/app/features/home/data/models/project.dart';
import 'package:constructionflutter/app/features/home/data/models/user-project-payment-model.dart';
import '../../../subscription/data/models/subscription_model.dart';
import 'package:dartz/dartz.dart';

import '../../../../core/network/failures.dart';
import '../../../login/data/models/user.dart';
import '../models/config_model.dart';
import '../models/organization.dart';
import '../models/permission_model.dart';
import '../models/planning.dart';
import '../models/role.dart';

abstract class HomeRepository {
  Future<Either<Failure, List<ProjectModel?>?>> getAllProjects();

  Future<Either<Failure, Map<String, dynamic>>> addProject(ProjectModel projectModel);

  Future<Either<Failure, Map<String, dynamic>>> updateProject(ProjectModel projectModel);

  Future<Either<Failure, Map<String, dynamic>>> archiveProject(int idProject);

  Future<Either<Failure, Map<String, dynamic>>> deleteProject(int idProject);

  Future<Either<Failure, Map<String, dynamic>>> getProjectById(int idProject);

  Future<Either<Failure, Map<String, dynamic>>> addPlanning(Planning planning);

  Future<Either<Failure, Map<String, dynamic>>> updatePlanning(Planning planning);

  Future<Either<Failure, Map<String, dynamic>>> deletePlanning(int idPlanning);


  Future<Either<Failure, List<RoleModel?>?>> getAllRoles();

  Future<Either<Failure, List<OrganizationModel?>?>> getAllOrganizations();

  Future<Either<Failure, List<User?>?>> getAllUsers();

  Future<Either<Failure, Map<String, dynamic>>> addUserProjectRole({
    required int projectId,
    required int userId,
    required List<String> listSlugs,
  });

  Future<Either<Failure, Map<String, dynamic>>> addRole({
    required String nameRole,
    required String slugRole,
    required List<String> permissionSlugs,
  });
  
  Future<Either<Failure, List<UserProjectPaymentModel>?>> getUserProjectPaymentStatus();
  
  Future<Either<Failure, ConfigModel?>> getDefaultConfig();
  
  Future<Either<Failure, Map<String, dynamic>>> updatePayment(UserSubscriptionModel paymentData);
  Future<Either<Failure, PermissionProjectModel>> getProjectNameAndPermissions(int projectId, int userId);
}
