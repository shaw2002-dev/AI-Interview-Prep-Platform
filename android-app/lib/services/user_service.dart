import 'dart:convert';

import '../core/network/api_exception.dart';
import '../core/network/api_service.dart';
import '../models/user_model.dart';

class UserService {
  final ApiService _apiService;

  UserService({
    required ApiService apiService,
  }) : _apiService = apiService;

  Future<UserModel> getCurrentUser() async {
    final response = await _apiService.get(
      '/users/me',
      authenticated: true,
    );

    final data =
    _decode(response.body);

    if (response.statusCode == 200) {
      return UserModel.fromJson(data);
    }

    throw ApiException(
      statusCode: response.statusCode,
      message: _errorMessage(
        data,
        'Unable to load your profile.',
      ),
    );
  }

  Future<UserModel> updateProfile({
    required String fullName,
  }) async {
    final response = await _apiService.put(
      '/users/me',
      body: {
        'full_name': fullName,
      },
      authenticated: true,
    );

    final data = _decode(response.body);

    if (response.statusCode == 200) {
      return UserModel.fromJson(data);
    }

    throw ApiException(
      statusCode: response.statusCode,
      message: _errorMessage(
        data,
        'Unable to update your profile.',
      ),
    );
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final response = await _apiService.put(
      '/auth/change-password',
      body: {
        'current_password': currentPassword,
        'new_password': newPassword,
      },
      authenticated: true,
    );

    final data = _decode(response.body);

    if (response.statusCode == 200) {
      return;
    }

    throw ApiException(
      statusCode: response.statusCode,
      message: _errorMessage(
        data,
        'Unable to change password.',
      ),
    );
  }

  Map<String, dynamic> _decode(
      String body,
      ) {
    return jsonDecode(body)
    as Map<String, dynamic>;
  }

  String _errorMessage(
      Map<String, dynamic> data,
      String fallback,
      ) {
    final detail = data['detail'];

    if (detail is String &&
        detail.isNotEmpty) {
      return detail;
    }

    return fallback;
  }
}