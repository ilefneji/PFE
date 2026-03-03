import '../models/user.dart';

abstract class LoginDataSource {
  Future<UserModel?> login({required String email, required String password});

  // Social Authentication Methods
  Future<UserModel?> googleLogin({required String token});
  Future<UserModel?> googleRegister({required String token});

  Future<UserModel?> microsoftLogin({required String token});
  Future<UserModel?> microsoftRegister({required String token});

  Future<UserModel?> appleLogin({required String token});
  Future<UserModel?> appleRegister({required String token});

  Future<dynamic?> forgetPassword({required String email});
  Future<dynamic?> verificationResetPasswordCode({required String email, required int resetCode});
  Future<dynamic?> changePassword({required String email, required String resetCode, required String newPassword});
  
  // Device token management
  Future<bool> updateDeviceToken({required int userId, required String deviceToken});
}
