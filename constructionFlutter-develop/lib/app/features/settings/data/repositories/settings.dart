import 'package:dartz/dartz.dart';
import '../../../../core/network/failures.dart';

abstract class SettingsRepository {
  Future<Either<Failure, dynamic?>> changePassword({
    required String oldPassword,
    required String newPassword,
    required int userId,
  });

  Future<Either<Failure, dynamic?>> updateImageProfile({
    required int userId,
    required int imageId,
  });

  Future<Either<Failure, dynamic?>> deleteUser({
    required int userId,
  });

  Future<Either<Failure, dynamic?>> getOrganizations();
}