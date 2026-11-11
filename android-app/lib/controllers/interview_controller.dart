import 'package:get/get.dart';

import '../core/constants/app_config.dart';
import '../core/constants/mock_evaluation_data.dart';
import '../core/constants/mock_interview_data.dart';
import '../core/network/api_exception.dart';
import '../models/interview_analytics_model.dart';
import '../models/interview_detail_model.dart';
import '../models/interview_history_model.dart';
import '../models/interview_model.dart';
import '../models/interview_state.dart';
import '../services/interview_service.dart';
import '../models/interview_report_model.dart';

class InterviewController extends GetxController {
  final InterviewService _interviewService =
  InterviewService();

  final RxBool isLoading = false.obs;

  final RxBool isSubmitting = false.obs;

  final RxString errorMessage = ''.obs;

  final RxBool isHistoryLoading = false.obs;

  final RxBool isTargetedInterview = false.obs;

  bool isResumeBasedInterview = false;

  bool canRetryGeneration = true;

  final RxString targetTopic = ''.obs;

  final RxList<InterviewHistoryItem>
  interviewHistory =
      <InterviewHistoryItem>[].obs;

  final RxString historyError =
      ''.obs;

  final Rxn<InterviewModel> interview =
  Rxn<InterviewModel>();

  final Rx<InterviewState> interviewState =
      InterviewState.idle.obs;

  final RxList<InterviewQuestion> questions =
      <InterviewQuestion>[].obs;

  final RxList<AnswerEvaluation> evaluations =
      <AnswerEvaluation>[].obs;

  final RxList<String> submittedAnswers =
      <String>[].obs;

  final RxInt currentQuestionIndex = 0.obs;

  final Rxn<DateTime> interviewExpiresAt = Rxn<DateTime>();

  final Rxn<InterviewDetailModel>
  selectedInterview =
  Rxn<InterviewDetailModel>();

  final Rx<InterviewAnalytics>
  interviewAnalytics =
      InterviewAnalytics.empty().obs;

  final RxBool isAnalyticsLoading =
      false.obs;

  final RxString analyticsError =
      ''.obs;

  final RxBool isDetailLoading =
      false.obs;

  final RxString detailError =
      ''.obs;

  final Rxn<AnswerEvaluation> lastEvaluation =
  Rxn<AnswerEvaluation>();

  final Rxn<CompleteInterviewResult>
  completionResult =
  Rxn<CompleteInterviewResult>();

  bool get hasQuestions =>
      questions.isNotEmpty;

  double get completedPercentage {
    return completionResult.value?.percentage ?? 0;
  }

  InterviewQuestion? get currentQuestion {
    if (questions.isEmpty) {
      return null;
    }

    if (currentQuestionIndex.value >=
        questions.length) {
      return null;
    }

    return questions[
    currentQuestionIndex.value];
  }

  bool get isLastQuestion =>
      currentQuestionIndex.value ==
          questions.length - 1;

  List<InterviewReportItem>
  get interviewReport {
    final report =
    <InterviewReportItem>[];

    for (var i = 0;
    i < questions.length;
    i++) {
      final question = questions[i];

      final evaluationIndex =
      evaluations.indexWhere(
            (item) =>
        item.questionNumber ==
            question.questionNumber,
      );

      if (evaluationIndex == -1) {
        continue;
      }

      final answer =
      i < submittedAnswers.length
          ? submittedAnswers[i]
          : '';

      report.add(
        InterviewReportItem(
          question: question,
          answer: answer,
          evaluation:
          evaluations[evaluationIndex],
        ),
      );
    }

    return report;
  }

