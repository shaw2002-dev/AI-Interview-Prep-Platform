import 'dart:convert';

import '../core/network/api_exception.dart';
import '../core/network/api_service.dart';
import '../models/dashboard_model.dart';

class DashboardService {
  final ApiService _apiService = ApiService.instance;

  Future<DashboardModel> getDashboard() async {
    final response = await _apiService.get(
      '/dashboard',
      authenticated: true,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      return DashboardModel.fromJson(
        data as Map<String, dynamic>,
      );
    }

    Map<String, dynamic> errorData = {};

    try {
      final decoded = jsonDecode(response.body);

      if (decoded is Map<String, dynamic>) {
        errorData = decoded;
      }
    } catch (_) {
      // Keep empty error data.
    }

    throw ApiException(
      statusCode: response.statusCode,
      message: errorData['detail'] ??
          'Unable to load dashboard.',
    );
  }
}