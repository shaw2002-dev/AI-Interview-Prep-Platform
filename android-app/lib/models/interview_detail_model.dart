
class InterviewDetailModel {
  final String id;
  final String jobRole;
  final String difficulty;
  final int totalQuestions;
  final String status;
  final DateTime createdAt;
  final List<InterviewQuestionResult> questions;

  const InterviewDetailModel({
    required this.id,
    required this.jobRole,
    required this.difficulty,
    required this.totalQuestions,
    required this.status,
    required this.createdAt,
    required this.questions,
  });

  factory InterviewDetailModel.fromJson(
      Map<String, dynamic> json,
      ) {
    final questionList = json['questions'] as List? ?? [];

    return InterviewDetailModel(
      id: (json['interview_id'] ?? json['id']).toString(),
      jobRole: json['job_role'] as String? ?? 'Interview',
      difficulty: json['difficulty'] as String? ?? '',
      totalQuestions: json['total_questions'] as int? ??
          questionList.length,
      status: json['status'] as String? ?? 'completed',
      createdAt: DateTime.parse(
        (json['completed_at'] ?? json['created_at']).toString(),
      ),
      questions: questionList
          .map(
            (item) => InterviewQuestionResult.fromJson(
          item as Map<String, dynamic>,
        ),
      )
          .toList(),
    );
  }
}

class InterviewQuestionResult {
  final int questionNumber;
  final String question;
  final String answer;
  final int score;
  final String feedback;

  const InterviewQuestionResult({
    required this.questionNumber,
    required this.question,
    required this.answer,
    required this.score,
    required this.feedback,
  });

  factory InterviewQuestionResult.fromJson(
      Map<String, dynamic> json,
      ) {
    return InterviewQuestionResult(
      questionNumber: json['question_number'] as int,
      question: json['question'] as String,
      answer: json['answer'] as String? ?? '',
      score: (json['score'] as num?)?.toInt() ?? 0,
      feedback: json['feedback'] as String? ?? '',
    );
  }
}
