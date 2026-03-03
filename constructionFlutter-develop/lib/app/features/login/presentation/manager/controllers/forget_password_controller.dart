import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/enums/enums.dart';
import '../../../../../core/helpers/failure_helper.dart';
import '../../../../../core/helpers/helpers.dart';
import '../../../../../core/services/injector.dart';
import '../../../data/repositories/login_repo.dart';

class ForgetPasswordController extends GetxController {
  final formKeyEmail = GlobalKey<FormState>();
  final formKeyCode = GlobalKey<FormState>();
  final formKeyNewPassword = GlobalKey<FormState>();

  var countdown = 60.obs;
  Timer? _timer;

  final emailController = TextEditingController(); // Email text controller
  final newPasswordController = TextEditingController(); // New password text controller
  final confirmPasswordController = TextEditingController(); // Confirm password text controller

  var isLoading = false.obs; // To handle loading state
  var step = 0.obs; // Track which step the user is on (0 = email, 1 = code, 2 = new password 3= Last Step )
  var isCodeVerified = false.obs; // Check if the code is verified
  var verificationCode = ''.obs; // Verification code entered by the user
  var maxAttempts = 3.obs; // Maximum number of verification attempts
  var remainingAttempts = 3.obs; // Remaining verification attempts
  var lastCodeRequestTime = 0.obs; // Store last code request time in seconds since epoch
  var isFirstAttempt = true.obs; // Flag to track if this is the first attempt

  @override
  void onInit() {
    super.onInit();
    // Initialize with current time in seconds
    lastCodeRequestTime.value = DateTime.now().millisecondsSinceEpoch ~/ 1000;
  }

