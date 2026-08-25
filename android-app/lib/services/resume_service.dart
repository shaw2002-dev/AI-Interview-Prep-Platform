import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/network/api_exception.dart';
import '../core/network/api_service.dart';
import '../models/resume_model.dart';

class ResumeService {
  final ApiService _apiService =
      ApiService.instance;

  Future<ResumeUploadResponse> uploadResume(
      String filePath,
      ) async {
    final streamedResponse =
    await _apiService.postMultipart(
      '/resumes/upload',
      filePath: filePath,
      fieldName: 'file',
      authenticated: true,
    );

    final response =
    await http.Response.fromStream(
      streamedResponse,
    );

    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      throw ApiException(
        statusCode: response.statusCode,
        message: response.body,
      );
    }

    return ResumeUploadResponse.fromJson(
      jsonDecode(response.body),
    );
  }

  Future<ResumeParseResponse> parseResume() async {
    final response =
    await _apiService.post(
      '/resumes/parse',
      authenticated: true,
    );

    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      throw ApiException(
        statusCode: response.statusCode,
        message: response.body,
      );
    }

    return ResumeParseResponse.fromJson(
      jsonDecode(response.body),
    );
  }
}