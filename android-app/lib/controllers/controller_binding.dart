import 'package:android_app/controllers/auth_controller.dart';
import 'package:android_app/controllers/dashboard_controller.dart';
import 'package:android_app/controllers/interview_controller.dart';
import 'package:android_app/controllers/recommendation_controller.dart';
import 'package:android_app/controllers/user_controller.dart';
import 'package:get/get.dart';

import '../core/network/api_service.dart';
import '../core/utils/interview_timer.dart';
import '../services/recommendation_service.dart';
import '../services/user_service.dart';

class ControllerBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<AuthController>(
      AuthController(),
      permanent: true
    );

    Get.lazyPut<DashboardController>(  // Get.lazyPut will create dashboardcontroller when it is actually needed.
        () => DashboardController()
    );

    Get.put<InterviewController>(
      InterviewController(),
      permanent: true,
    );
    Get.lazyPut<InterviewTimer>(
          () => InterviewTimer(),
    );

    Get.put<ApiService>(
      ApiService.instance,
      permanent: true,
    );

    Get.lazyPut<UserService>(
          () => UserService(
        apiService: Get.find<ApiService>(),
      ),
    );

    Get.lazyPut<UserController>(
          () => UserController(
        userService: Get.find<UserService>(),
      ),
    );

    Get.lazyPut<RecommendationService>(
          () => RecommendationService(
        Get.find<ApiService>(),
      ),
    );

    Get.lazyPut<RecommendationController>(
          () => RecommendationController(
        Get.find<RecommendationService>(),
      ),
    );
  }
}