  void startCountdown() {
    stopCountdown();
    countdown.value = 60;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (countdown.value > 0) {
        countdown.value--;
      } else {
        stopCountdown();
      }
    });
  }

  void stopCountdown() {
    _timer?.cancel();
  }

  Future<void> sendResetCode(BuildContext context) async {
    if (formKeyEmail.currentState?.validate() ?? false || emailController.text.isNotEmpty) {
      // Skip the cooldown check on the first attempt
      if (!isFirstAttempt.value) {
        final currentTime = DateTime.now().millisecondsSinceEpoch ~/ 1000;
        final timeSinceLastRequest = currentTime - lastCodeRequestTime.value;
        
        // Check if 60 seconds have passed since last request
        if (timeSinceLastRequest < 60) {
          final remainingTime = 60 - timeSinceLastRequest;
          Helper.showSnackBar(
            'Veuillez attendre ${remainingTime} secondes avant de demander un nouveau code',
            context,
            SnackBarType.error,
          );
          return;
        }
      }

      isLoading.value = true;
      try {
        final result = await injector<LoginRepoImpl>().forgetPassword(
          email: emailController.text.trim(),
        );

        result.fold(
          (failure) => Helper.showSnackBar(failure.message, context, SnackBarType.error),
          (response) async {
            final int? statusCode = response['statusCode'];
            final String message = response['message'] ?? 'Erreur inconnue';

            if (statusCode == 200) {
              // Update last request time only on successful request
              final currentTime = DateTime.now().millisecondsSinceEpoch ~/ 1000;
              lastCodeRequestTime.value = currentTime;
              
              // Set isFirstAttempt to false after first successful request
              isFirstAttempt.value = false;
              
              Helper.showSnackBar(
                'Un code de réinitialisation a été envoyé à votre adresse email.',
                context,
                SnackBarType.success,
              );
              step.value = 1;
              startCountdown();
              remainingAttempts.value = maxAttempts.value;
            } else {
              Helper.showSnackBar(message, context, SnackBarType.error);
            }
          },
        );
      } finally {
        isLoading.value = false;
      }
    }
  }

  // Resend the code and restart the countdown
  Future<void> resendCode(BuildContext context) async {
    // If the countdown is 0, we can resend regardless of lastCodeRequestTime
    // This ensures UI and logic are in sync
    if (countdown.value > 0) {
      Helper.showSnackBar(
        'Veuillez attendre ${countdown.value} secondes avant de demander un nouveau code',
        context,
        SnackBarType.error,
      );
      return;
    }
    
    // Set isFirstAttempt to true to bypass the cooldown check in sendResetCode
    // This is a resend after countdown, so we want to allow it
    isFirstAttempt.value = true;
    
    await sendResetCode(context);
  }

  // Verify the reset code
  Future<void> verifyCode(BuildContext context) async {
    if (remainingAttempts.value <= 0) {
      Helper.showSnackBar(
        'Nombre maximum de tentatives atteint. Veuillez demander un nouveau code.',
        context,
        SnackBarType.error,
      );
      return;
    }

    
    isLoading.value = true;
    try {
      final result = await injector<LoginRepoImpl>().verificationResetPasswordCode(
        email: emailController.text.trim(),
        resetCode: int.parse(verificationCode.value),
      );

      await result.fold(
        (failure) {
          remainingAttempts.value--;
          Helper.showSnackBar(
            'Code incorrect. ${remainingAttempts.value} tentatives restantes.',
            context,
            SnackBarType.error,
          );
        },
        (response) async {
          final int? statusCode = response['statusCode'];
          final String message = response['message'] ?? 'Erreur inconnue';

          if (statusCode == 200) {
            Helper.showSnackBar(
              'Code vérifié avec succès !',
              context,
              SnackBarType.success,
            );
            step.value = 2;
            isCodeVerified.value = true;
            stopCountdown();
          } else {
            remainingAttempts.value--;
            Helper.showSnackBar(
              '$message. ${remainingAttempts.value} tentatives restantes.',
              context,
              SnackBarType.error,
            );
          }
        },
      );
    } catch (e) {
      remainingAttempts.value--;
      Helper.showSnackBar(
        'Code incorrect. ${remainingAttempts.value} tentatives restantes.',
        context,
        SnackBarType.error,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Reset password with the verified code
  Future<void> resetPassword(BuildContext context) async {
    if (formKeyNewPassword.currentState!.validate()) {
      if (newPasswordController.text != confirmPasswordController.text) {
        Helper.showSnackBar(
          'Les mots de passe ne correspondent pas',
          context,
          SnackBarType.error,
        );
        return;
      }

      if (!_isPasswordStrong(newPasswordController.text)) {
        Helper.showSnackBar(
          'Le mot de passe doit contenir au moins 8 caractères, une majuscule, une minuscule, un chiffre et un caractère spécial',
          context,
          SnackBarType.error,
        );
        return;
      }

      isLoading.value = true;
      try {
        final result = await injector<LoginRepoImpl>().changePassword(
          email: emailController.text.trim(),
          resetCode: verificationCode.value,
          newPassword: newPasswordController.text,
        );

        result.fold(
          (failure) => Helper.showSnackBar(failure.message, context, SnackBarType.error),
          (response) async {
            final int? statusCode = response['statusCode'];
            final String message = response['message'] ?? 'Erreur inconnue';

            if (statusCode == 200) {
              Helper.showSnackBar(
                'Mot de passe modifié avec succès !',
                context,
                SnackBarType.success,
              );
              step.value = 3;
            } else {
              Helper.showSnackBar(message, context, SnackBarType.error);
            }
          },
        );
      } finally {
        isLoading.value = false;
      }
    }
  }

  bool _isPasswordStrong(String password) {
    if (password.length < 8) return false;
    if (!password.contains(RegExp(r'[A-Z]'))) return false;
    if (!password.contains(RegExp(r'[a-z]'))) return false;
    if (!password.contains(RegExp(r'[0-9]'))) return false;
    if (!password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) return false;
    return true;
  }

  @override
  void onClose() {
    emailController.clear();
    verificationCode.value = '';
    newPasswordController.clear();
    confirmPasswordController.clear();
    stopCountdown(); // Stop the countdown when the controller is disposed
    super.onClose();
  }
}
