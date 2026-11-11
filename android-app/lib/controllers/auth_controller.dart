import 'package:android_app/core/network/api_exception.dart';
import 'package:android_app/core/storage/token_storage.dart';
import 'package:android_app/services/auth_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

class AuthController extends GetxController {
  final AuthService _authService = AuthService();

  final RxBool isLoading = false.obs;  // Reactive variables (Rx).

  final RxString errorMessage = ''.obs; // this variables helps UI to react automatically.

  final RxBool isSessionInitialized = false.obs;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final fullNameController = TextEditingController();
  final registerEmailController = TextEditingController();
  final registerPasswordController = TextEditingController();

  void clearError() {
    errorMessage.value = '';
  }

  void clearLoginForm() {
    emailController.clear();
    passwordController.clear();
  }

  void clearSignupForm() {
    fullNameController.clear();
    registerEmailController.clear();
    registerPasswordController.clear();
  }

  void clearAuthForms() {
    clearLoginForm();
    clearSignupForm();
    clearError();
  }

  Future<void> handleAppResumed() async {
    if (!isSessionInitialized.value) return;

    final hasToken = await TokenStorage.hasToken();

    if (!hasToken) return;

    final expired = await TokenStorage.isSessionExpired();

    if (expired) {
      await logout();
      return;
    }

    await TokenStorage.updateLastActive();
  }

  Future<bool> login() async {
    errorMessage.value = '';

    final email = emailController.text.trim();
    final password = passwordController.text;

    if(email.isEmpty) {
      errorMessage.value = 'Please enter your email.';
      return false;
    }

    if(password.isEmpty) {
      errorMessage.value = 'Please enter your password.';
      return false;
    }

    try {
      isLoading.value = true;

      await _authService.login(
        email: email,
        password: password
      );

      isSessionInitialized.value = true;

      return true;
    } catch (e) {
      errorMessage.value = _getErrorMessage(e);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> signup() async {
    errorMessage.value = '';

    final fullName = fullNameController.text.trim();
    final email = registerEmailController.text.trim();
    final password = registerPasswordController.text;

    if(fullName.isEmpty) {
      errorMessage.value = 'Please enter your full name.';
      return false;
    }

    if(email.isEmpty) {
      errorMessage.value = 'Please enter your email.';
      return false;
    }

    if(password.isEmpty) {
      errorMessage.value = 'Please enter your password.';
      return false;
    }

    if(password.length < 8) {
      errorMessage.value = 'Password must be at least 8 characters.';
      return false;
    }

    try {
      isLoading.value = true;

      await _authService.signup(
          fullName: fullName,
          email: email,
          password: password
      );

      return true;
    } catch (e) {
      errorMessage.value = _getErrorMessage(e);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await _authService.logout();

    // Clear all authentication form fields.
    clearAuthForms();

    Get.offAllNamed('/login');
  }

  Future<bool> isLoggedIn() async {
    return await TokenStorage.hasToken();
  }

  // check whether the JWT token is expired or not

  Future<void> checkAuthentication() async {
    try {
      final hasToken = await isLoggedIn();

      if (!hasToken) {
        Get.offAllNamed('/login');
        return;
      }

      // Check whether the user has been inactive for 48 hours.
      final sessionExpired = await TokenStorage.isSessionExpired();

      if (sessionExpired) {
        await logout();
        return;
      }

      // Update activity time only after confirming the session is valid.
      await TokenStorage.updateLastActive();

      // Validate the JWT token with the backend.
      final tokenValid = await _authService.validateToken();

      if (tokenValid) {
        Get.offAllNamed('/home');
      } else {
        await logout();
      }
    } catch (e) {
      await logout();
    }
  }

  String _getErrorMessage(Object error) {
    if (error is ApiException) {
      return error.message;
    }

    return 'Unable to connect to the server. Please try again.';
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();

    fullNameController.dispose();
    registerEmailController.dispose();
    registerPasswordController.dispose();

    super.onClose();
  }
}