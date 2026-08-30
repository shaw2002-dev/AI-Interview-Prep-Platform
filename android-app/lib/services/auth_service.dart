import 'dart:convert';

import '../core/network/api_exception.dart';
import '../core/network/api_service.dart';
import '../core/storage/token_storage.dart';
import '../models/auth_response.dart';
import '../models/signup_response.dart';

class AuthService {
  final ApiService _apiService = ApiService.instance;

  Future<SignupResponse> signup({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final response = await _apiService.post(
      '/auth/signup',
      body: {
        'full_name': fullName,
        'email': email,
        'password': password,
      },
    );

    final data = _decodeResponse(response.body);

    if (response.statusCode == 201) {
      return SignupResponse.fromJson(data);
    }

    throw ApiException(
      statusCode: response.statusCode,
      message: _extractErrorMessage(
        data,
        fallback: 'Signup failed.',
      ),
    );
  }

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiService.postForm(
      '/auth/login',
      body: {
        'username': email,
        'password': password,
      },
    );

    final data = _decodeResponse(response.body);

    if (response.statusCode == 200) {
      final authResponse = AuthResponse.fromJson(data);

      await TokenStorage.saveToken(
        authResponse.accessToken,
      );

      return authResponse;
    }

    throw ApiException(
      statusCode: response.statusCode,
      message: _extractErrorMessage(
        data,
        fallback: 'Login failed.',
      ),
    );
  }

  Future<bool> validateToken() async {
    final response = await _apiService.get(
      '/users/me',
      authenticated: true,
    );

    return response.statusCode == 200;
  }

  Future<void> logout() async {
    await TokenStorage.removeToken();
  }

  Map<String, dynamic> _decodeResponse(String body) {
    if (body.isEmpty) {
      return {};
    }

    try {
      final decoded = jsonDecode(body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      return {};
    } catch (_) {
      return {};
    }
  }

  String _extractErrorMessage(
      Map<String, dynamic> data, {
        required String fallback,
      }) {
    final detail = data['detail'];

    if (detail is String && detail.isNotEmpty) {
      return detail;
    }

    return fallback;
  }
}