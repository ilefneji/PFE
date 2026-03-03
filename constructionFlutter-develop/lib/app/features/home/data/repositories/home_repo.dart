import 'package:constructionflutter/app/features/home/data/models/project.dart';
import 'package:constructionflutter/app/features/home/data/models/user-project-payment-model.dart';
import 'package:constructionflutter/app/core/services/injector.dart';
import 'package:constructionflutter/app/core/helpers/hive_helper.dart';
import 'package:dartz/dartz.dart';

import '../../../../core/helpers/failure_helper.dart';
import '../../../../core/network/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../../login/data/models/user.dart';
import '../../../subscription/data/models/subscription_model.dart';
import '../data_sources/home_client_impl.dart';
import '../models/config_model.dart';
import '../models/organization.dart';
import '../models/permission_model.dart';
import '../models/planning.dart';
import '../models/project.dart';
import '../models/role.dart';
import 'home.dart';

class HomeRepoImpl implements HomeRepository {
  NetworkInfo networkInfo;
  HomeDataSourceImpl homeDataSource;

  HomeRepoImpl({
    required this.networkInfo,
    required this.homeDataSource,
  });

  @override
  Future<Either<Failure, List<ProjectModel>?>> getAllProjects() => FailureHelper.instance(
        method: () async => await homeDataSource.getAllProject(),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, Map<String, dynamic>>> addProject(ProjectModel projectModel) => FailureHelper.instance(
        method: () async => await homeDataSource.addProject(projectModel),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, Map<String, dynamic>>> updateProject(ProjectModel projectModel) => FailureHelper.instance(
        method: () async => await homeDataSource.updateProject(projectModel),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, Map<String, dynamic>>> archiveProject(int idProject) => FailureHelper.instance(
        method: () async => await homeDataSource.archiveProject(idProject),
        networkInfo: networkInfo,
      );



  @override
  Future<Either<Failure, Map<String, dynamic>>> deleteProject(int idProject) => FailureHelper.instance(
        method: () async => await homeDataSource.deleteProject(idProject),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, Map<String, dynamic>>> getProjectById(int idProject) => FailureHelper.instance(
        method: () async => await homeDataSource.getProjectById(idProject),
        networkInfo: networkInfo,
      );



  @override
  Future<Either<Failure, Map<String, dynamic>>> addPlanning(Planning planning) => FailureHelper.instance(
        method: () async => await homeDataSource.addPlanning(planning),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, Map<String, dynamic>>> updatePlanning(Planning planning) => FailureHelper.instance(
        method: () async => await homeDataSource.updatePlanning(planning),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, Map<String, dynamic>>> deletePlanning(int idPlanning) => FailureHelper.instance(
        method: () async => await homeDataSource.deletePlanning(idPlanning),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, List<RoleModel>?>> getAllRoles() => FailureHelper.instance(
        method: () async => await homeDataSource.getAllRoles(),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, List<OrganizationModel>?>> getAllOrganizations() => FailureHelper.instance(
        method: () async => await homeDataSource.getAllOrganizations(),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, List<User>?>> getAllUsers() => FailureHelper.instance(
        method: () async => await homeDataSource.getAllUsers(),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, Map<String, dynamic>>> addUserProjectRole({
    required int projectId,
    required int userId,
    required List<String> listSlugs,
  }) =>
      FailureHelper.instance(
        method: () async => await homeDataSource.addUserProjectRole(projectId: projectId, userId: userId, listSlugs: listSlugs),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, Map<String, dynamic>>> addRole({
    required String nameRole,
    required String slugRole,
    required List<String> permissionSlugs,
  }) =>
      FailureHelper.instance(
        method: () async => await homeDataSource.addRole(nameRole: nameRole, slugRole: slugRole, permissionSlugs: permissionSlugs),
        networkInfo: networkInfo,
      );
      
  @override
  Future<Either<Failure, List<UserProjectPaymentModel>?>> getUserProjectPaymentStatus() => FailureHelper.instance(
        method: () async {
          // Get the current user ID from the session or auth service
          final userId = await _getCurrentUserId();
          return await homeDataSource.getUserProjectPaymentStatus(userId);
        },
        networkInfo: networkInfo,
      );
      
  Future<int> _getCurrentUserId() async {
    try {
      final user = injector<HiveHelper>().getUser();
      return user?.id ?? 0;
    } catch (e) {
      // Fallback to a default user ID if there's an error
      return 0;
    }
  }
  
  @override
  Future<Either<Failure, ConfigModel?>> getDefaultConfig() => FailureHelper.instance(
        method: () async => await homeDataSource.getDefaultConfig(),
        networkInfo: networkInfo,
      );
      
  @override
  Future<Either<Failure, Map<String, dynamic>>> updatePayment(UserSubscriptionModel paymentData) => FailureHelper.instance(
        method: () async => await homeDataSource.updatePayment(paymentData),
        networkInfo: networkInfo,
      );
  @override
  Future<Either<Failure, PermissionProjectModel>> getProjectNameAndPermissions(int projectId, int userId) => FailureHelper.instance(
        method: () async => await homeDataSource.getProjectNameAndPermissions(projectId, userId),
        networkInfo: networkInfo,
      );

}
