import 'package:constructionflutter/app/features/register/data/repositories/register.dart';
import 'package:dartz/dartz.dart';

import '../../../../core/core.dart';
import '../../../login/data/models/user.dart';
import '../data_sources/register_client_imp.dart';

class RegisterRepoImpl implements RegisterRepository {
  NetworkInfo networkInfo;
  RegisterDataSourceImpl registerDataSource;

  RegisterRepoImpl({
    required this.networkInfo,
    required this.registerDataSource,
  });

  @override
  Future<Either<Failure, User?>> inviteUser({
    required String email,
  }) =>
      FailureHelper.instance(
        method: () async => await registerDataSource.inviteUser(
          email: email,
        ),
        networkInfo: networkInfo,
      );  @override
  Future<Either<Failure, User?>> resendActivationCode({
    required String email,
  }) =>
      FailureHelper.instance(
        method: () async => await registerDataSource.resendActivationCode(
          email: email,
        ),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, UserModel?>> register({
    required String? password,
    required String email,
    required String? firstName,
    required String? lastName,
    required List<dynamic>? userProjectPermissions,
    required String? function,
    required int? idOrganization,
  }) =>
      FailureHelper.instance(
        method: () async => await registerDataSource.register(
          password: password,
          email: email,
          lastName: lastName,
          firstName: firstName,
          userProjectPermissions: userProjectPermissions,
          idOrganization: idOrganization,
          function: function,
        ),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, dynamic?>> sendValidationCode({
    required String? password,
    required String email,
  }) =>
      FailureHelper.instance(
        method: () async => await registerDataSource.sendValidationCode(
          password: password,
          email: email,
        ),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, dynamic?>> validateActivationCode({
    required int? activationCode,
    required String email,
  }) =>
      FailureHelper.instance(
        method: () async => await registerDataSource.validateActivationCode(
          activationCode: activationCode,
          email: email,
        ),
        networkInfo: networkInfo,
      );

@override
Future<Either<Failure, UserModel?>> updateUser({
  required String? firstName,
  required String? lastName,
  required int? organizationId, // ✅ changé
  required String? function,
  List<dynamic>? userProjectPermissions,
  bool isActive = true,
}) =>
    FailureHelper.instance(
      method: () async => await registerDataSource.updateUser(
        lastName: lastName,
        firstName: firstName,
        userProjectPermissions: userProjectPermissions,
        organizationId: organizationId, // ✅ changé
        function: function,
        isActive: isActive,
      ),
      networkInfo: networkInfo,
    );
    
}
