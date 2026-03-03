import 'package:dartz/dartz.dart';

import '../../../../core/network/failures.dart';
import '../../../login/data/models/user.dart';

abstract class RegisterRepository {
  Future<Either<Failure, User?>> inviteUser({
    required String email,
  });

  Future<Either<Failure, User?>> resendActivationCode({
    required String email,
  });

  Future<Either<Failure, UserModel?>> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String function,
    required int idOrganization,
    required List<dynamic> userProjectPermissions,
  });

  Future<Either<Failure, dynamic?>> sendValidationCode({
    required String email,
    required String password,
  });

  Future<Either<Failure, dynamic?>> validateActivationCode({
    required String email,
    required int activationCode,
  });

  Future<Either<Failure, UserModel?>> updateUser({
    required String? firstName,
    required String? lastName,
    required int? organizationId, 
    required String? function,
    List<dynamic>? userProjectPermissions,
    bool isActive = true,
  });
}