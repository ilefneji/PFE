import 'package:hive_flutter/hive_flutter.dart';

import '../../features/login/data/models/user.dart';


class HiveHelper {

  Future initHiveBoxes() async {
    await Hive.initFlutter();
    await Future.forEach(_HiveKeys.values, (_HiveKeys element) async {
      await Hive.openBox(element.name);
    });
  }


  Future<void> setIsFirst(bool isFirst) async {
    await Hive.box(_HiveKeys.isFirst.name).put(_HiveKeys.isFirst.name, isFirst);
  }

  bool getIsFirst() => Hive.box(_HiveKeys.isFirst.name).isNotEmpty ? Hive.box(_HiveKeys.isFirst.name).get(_HiveKeys.isFirst.name) : true;

  /* Future<void> logout(BuildContext context) async {
    await Hive.box(_HiveKeys.user.name + _name).clear();
    await Hive.box(_HiveKeys.token.name + _name).clear();
    Navigator.of(context)
        .pushNamedAndRemoveUntil(Routes.login, (Route<dynamic> route) => false);
  }*/

  Future<void> setToken(String token) async {
    await Hive.box(_HiveKeys.token.name).put(_HiveKeys.token.name , token);
  }

  String? getToken() => Hive.box(_HiveKeys.token.name).isNotEmpty ? Hive.box(_HiveKeys.token.name).get(_HiveKeys.token.name) : null;
  User? getUser() {
    final userData = Hive.box(_HiveKeys.user.name).get(_HiveKeys.user.name);

    if (userData != null && userData is Map<dynamic, dynamic>) {
      try {
        final convertedData = userData.cast<String, dynamic>(); // Convert to Map<String, dynamic>
        return User.fromJson(convertedData);
      } catch (e) {
        print("Error parsing user data: $e");
      }
    }

    return null;
  }



  Future<void> setUser(User user) async {
    await Hive.box(_HiveKeys.user.name).put(_HiveKeys.user.name , user.toJson());
  }
  Future<void> logout() async {
    await Hive.box(_HiveKeys.user.name).clear();
    await Hive.box(_HiveKeys.token.name).clear();
    await Hive.box(_HiveKeys.fcmToken.name).clear();
  }
  
  /// Store FCM token in local storage
  Future<void> setFcmToken(String token) async {
    await Hive.box(_HiveKeys.fcmToken.name).put(_HiveKeys.fcmToken.name, token);
  }
  
  /// Get stored FCM token
  String? getFcmToken() => Hive.box(_HiveKeys.fcmToken.name).isNotEmpty 
      ? Hive.box(_HiveKeys.fcmToken.name).get(_HiveKeys.fcmToken.name) 
      : null;
      
  /// Remove FCM token from local storage
  Future<void> removeFcmToken() async {
    await Hive.box(_HiveKeys.fcmToken.name).clear();
  }

}

enum _HiveKeys {  isFirst, token, user, fcmToken }
