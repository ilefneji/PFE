import 'package:constructionflutter/app/features/login/data/data_sources/login_client_imp.dart';
import 'package:dartz/dartz.dart';

import '../../../../core/helpers/failure_helper.dart';
import '../../../../core/network/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/repositories/login_repository.dart';
import '../models/user.dart';

class LoginRepoImpl implements LoginRepository {
  NetworkInfo networkInfo;
  LoginDataSourceImpl loginDataSource;

  LoginRepoImpl({
    required this.networkInfo,
    required this.loginDataSource,
  });

  @override
  Future<Either<Failure, UserModel?>> login({
    required String password,
    required String email,
  }) =>
      FailureHelper.instance(
        method: () async => await loginDataSource.login(
          password: password,
          email: email,
        ),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, UserModel?>> googleLogin({required String token}) =>
      FailureHelper.instance(
        method: () async => await loginDataSource.googleLogin(token: token),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, UserModel?>> googleRegister({required String token}) =>
      FailureHelper.instance(
        method: () async => await loginDataSource.googleRegister(token: token),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, UserModel?>> microsoftLogin({required String token}) =>
      FailureHelper.instance(
        method: () async => await loginDataSource.microsoftLogin(token: token),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, UserModel?>> microsoftRegister({required String token}) =>
      FailureHelper.instance(
        method: () async => await loginDataSource.microsoftRegister(token: token),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, UserModel?>> appleLogin({required String token}) =>
      FailureHelper.instance(
        method: () async => await loginDataSource.appleLogin(token: token),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, UserModel?>> appleRegister({required String token}) =>
      FailureHelper.instance(
        method: () async => await loginDataSource.appleRegister(token: token),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, dynamic?>> forgetPassword({
    required String email,
  }) =>
      FailureHelper.instance(
        method: () async => await loginDataSource.forgetPassword(
          email: email,
        ),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, dynamic?>> verificationResetPasswordCode({
    required String email,
    required int resetCode,
  }) =>
      FailureHelper.instance(
        method: () async => await loginDataSource.verificationResetPasswordCode(email: email, resetCode: resetCode),
        networkInfo: networkInfo,
      );

  @override
  Future<Either<Failure, dynamic?>> changePassword({
    required String email,
    required String resetCode,
    required String newPassword,

  }) =>
      FailureHelper.instance(
        method: () async => await loginDataSource.changePassword(email: email, resetCode: resetCode,newPassword:newPassword),
        networkInfo: networkInfo,
      );
      
  @override
  Future<Either<Failure, bool>> updateDeviceToken({
    required int userId,
    required String deviceToken,
  }) =>
      FailureHelper.instance(
        method: () async => await loginDataSource.updateDeviceToken(
          userId: userId,
          deviceToken: deviceToken,
        ),
        networkInfo: networkInfo,
      );
}
