import 'package:get/get.dart';

import '../core/network/api_exception.dart';
import '../models/dashboard_model.dart';
import '../services/dashboard_service.dart';

class DashboardController extends GetxController {
  final DashboardService _dashboardService =
  DashboardService();

  final RxBool isLoading = false.obs;

  final RxString errorMessage = ''.obs;

  final Rxn<DashboardModel> dashboard =
  Rxn<DashboardModel>();

  @override
  void onInit() {
    super.onInit();

    loadDashboard();
  }

  Future<void> loadDashboard() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final result =
      await _dashboardService.getDashboard();

      dashboard.value = result;
    } on ApiException catch (error) {
      errorMessage.value = error.message;
    } catch (_) {
      errorMessage.value =
      'Unable to load your dashboard.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshDashboard() async {
    await loadDashboard();
  }
}