import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthController extends GetxController {
  final AuthRepository _authRepository;
  final RxBool isLoading = false.obs;
  final RxBool isLoggedIn = false.obs;
  final Rxn<User> currentUser = Rxn<User>();

  AuthController(this._authRepository);

  @override
  void onInit() {
    super.onInit();
    checkLoginStatus();
  }

  Future<void> checkLoginStatus() async {
    isLoggedIn.value = await _authRepository.isLoggedIn();
    if (isLoggedIn.value) {
      currentUser.value = await _authRepository.getCurrentUser();
      Get.offAllNamed('/dashboard');
    }
  }

  Future<bool> login(String email, String password) async {
    isLoading.value = true;

    try {
      final (user, token) = await _authRepository.login(email, password);

      if (user == null || token == null) {
        Get.snackbar(
          'error'.tr,
          'invalid_credentials'.tr,
          backgroundColor: const Color(0xFFFF3B30),
          colorText: const Color(0xFFFFFFFF),
          snackPosition: SnackPosition.TOP,
        );
        return false;
      }

      if (!user.isAdmin) {
        Get.snackbar(
          'error'.tr,
          "Vous n'êtes pas administrateur. Pour accéder au tableau de bord, veuillez contacter le responsable.", // ajoutez cette clé dans vos traductions
          backgroundColor: const Color(0xFFFF3B30),
          colorText: const Color(0xFFFFFFFF),
          snackPosition: SnackPosition.BOTTOM,
        );
        return false;
      }

      // Si tout est OK
      currentUser.value = user;
      isLoggedIn.value = true;
      Get.offAllNamed('/dashboard');
      return true;

    } catch (e) {
      Get.snackbar(
        'error'.tr,
        e.toString(),
        backgroundColor: const Color(0xFFFF3B30),
        colorText: const Color(0xFFFFFFFF),
        snackPosition: SnackPosition.TOP,
      );
      return false;

    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await _authRepository.logout();
    currentUser.value = null;
    isLoggedIn.value = false;
    Get.offAllNamed('/login');
  }

  String get userFullName => currentUser.value?.fullName ?? '';

  String get userEmail => currentUser.value?.email ?? '';

  String get userFunction => currentUser.value?.function ?? '';
}