  Future<bool> createInterview({
    required String? jobRole,
    required String difficulty,
    required int totalQuestions,
    bool isTargeted = false,
    String? targetTopic,
    bool isResumeBased = false,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      isTargetedInterview.value = isTargeted;
      this.targetTopic.value = targetTopic ?? '';
      isResumeBasedInterview = isResumeBased;

      if (isTargeted) {
        final result =
        await _interviewService.createTargetedInterview(
          difficulty: difficulty,
          totalQuestions: totalQuestions,
        );

        interview.value = InterviewModel(
          id: result['interview_id'] as String,
          jobRole: 'Weak Topics',
          difficulty: result['difficulty'] as String,
          totalQuestions: result['total_questions'] as int,
          status: result['status'] as String,
          createdAt: DateTime.now(),
        );
      } else {
        final result =
        await _interviewService.createInterview(
          jobRole: jobRole,
          difficulty: difficulty,
          totalQuestions: totalQuestions,
        );

        interview.value = result;
      }

      return true;
    } on ApiException catch (error) {
      errorMessage.value = error.message;
      return false;
    } catch (_) {
      errorMessage.value = 'An error occurred while creating your interview.';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> generateQuestions() async {
    final currentInterview =
        interview.value;

    canRetryGeneration = true;

    if (currentInterview == null) {
      errorMessage.value =
      'Interview has not been created.';

      interviewState.value =
          InterviewState.error;

      return false;
    }

    try {
      isLoading.value = true;

      interviewState.value =
          InterviewState.preparing;

      errorMessage.value = '';

      if (AppConfig.useMockInterviewData) {
        await Future.delayed(
          const Duration(milliseconds: 800),
        );

        questions.assignAll(
          MockInterviewData.questions
              .take(
            currentInterview.totalQuestions,
          )
              .toList(),
        );

        currentQuestionIndex.value = 0;

        return true;
      }

      final result = await _withRetry(
            () {
          if (isTargetedInterview.value) {
            return _interviewService.generateTargetedQuestions(
              currentInterview.id,
            );
          }

          if (isResumeBasedInterview) {
            return _interviewService.generateResumeQuestions(
              currentInterview.id,
            );
          }

          return _interviewService.generateQuestions(
            currentInterview.id,
          );
        },
      );

      questions.assignAll(result);

      currentQuestionIndex.value = 0;

      interviewState.value =
          InterviewState.answering;

      return true;
    } on ApiException catch (error) {
      errorMessage.value = error.message;

      interviewState.value =
          InterviewState.error;

      return false;
    } catch (_) {
      errorMessage.value =
      'Unable to generate questions.';

      interviewState.value =
          InterviewState.error;

      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> submitAnswer(
      String answer,
      ) async {

    if (isSubmitting.value) {
      return false;
    }
    final currentInterview =
        interview.value;

    final question = currentQuestion;

    final trimmedAnswer = answer.trim();

    if (currentInterview == null ||
        question == null) {
      errorMessage.value =
      'Interview question is unavailable.';

      return false;
    }

    if (trimmedAnswer.length < 5) {
      errorMessage.value =
      'Your answer must contain at least 5 characters.';
      return false;
    }

    if (trimmedAnswer.length > 5000) {
      errorMessage.value =
      'Your answer cannot exceed 5000 characters.';
      return false;
    }

    try {
      interviewState.value =
          InterviewState.evaluating;

      isSubmitting.value = true;
      errorMessage.value = '';
      lastEvaluation.value = null;

      if (AppConfig.useMockInterviewData) {
        await Future.delayed(
          const Duration(seconds: 1),
        );

        final evaluation =
        MockEvaluationData.evaluate(
          questionNumber:
          question.questionNumber,
          answer: trimmedAnswer,
        );

        lastEvaluation.value =
            evaluation;

        _submittedAnswer(
          question.questionNumber,
          trimmedAnswer,
        );

        _saveEvaluation(
          evaluation,
        );

        interviewState.value =
            InterviewState.answering;

        return true;
      }

      final result = await _withRetry(
            () => _interviewService.submitAnswer(
          interviewId: currentInterview.id,
          questionNumber:
          question.questionNumber,
          answer: trimmedAnswer,
        ),
      );

      lastEvaluation.value = result;

      _submittedAnswer(
        question.questionNumber,
        trimmedAnswer,
      );

      _saveEvaluation(result);

      interviewState.value =
          InterviewState.answering;

      return true;
    } on ApiException catch (error) {
      errorMessage.value = error.message;

      interviewState.value =
          InterviewState.error;

      return false;
    } catch (_) {
      errorMessage.value =
      'Unable to submit your answer.';

      interviewState.value =
          InterviewState.error;

      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  void _submittedAnswer(
      int questionNumber,
      String answer,
      ) {
    final index = questions.indexWhere(
          (question) =>
      question.questionNumber ==
          questionNumber,
    );

    if (index == -1) {
      return;
    }

    while (submittedAnswers.length <= index) {
      submittedAnswers.add('');
    }

    submittedAnswers[index] = answer;
  }

  Future<T> _withRetry<T>(
      Future<T> Function() action,
      ) async {
    Object? lastError;

    for (
    var attempt = 0;
    attempt <= AppConfig.maxRetryAttempts;
    attempt++
    ) {
      try {
        return await action();
      } on ApiException catch (error) {
        // Never retry quota, authentication or client errors.
        if (error.statusCode == 429 ||
            error.statusCode < 500) {
          rethrow;
        }

        lastError = error;

        if (attempt == AppConfig.maxRetryAttempts) {
          rethrow;
        }

        await Future.delayed(AppConfig.retryDelay);
      } catch (error) {
        lastError = error;

        if (attempt == AppConfig.maxRetryAttempts) {
          rethrow;
        }

        await Future.delayed(AppConfig.retryDelay);
      }
    }

    throw lastError ?? Exception('Request failed.');
  }

  void _saveEvaluation(
      AnswerEvaluation evaluation,
      ) {
    final existingIndex =
    evaluations.indexWhere(
          (item) =>
      item.questionNumber ==
          evaluation.questionNumber,
    );

    if (existingIndex == -1) {
      evaluations.add(evaluation);
    } else {
      evaluations[existingIndex] =
          evaluation;
    }
  }

  void moveToNextQuestion() {
    if (!isLastQuestion) {
      currentQuestionIndex.value++;
      lastEvaluation.value = null;
    }
  }

  Future<bool> completeInterview() async {
    final currentInterview =
        interview.value;

    if (currentInterview == null) {
      errorMessage.value =
      'Interview has not been created.';
      return false;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';

      if (AppConfig.useMockInterviewData) {
        await Future.delayed(
          const Duration(milliseconds: 700),
        );

        final evaluations = <AnswerEvaluation>[];

        for (var i = 0; i < questions.length; i++) {
          final questionNumber = questions[i].questionNumber;

          // Find an evaluation that already exists for this question
          final existingIndex = this.evaluations.indexWhere(
                (item) => item.questionNumber == questionNumber,
          );

          if (existingIndex != -1) {
            evaluations.add(this.evaluations[existingIndex]);
          } else {
            // Question was never answered
            evaluations.add(
              AnswerEvaluation(
                questionNumber: questionNumber,
                score: 0,
                feedback: 'No answer provided.',
              ),
            );
          }
        }

        final totalScore = evaluations.fold<int>(
          0,
              (sum, item) => sum + item.score,
        );

        final maxScore =
            evaluations.length * 100;

        final percentage = maxScore == 0
            ? 0.0
            : (totalScore / maxScore) * 100;

        completionResult.value =
            CompleteInterviewResult(
              interviewId:
              currentInterview.id,
              totalScore: totalScore,
              maxScore: maxScore,
              percentage: percentage,
              overallFeedback:
              'You completed your development interview successfully. '
                  'Once the ML service is connected, this section will contain '
                  'AI-generated overall feedback.',
            );

        return true;
      }

      final result =
      await _interviewService
          .completeInterview(
        currentInterview.id,
      );

      completionResult.value = result;

      return true;
    } on ApiException catch (error) {
      errorMessage.value = error.message;
      return false;
    } catch (_) {
      errorMessage.value =
      'Unable to complete interview.';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> restoreActiveInterview() async {
    try {
      isLoading.value = true;
      canRetryGeneration = true;
      errorMessage.value = '';

      final data = await _interviewService.getActiveInterview();

      if (data == null) {
        return false;
      }

      // Restore interview details.
      interview.value = InterviewModel.fromJson({
        'id': data['interview_id'],
        'job_role': data['job_role'] ?? 'Resume-Based',
        'difficulty': data['difficulty'],
        'total_questions': data['total_questions'],
        'status': data['status'],
        'created_at': data['started_at'],
      });

      // Restore expiry time.
      interviewExpiresAt.value = DateTime.parse(
        data['expires_at'],
      ).toLocal();

      // Restore questions.
      final savedQuestions = data['questions'] as List? ?? [];

      questions.assignAll(
        savedQuestions.map(
              (item) => InterviewQuestion.fromJson(
            Map<String, dynamic>.from(item),
          ),
        ),
      );

      // Restore saved answers and evaluations.
      submittedAnswers.clear();
      evaluations.clear();

      for (final item in savedQuestions) {
        final question = Map<String, dynamic>.from(item);

        submittedAnswers.add(
          question['answer']?.toString() ?? '',
        );

        if (question['answer'] != null &&
            question['answer'].toString().isNotEmpty) {
          evaluations.add(
            AnswerEvaluation.fromJson({
              'question_number': question['question_number'],
              'score': question['score'] ?? 0,
              'feedback': question['feedback'] ?? '',
            }),
          );
        }
      }

      // Restore the current question position.
      final questionNumber =
          data['current_question_number'] as int? ?? 1;

      currentQuestionIndex.value = questions.isEmpty
          ? 0
          : (questionNumber - 1).clamp(0, questions.length - 1);

      // Restore interview type.
      isTargetedInterview.value =
          data['interview_type'] == 'targeted';

      targetTopic.value = data['topic']?.toString() ?? '';

      if (questions.isEmpty) {
        canRetryGeneration = false;

        interviewState.value = InterviewState.error;
        errorMessage.value =
        'This interview has no saved questions yet. '
            'Please start a new interview when AI question generation is available.';
      } else {
        interviewState.value = InterviewState.answering;
      }

      return true;
    } on ApiException catch (error) {
      errorMessage.value = error.message;
      return false;
    } catch (error) {
      errorMessage.value = 'Unable to restore your interview.';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  void resetInterview() {
    interview.value = null;
    questions.clear();
    evaluations.clear();
    submittedAnswers.clear();
    currentQuestionIndex.value = 0;
    lastEvaluation.value = null;
    completionResult.value = null;
    errorMessage.value = '';
    isTargetedInterview.value = false;
    isResumeBasedInterview = false;
    targetTopic.value = '';
    interviewExpiresAt.value = null;
  }

  Future<void> loadInterviewHistory() async {
    try {
      isHistoryLoading.value = true;
      historyError.value = '';

      final result =
      await _interviewService
          .getInterviewHistory();

      interviewHistory.assignAll(result);
    } on ApiException catch (error) {
      historyError.value =
          error.message;
    } catch (_) {
      historyError.value =
      'Unable to load interview history.';
    } finally {
      isHistoryLoading.value = false;
    }
  }

  Future<bool> loadInterviewDetails(
      String interviewId,
      ) async {
    try {
      isDetailLoading.value = true;
      detailError.value = '';

      final result =
      await _interviewService
          .getInterviewDetails(
        interviewId,
      );

      selectedInterview.value =
          result;

      return true;
    } on ApiException catch (error) {
      detailError.value =
          error.message;

      return false;
    } catch (_) {
      detailError.value =
      'Unable to load interview details.';

      return false;
    } finally {
      isDetailLoading.value = false;
    }
  }

  Future<bool> loadInterviewAnalytics() async {
    try {
      isAnalyticsLoading.value = true;
      analyticsError.value = '';

      final result =
      await _interviewService
          .getInterviewAnalytics();

      interviewAnalytics.value =
          result;

      return true;
    } on ApiException catch (error) {
      analyticsError.value =
          error.message;

      return false;
    } catch (_) {
      analyticsError.value =
      'Unable to load your progress right now.';

      return false;
    } finally {
      isAnalyticsLoading.value = false;
    }
  }
}
