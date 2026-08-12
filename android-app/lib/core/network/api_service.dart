
import 'dart:convert';

import 'package:android_app/core/network/api_config.dart';
import 'package:http/http.dart' as http;

class ApiService {
  ApiService._();

  static final ApiService instance = ApiService._();

  Future<http.Response> get(
      String endpoint, {
        Map<String, String>? headers
      }) async {
    final uri = Uri.parse('${ApiConfig.apiBaseUrl}$endpoint');

    return await http.get(
      uri,
      headers: headers
    );
  }

  Future<http.Response> post(
      String endpoint, {
        Map<String, dynamic>? body,
        Map<String, String>? headers
  }) async {
    final uri = Uri.parse(
      '${ApiConfig.apiBaseUrl}$endpoint'
    );

    return await http.post(
        uri,
      headers: {
          'Content-Type': 'application/json',
        ...?headers
      },
      body: body != null ? jsonEncode(body): null // jsonEncode will convert Dart data into json.
    );
  }

  Future<http.Response> put(
      String endpoint, {
        Map<String, dynamic>? body,
        Map<String, String>? headers
      }) async {
    final uri = Uri.parse(
      '${ApiConfig.apiBaseUrl}$endpoint'
    );

    return await http.put(
        uri,
      headers: {
          'Content-Type': 'application/json',
        ...?headers
      },
      body: body != null ? jsonEncode(body): null
    );
  }

  Future<http.Response> delete(
      String endpoint, {
        Map<String, String>? headers
      }) async {
    final uri = Uri.parse(
      '${ApiConfig.apiBaseUrl}$endpoint'
    );

    return await http.delete(
      uri,
      headers: headers
    );
  }
}