import 'dart:convert';

import '../core/network/api_exception.dart';
import '../core/network/api_service.dart';
import '../models/interview_analytics_model.dart';
import '../models/interview_detail_model.dart';
import '../models/interview_history_model.dart';
import '../models/interview_model.dart';

class InterviewService {
  final ApiService _apiService = ApiService.instance;

  Future<InterviewModel> createInterview({
    required String jobRole,
    required String difficulty,
    required int totalQuestions,
  }) async {
    final response = await _apiService.post(
      '/interviews',
      authenticated: true,
      body: {
        'job_role': jobRole,
        'difficulty': difficulty,
        'total_questions': totalQuestions,
      },
    );

    final data = _decode(response.body);

    if (response.statusCode == 201) {
      return InterviewModel.fromJson(data);
    }

    throw ApiException(
      statusCode: response.statusCode,
      message: _errorMessage(
        data,
        'Unable to create interview.',
      ),
    );
  }

  Future<List<InterviewQuestion>> generateQuestions(
      String interviewId,
      ) async {
    final response = await _apiService.post(
      '/interviews/$interviewId/generate-questions',
      authenticated: true,
    );

    final data = _decode(response.body);

    if (response.statusCode == 200) {
      final questions =
      data['questions'] as List;

      return questions
          .map(
            (item) => InterviewQuestion.fromJson(
          item as Map<String, dynamic>,
        ),
      )
          .toList();
    }

    throw ApiException(
      statusCode: response.statusCode,
      message: _errorMessage(
        data,
        'Unable to generate interview questions.',
      ),
    );
  }

  Future<AnswerEvaluation> submitAnswer({
    required String interviewId,
    required int questionNumber,
    required String answer,
  }) async {
    final response = await _apiService.post(
      '/interviews/$interviewId/answer',
      authenticated: true,
      body: {
        'question_number': questionNumber,
        'answer': answer,
      },
    );

    final data = _decode(response.body);

    if (response.statusCode == 200) {
      return AnswerEvaluation.fromJson(data);
    }

    throw ApiException(
      statusCode: response.statusCode,
      message: _errorMessage(
        data,
        'Unable to evaluate your answer.',
      ),
    );
  }

  Future<CompleteInterviewResult> completeInterview(
      String interviewId,
      ) async {
    final response = await _apiService.post(
      '/interviews/$interviewId/complete',
      authenticated: true,
    );

    final data = _decode(response.body);

    if (response.statusCode == 200) {
      return CompleteInterviewResult.fromJson(
        data,
      );
    }

    throw ApiException(
      statusCode: response.statusCode,
      message: _errorMessage(
        data,
        'Unable to complete interview.',
      ),
    );
  }

  Map<String, dynamic> _decode(String body) {
    if (body.isEmpty) {
      return {};
    }

    try {
      final decoded = jsonDecode(body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } catch (_) {}

    return {};
  }

  String _errorMessage(
      Map<String, dynamic> data,
      String fallback,
      ) {
    final detail = data['detail'];

    if (detail is String && detail.isNotEmpty) {
      return detail;
    }

    return fallback;
  }

  Future<List<InterviewHistoryItem>>
  getInterviewHistory() async {
    final response =
    await _apiService.get(
      '/interviews',
      authenticated: true,
    );

    final data = _decode(response.body);

    if (response.statusCode == 200) {
      final interviews =
          data['interviews'] as List? ?? [];

      return interviews
          .map(
            (item) =>
            InterviewHistoryItem.fromJson(
              item as Map<String, dynamic>,
            ),
      )
          .toList();
    }

    throw ApiException(
      statusCode: response.statusCode,
      message: _errorMessage(
        data,
        'Unable to load interview history.',
      ),
    );
  }

  Future<InterviewDetailModel>
  getInterviewDetails(
      String interviewId,
      ) async {
    final response =
    await _apiService.get(
      '/interviews/$interviewId',
      authenticated: true,
    );

    final data = _decode(response.body);

    if (response.statusCode == 200) {
      return InterviewDetailModel.fromJson(
        data,
      );
    }

    throw ApiException(
      statusCode: response.statusCode,
      message: _errorMessage(
        data,
        'Unable to load interview details.',
      ),
    );
  }

  Future<InterviewAnalytics>
  getInterviewAnalytics() async {
    final response =
    await _apiService.get(
      '/dashboard/progress',
      authenticated: true,
    );

    final data = _decode(response.body);

    if (response.statusCode == 200) {
      return InterviewAnalytics.fromJson(
        data,
      );
    }

    throw ApiException(
      statusCode: response.statusCode,
      message: _errorMessage(
        data,
        'Unable to load your progress.',
      ),
    );
  }
}