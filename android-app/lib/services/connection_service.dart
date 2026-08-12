import 'package:android_app/core/network/api_config.dart';

import 'package:http/http.dart' as http;

class ConnectionService {
  Future<bool> checkBackendConnection() async {
    try {
      final response = await http.get(
        Uri.parse(ApiConfig.apiBaseUrl)
      );

      return response.statusCode >= 200 && response.statusCode < 500;
    } catch (e) {
      return false;
    }
  }
}