import 'package:dartz/dartz.dart';

import '../../../../core/network/failures.dart';
import '../models/user.dart';

abstract class LoginRepository {
  Future<Either<Failure, UserModel?>> login({required String email, required String password});

  Future<Either<Failure, dynamic?>> forgetPassword({required String email});

  Future<Either<Failure, dynamic?>> verificationResetPasswordCode({required String email, required String resetCode});
  Future<Either<Failure, dynamic?>> changePassword({required String email, required String resetCode,required String newPassword});
}
