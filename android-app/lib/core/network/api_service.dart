import 'dart:convert';

import 'package:http/http.dart' as http;

import '../storage/token_storage.dart';
import 'api_config.dart';

class ApiService {
  ApiService._();

  static final ApiService instance = ApiService._();

  Future<Map<String, String>> _headers({
    bool authenticated = false,
    Map<String, String>? headers,
  }) async {
    final defaultHeaders = <String, String>{
      'Content-Type': 'application/json',
      ...?headers,
    };

    if (authenticated) {
      final token = await TokenStorage.getToken();

      if (token != null && token.isNotEmpty) {
        defaultHeaders['Authorization'] = 'Bearer $token';
      }
    }

    return defaultHeaders;
  }

  Future<http.Response> get(
      String endpoint, {
        bool authenticated = false,
        Map<String, String>? headers,
      }) async {
    final uri = Uri.parse(
      '${ApiConfig.apiBaseUrl}$endpoint',
    );

    final requestHeaders = await _headers(
      authenticated: authenticated,
      headers: headers,
    );

    return await http.get(
      uri,
      headers: requestHeaders,
    );
  }

  Future<http.Response> post(
      String endpoint, {
        Map<String, dynamic>? body,
        bool authenticated = false,
        Map<String, String>? headers,
      }) async {
    final uri = Uri.parse(
      '${ApiConfig.apiBaseUrl}$endpoint',
    );

    final requestHeaders = await _headers(
      authenticated: authenticated,
      headers: headers,
    );

    return await http.post(
      uri,
      headers: requestHeaders,
      body: body != null ? jsonEncode(body) : null,
    );
  }

  Future<http.Response> postForm(
      String endpoint, {
        required Map<String, String> body,
        Map<String, String>? headers,
      }) async {
    final uri = Uri.parse(
      '${ApiConfig.apiBaseUrl}$endpoint',
    );

    return await http.post(
      uri,
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        ...?headers,
      },
      body: body,
    );
  }

  Future<http.Response> put(
      String endpoint, {
        Map<String, dynamic>? body,
        bool authenticated = false,
        Map<String, String>? headers,
      }) async {
    final uri = Uri.parse(
      '${ApiConfig.apiBaseUrl}$endpoint',
    );

    final requestHeaders = await _headers(
      authenticated: authenticated,
      headers: headers,
    );

    return await http.put(
      uri,
      headers: requestHeaders,
      body: body != null ? jsonEncode(body) : null,
    );
  }

  Future<http.Response> delete(
      String endpoint, {
        bool authenticated = false,
        Map<String, String>? headers,
      }) async {
    final uri = Uri.parse(
      '${ApiConfig.apiBaseUrl}$endpoint',
    );

    final requestHeaders = await _headers(
      authenticated: authenticated,
      headers: headers,
    );

    return await http.delete(
      uri,
      headers: requestHeaders,
    );
  }

  Future<http.StreamedResponse> postMultipart(
      String endpoint, {
        required String filePath,
        required String fieldName,
        bool authenticated = false,
      }) async {
    final uri = Uri.parse(
      '${ApiConfig.apiBaseUrl}$endpoint',
    );

    final request = http.MultipartRequest(
      'POST',
      uri,
    );

    if (authenticated) {
      final token = await TokenStorage.getToken();

      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] =
        'Bearer $token';
      }
    }

    request.files.add(
      await http.MultipartFile.fromPath(
        fieldName,
        filePath,
      ),
    );

    return await request.send();
  }
}