import 'package:constructionflutter/app/features/login/data/models/user.dart';
import 'package:dartz/dartz.dart';

import '../../../../core/network/failures.dart';

abstract class LoginRepository {
  Future<Either<Failure, UserModel?>> login({
    required String email,
    required String password,
  });
  
  Future<Either<Failure, UserModel?>> googleLogin({required String token});
  Future<Either<Failure, UserModel?>> googleRegister({required String token});
  
  Future<Either<Failure, UserModel?>> microsoftLogin({required String token});
  Future<Either<Failure, UserModel?>> microsoftRegister({required String token});
  
  Future<Either<Failure, UserModel?>> appleLogin({required String token});
  Future<Either<Failure, UserModel?>> appleRegister({required String token});
  
  Future<Either<Failure, dynamic?>> forgetPassword({required String email});
  Future<Either<Failure, dynamic?>> verificationResetPasswordCode({
    required String email,
    required int resetCode,
  });
  Future<Either<Failure, dynamic?>> changePassword({
    required String email,
    required String resetCode,
    required String newPassword,
  });
  
  // Device token management
  Future<Either<Failure, bool>> updateDeviceToken({
    required int userId,
    required String deviceToken,
  });
}
