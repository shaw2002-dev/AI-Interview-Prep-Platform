import 'dart:convert';

import '../models/recommendation_model.dart';
import '../core/network/api_service.dart';

class RecommendationService {
  final ApiService _apiService;

  RecommendationService(this._apiService);

  Future<RecommendationResponse>
  getRecommendations() async {
    final response = await _apiService.get(
      '/dashboard/recommendations',
      authenticated: true,
    );

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      final data =
      jsonDecode(response.body)
      as Map<String, dynamic>;

      return RecommendationResponse
          .fromJson(data);
    }

    throw Exception(
      'Failed to load recommendations: '
          '${response.statusCode}',
    );
  }
}