import 'package:android_app/controllers/auth_controller.dart';
import 'package:android_app/controllers/dashboard_controller.dart';
import 'package:get/get.dart';

class ControllerBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<AuthController>(  // Get.lazyPut will create authcontroller when it is actually needed.
      AuthController(),
      permanent: true
    );

    Get.lazyPut<DashboardController>(
        () => DashboardController()
    );
  }
}