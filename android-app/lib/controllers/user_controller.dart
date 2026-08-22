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

  String get displayName {
    return currentUser.value?.fullName ??
        'User';
  }

  String get email {
    return currentUser.value?.email ??
        '';
  }
}