import 'package:get/get.dart';

import '../core/network/api_exception.dart';
import '../models/user_model.dart';
import '../services/user_service.dart';

class UserController extends GetxController {
  final UserService _userService;

  UserController({
    required UserService userService,
  }) : _userService = userService;

  final Rxn<UserModel> currentUser =
  Rxn<UserModel>();

  final RxBool isLoading =
      false.obs;

  final RxString errorMessage =
      ''.obs;

  Future<bool> loadCurrentUser() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final user =
      await _userService
          .getCurrentUser();

      currentUser.value = user;

      return true;
    } on ApiException catch (error) {
      errorMessage.value =
          error.message;

      return false;
    } catch (_) {
      errorMessage.value =
      'Unable to load your profile.';

      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> updateProfile({
    required String fullName,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final updatedUser =
      await _userService.updateProfile(
        fullName: fullName,
      );

      currentUser.value = updatedUser;

      return true;
    } on ApiException catch (error) {
      errorMessage.value = error.message;
      return false;
    } catch (_) {
      errorMessage.value =
      'Unable to update your profile.';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      await _userService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

      return true;
    } on ApiException catch (error) {
      errorMessage.value = error.message;
      return false;
    } catch (_) {
      errorMessage.value =
      'Unable to change password.';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  String get displayName {
    return currentUser.value?.fullName ??
        'User';
  }

  String get email {
    return currentUser.value?.email ??
        '';
  }
}