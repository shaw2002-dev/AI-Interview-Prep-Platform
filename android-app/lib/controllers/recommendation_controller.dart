import 'package:get/get.dart';

import '../models/recommendation_model.dart';
import '../services/recommendation_service.dart';

class RecommendationController
    extends GetxController {
  final RecommendationService
  _recommendationService;

  RecommendationController(
      this._recommendationService,
      );

  final recommendations =
      <RecommendationModel>[].obs;

  final showAllRecommendations = false.obs;

  final isLoading = false.obs;

  final errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();

    loadRecommendations();
  }

  Future<void> loadRecommendations() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response =
      await _recommendationService
          .getRecommendations();

      recommendations.assignAll(
        response.recommendations,
      );
    } catch (e) {
      errorMessage.value =
      'Unable to load recommendations.';
    } finally {
      isLoading.value = false;
    }
  }
}