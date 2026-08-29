import '../../models/interview_model.dart';

class MockEvaluationData {
  MockEvaluationData._();

  static AnswerEvaluation evaluate({
    required int questionNumber,
    required String answer,
  }) {
    final trimmedAnswer = answer.trim();

    // No answer provided
    if (trimmedAnswer.isEmpty) {
      return AnswerEvaluation(
        questionNumber: questionNumber,
        score: 0,
        feedback: 'No answer provided.',
      );
    }

    final length = trimmedAnswer.length;

    int score;

    if (length < 30) {
      score = 55;
    } else if (length < 100) {
      score = 70;
    } else if (length < 200) {
      score = 82;
    } else {
      score = 90;
    }

    return AnswerEvaluation(
      questionNumber: questionNumber,
      score: score,
      feedback:
      'Development evaluation: your answer contains enough information to continue testing the interview experience. Real AI feedback will replace this once the ML service is available.',
    );
  }
}