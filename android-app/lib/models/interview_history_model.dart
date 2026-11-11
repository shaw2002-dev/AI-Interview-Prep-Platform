class InterviewHistoryItem {
  final String id;
  final String jobRole;
  final String difficulty;
  final int totalQuestions;
  final String status;
  final DateTime createdAt;

  const InterviewHistoryItem({
    required this.id,
    required this.jobRole,
    required this.difficulty,
    required this.totalQuestions,
    required this.status,
    required this.createdAt,
  });

  factory InterviewHistoryItem.fromJson(
      Map<String, dynamic> json,
      ) {
    return InterviewHistoryItem(
      id: json['id'] as String,
      jobRole: json['job_role'] as String,
      difficulty: json['difficulty'] as String,
      totalQuestions: json['total_questions'] as int? ?? 0,
      status: json['status'] as String,
      createdAt: DateTime.parse(
        json['created_at'] as String,
      ),
    );
  }
}