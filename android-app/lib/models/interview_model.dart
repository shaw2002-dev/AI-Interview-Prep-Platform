class InterviewModel {
  final String id;
  final String jobRole;
  final String difficulty;
  final int totalQuestions;
  final String status;
  final DateTime createdAt;

  const InterviewModel({
    required this.id,
    required this.jobRole,
    required this.difficulty,
    required this.totalQuestions,
    required this.status,
    required this.createdAt,
  });

  factory InterviewModel.fromJson(
      Map<String, dynamic> json,
      ) {
    return InterviewModel(
      id: json['id'] as String,
      jobRole: json['job_role'] as String,
      difficulty: json['difficulty'] as String,
      totalQuestions:
      json['total_questions'] as int,
      status: json['status'] as String,
      createdAt: DateTime.parse(
        json['created_at'] as String,
      ),
    );
  }
}

class InterviewQuestion {
  final int questionNumber;
  final String question;
  final String topic;

  const InterviewQuestion({
    required this.questionNumber,
    required this.question,
    required this.topic,
  });

  factory InterviewQuestion.fromJson(
      Map<String, dynamic> json,
      ) {
    return InterviewQuestion(
      questionNumber:
      json['question_number'] as int,
      question: json['question'] as String,
      topic: json['topic'] as String,
    );
  }
}

class AnswerEvaluation {
  final int questionNumber;
  final int score;
  final String feedback;

  const AnswerEvaluation({
    required this.questionNumber,
    required this.score,
    required this.feedback,
  });

  factory AnswerEvaluation.fromJson(
      Map<String, dynamic> json,
      ) {
    return AnswerEvaluation(
      questionNumber:
      json['question_number'] as int,
      score: json['score'] as int,
      feedback: json['feedback'] as String,
    );
  }
}

class CompleteInterviewResult {
  final String interviewId;
  final int totalScore;
  final int maxScore;
  final double percentage;
  final String overallFeedback;

  const CompleteInterviewResult({
    required this.interviewId,
    required this.totalScore,
    required this.maxScore,
    required this.percentage,
    required this.overallFeedback,
  });

  factory CompleteInterviewResult.fromJson(
      Map<String, dynamic> json,
      ) {
    return CompleteInterviewResult(
      interviewId:
      json['interview_id'] as String,
      totalScore:
      json['total_score'] as int,
      maxScore:
      json['max_score'] as int,
      percentage:
      (json['percentage'] as num).toDouble(),
      overallFeedback:
      json['overall_feedback'] as String,
    );
  }
}