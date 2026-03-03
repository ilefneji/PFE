import '../../../login/data/models/user.dart';

abstract class RegisterDataSource {
  Future<User?> inviteUser({
    required String email,
  });

  Future<User?> resendActivationCode({
    required String email,
  });

  Future<UserModel?> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required int idOrganization,
    required String function,
    required List<dynamic> userProjectPermissions,
  });

  Future<dynamic?> sendValidationCode({
    required String email,
    required String password,
  });

  Future<dynamic?> validateActivationCode({
    required String email,
    required int activationCode,
  });

Future<UserModel?> updateUser({
  required String? firstName,
  required String? lastName,
  required int? organizationId,
  required String? function,
  List<dynamic>? userProjectPermissions,
  bool isActive = true,
});

}
