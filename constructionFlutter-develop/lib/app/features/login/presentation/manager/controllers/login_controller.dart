import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../../../../core/core.dart';
import '../../../../../core/helpers/helpers.dart';
import '../../../../../core/services/firebase_messaging_service.dart';
import '../../../../../core/services/microsoft_auth_service.dart';
import '../../../../notification/presentation/manager/controller/notification_controller.dart';
import '../../../data/models/user.dart';
import '../../../data/repositories/login_repo.dart';
import 'package:get/get.dart';

import '../../pages/complete_profile_screen.dart';
import '../bindings/complete_profile_binding.dart';

class LoginController extends GetxController with StateMixin<LoginController> {
  LoginController();

  static const List<String> scopes = <String>[
    'email',
    'https://www.googleapis.com/auth/contacts.readonly',
  ];

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    // Using web client ID from google-services.json
    clientId: '420672794830-a84blj1g36egfgaagvgcs8m3rhakn59k.apps.googleusercontent.com',
    scopes: scopes,
  );
  // Login form controllers
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  GlobalKey<FormState> formKey = GlobalKey<FormState>(debugLabel: 'login_form');
  RxBool isLoading = false.obs;

  Future<void> login({required BuildContext context}) async {
    if (formKey.currentState?.validate() ?? false) {
      isLoading.toggle();

      try {
        final result = await injector<LoginRepoImpl>().login(
          password: passwordController.text,
          email: emailController.text,
        );
        await result.fold(
              (l) {
            Helper.showSnackBar('Mot de passe ou login incorrect', context, SnackBarType.error);
          },
              (r) async {
            await _handleSuccessfulAuth(r!, context, 'Connexion réussie avec succès');
          },
        );
      } catch (e) {
        Get.snackbar('Error', 'Error during logging in: $e');
      } finally {
        isLoading.toggle();
      }
    }
  }



  Future<void> _handleSuccessfulAuth(UserModel response, BuildContext context, String message) async {
    if (response != null) {
      await injector<HiveHelper>().setToken(response.token!);
      await injector<HiveHelper>().setUser(response.user!);
      
      // Get Firebase Cloud Messaging token and update it in user profile
      try {
        // Initialize Firebase Messaging service if not already initialized
        final messagingService = FirebaseMessagingService();
        await messagingService.initialize();
        
        // Get the FCM token
        final fcmToken = await messagingService.getToken();
        
        // Update the token in the user profile
        if (fcmToken != null && response.user?.id != null) {
          await messagingService.updateUserToken(fcmToken, response.user!.id!);
        }
      } catch (e) {
        debugPrint('Error updating FCM token: $e');
        // Don't block the login flow if FCM token update fails
      }
      
      clearData();
      
      // Check if user needs to complete profile
      if (response.user?.isActive == false) {
        // Redirect to complete profile screen with binding
        await Get.offAll(
          () => CompleteProfileScreen(),
          binding: CompleteProfileBinding(),
        );
      } else {
        // Initialize notification controller and refresh notifications
        final notificationController = Get.put(NotificationController());
        // Refresh notification data for the new user
        await notificationController.getCountNotificationByUserId();
        await notificationController.getAllNotificationByUserId();
        await Future.delayed(const Duration(seconds: 1));
        await Get.offAllNamed(AppRoutes.HOME);
        Helper.showSnackBar(message, context, SnackBarType.success);
      }
      
      isLoading.value = false;
    }
  }

  // Google Sign In
  Future<void> completeProfile({
    required String firstName,
    required String lastName,
    required String phone,
    required String function,
  }) async {
    try {
      isLoading.value = true;
      final user = injector<HiveHelper>().getUser();
      
      if (user != null) {
        // Update local user data
        user.firstname = firstName;
        user.lastname = lastName;
        user.phone = phone;
        user.function = function;
        user.isActive = true; // Mark as active after completing profile
        
        // Save updated user data
        await injector<HiveHelper>().setUser(user);
        
        // Here you would typically make an API call to update the user's profile on the server
        // For example:
        // final result = await injector<LoginRepoImpl>().updateProfile(
        //   userId: user.id!,
        //   firstName: firstName,
        //   lastName: lastName,
        //   phone: phone,
        //   function: function,
        // );
        
        // After successful update, proceed to home
        final notificationController = Get.put(NotificationController());
        await notificationController.getCountNotificationByUserId();
        await notificationController.getAllNotificationByUserId();
        
        await Get.offAllNamed(AppRoutes.HOME);
        Get.snackbar(
          'Success',
          'Profile updated successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update profile. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      rethrow;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> handleGoogleSignIn({required BuildContext context, bool isLogin = true}) async {
    try {
      isLoading.value = true;
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      
      if (googleUser == null) {
        Helper.showSnackBar('Google sign in was cancelled', context, SnackBarType.error);
        return;
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final idToken = googleAuth.idToken;

      print('Google ID Token: $idToken');

      if (idToken == null) {
        Helper.showSnackBar('Failed to get Google ID token', context, SnackBarType.error);
        return;
      }

      final result = isLogin
          ? await injector<LoginRepoImpl>().googleLogin(token: idToken)
          : await injector<LoginRepoImpl>().googleRegister(token: idToken);

      await result.fold(
        (l) {
          Helper.showSnackBar(
              l.message ?? (isLogin ? 'Error during Google login' : 'Error during Google registration'),
              context,
              SnackBarType.error
          );
        },
        (r) async {
          // Refresh notifications for Google login
          await _handleSuccessfulAuth(
              r!,
              context,
              isLogin ? 'Google login successful' : 'Google registration successful'
          );
          // Ensure notification controller is refreshed
          final notificationController = Get.find<NotificationController>();
          await notificationController.getCountNotificationByUserId();
          await notificationController.getAllNotificationByUserId();
        },
      );
    } catch (e) {
      print('Google Sign In Error: $e');
      Helper.showSnackBar(
        'Error during Google authentication: ${e.toString()}',
        context,
        SnackBarType.error
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Microsoft Sign In
  Future<void> handleMicrosoftSignIn({required BuildContext context, bool isLogin = true}) async {
    try {
      isLoading.value = true;
      final token = await MicrosoftAuthService.signIn();

      if (token == null) {
        Helper.showSnackBar(
          'Microsoft authentication was cancelled or failed',
          context,
          SnackBarType.error
        );
        return;
      }

      final result = isLogin
          ? await injector<LoginRepoImpl>().microsoftLogin(token: token)
          : await injector<LoginRepoImpl>().microsoftRegister(token: token);

      await result.fold(
        (l) {
          Helper.showSnackBar(
            l.message ?? (isLogin ? 'Error during Microsoft login' : 'Error during Microsoft registration'),
            context,
            SnackBarType.error
          );
        },
        (r) async {
          // Refresh notifications for Microsoft login
          await _handleSuccessfulAuth(
              r!,
              context,
              isLogin ? 'Microsoft login successful' : 'Microsoft registration successful'
          );
          // Ensure notification controller is refreshed
          final notificationController = Get.find<NotificationController>();
          await notificationController.getCountNotificationByUserId();
          await notificationController.getAllNotificationByUserId();
        },
      );
    } catch (e) {
      print('Microsoft Sign In Error: $e');
      Helper.showSnackBar(
        'Error during Microsoft authentication: ${e.toString()}',
        context,
        SnackBarType.error
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Apple Sign In
  Future<void> handleAppleSignIn({required BuildContext context, bool isLogin = true}) async {
    try {
      isLoading.value = true;
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      final token = credential.identityToken;
      if (token != null) {
        final result = isLogin
            ? await injector<LoginRepoImpl>().appleLogin(token: token)
            : await injector<LoginRepoImpl>().appleRegister(token: token);

        await result.fold(
              (l) {
            Helper.showSnackBar(
                isLogin ? 'Erreur lors de la connexion avec Apple' : 'Erreur lors de l\'inscription avec Apple',
                context,
                SnackBarType.error
            );
          },
              (r) async {
                // Refresh notifications for Apple login
                await _handleSuccessfulAuth(
                    r!,
                    context,
                    isLogin ? 'Connexion avec Apple réussie' : 'Inscription avec Apple réussie'
                );
                // Ensure notification controller is refreshed
                final notificationController = Get.find<NotificationController>();
                await notificationController.getCountNotificationByUserId();
                await notificationController.getAllNotificationByUserId();
              },
        );
      }
    } catch (e) {
      Helper.showSnackBar(
          isLogin ? 'Erreur lors de la connexion avec Apple' : 'Erreur lors de l\'inscription avec Apple',
          context,
          SnackBarType.error
      );
    } finally {
      isLoading.value = false;
    }
  }

  void clearData() {
    // Clear login form
    emailController.clear();
    passwordController.clear();
  }
  
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
  
  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
  /// Logout the user and clear all stored data
  Future<void> logout() async {
    try {
      isLoading.value = true;
      
      // Delete FCM token from Firebase
      final messagingService = FirebaseMessagingService();
      await messagingService.deleteToken();
      
      // Clear local storage
      await injector<HiveHelper>().logout();
      
      // Navigate to login screen
      await Get.offAllNamed(AppRoutes.LOGIN);
    } catch (e) {
      debugPrint('Error during logout: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
