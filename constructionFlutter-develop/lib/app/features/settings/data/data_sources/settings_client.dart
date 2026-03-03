abstract class SettingsDataSource {
  Future<dynamic?> changePassword({required String oldPassword, required String newPassword, required int userId});
  Future<dynamic?> updateImageProfile({required int userId, required int imageId});
  Future<dynamic?> deleteUser({required int userId});

  Future<dynamic?> getOrganizations(); 
}

