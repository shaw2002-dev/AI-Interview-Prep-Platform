import 'package:android_app/controllers/auth_controller.dart';
import 'package:android_app/controllers/dashboard_controller.dart';
import 'package:android_app/controllers/interview_controller.dart';
import 'package:get/get.dart';

import '../core/utils/interview_timer.dart';

class ControllerBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<AuthController>(
      AuthController(),
      permanent: true
    );

    Get.lazyPut<DashboardController>(  // Get.lazyPut will create authcontroller when it is actually needed.
        () => DashboardController()
    );

    Get.lazyPut<InterviewController>(
        () => InterviewController()
    );

    Get.lazyPut<InterviewTimer>(
          () => InterviewTimer(),
    );
  }
}