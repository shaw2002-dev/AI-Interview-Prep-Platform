class RecentInterview {
  final String id;
  final String jobRole;
  final String difficulty;
  final String status;
  final double? percentage;
  final DateTime createdAt;

  const RecentInterview({
    required this.id,
    required this.jobRole,
    required this.difficulty,
    required this.status,
    required this.percentage,
    required this.createdAt,
  });

  factory RecentInterview.fromJson(Map<String, dynamic> json) {
    return RecentInterview(
      id: json['id'] as String,
      jobRole: json['job_role'] as String,
      difficulty: json['difficulty'] as String,
      status: json['status'] as String,
      percentage: json['percentage'] != null
          ? (json['percentage'] as num).toDouble()
          : null,
      createdAt: DateTime.parse(
        json['created_at'] as String,
      ),
    );
  }
}

class PerformancePoint {
  final String interviewId;
  final double score;
  final DateTime completedAt;

  const PerformancePoint({
    required this.interviewId,
    required this.score,
    required this.completedAt,
  });

  factory PerformancePoint.fromJson(
      Map<String, dynamic> json,
      ) {
    return PerformancePoint(
      interviewId: json['interview_id'] as String,
      score: (json['score'] as num).toDouble(),
      completedAt: DateTime.parse(
        json['completed_at'] as String,
      ),
    );
  }
}

class DashboardModel {
  final int totalInterviews;
  final int completedInterviews;
  final double averageScore;
  final double bestScore;
  final int totalQuestionsAnswered;
  final int resumeBasedInterviews;
  final int targetedInterviews;

  final List<RecentInterview> recentInterviews;
  final List<PerformancePoint> performanceTrend;

  const DashboardModel({
    required this.totalInterviews,
    required this.completedInterviews,
    required this.averageScore,
    required this.bestScore,
    required this.totalQuestionsAnswered,
    required this.resumeBasedInterviews,
    required this.recentInterviews,
    required this.performanceTrend,
    required this.targetedInterviews,
  });

  factory DashboardModel.fromJson(
      Map<String, dynamic> json,
      ) {
    return DashboardModel(
      totalInterviews: json['total_interviews'] as int,
      completedInterviews:
      json['completed_interviews'] as int,
      averageScore:
      (json['average_score'] as num).toDouble(),
      bestScore:
      (json['best_score'] as num).toDouble(),
      totalQuestionsAnswered:
      json['total_questions_answered'] as int,
      resumeBasedInterviews:
      json['resume_based_interviews'] as int,
      targetedInterviews: json['targeted_interviews'] as int,
      recentInterviews:
      (json['recent_interviews'] as List)
          .map(
            (item) => RecentInterview.fromJson(
          item as Map<String, dynamic>,
        ),
      )
          .toList(),
      performanceTrend:
      (json['performance_trend'] as List)
          .map(
            (item) => PerformancePoint.fromJson(
          item as Map<String, dynamic>,
        ),
      )
          .toList(),
    );
  }
}