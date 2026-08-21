class InterviewAnalytics {
  final double overallAverage;
  final String? strongestTopic;
  final String? weakestTopic;
  final List<TopicPerformance> topics;

  const InterviewAnalytics({
    required this.overallAverage,
    required this.strongestTopic,
    required this.weakestTopic,
    required this.topics,
  });

  factory InterviewAnalytics.fromJson(
      Map<String, dynamic> json,
      ) {
    final topicList =
        json['topics'] as List? ?? [];

    return InterviewAnalytics(
      overallAverage:
      (json['overall_average'] as num?)
          ?.toDouble() ??
          0,

      strongestTopic:
      json['strongest_topic'] as String?,

      weakestTopic:
      json['weakest_topic'] as String?,

      topics: topicList
          .map(
            (item) =>
            TopicPerformance.fromJson(
              item as Map<String, dynamic>,
            ),
      )
          .toList(),
    );
  }

  factory InterviewAnalytics.empty() {
    return const InterviewAnalytics(
      overallAverage: 0,
      strongestTopic: null,
      weakestTopic: null,
      topics: [],
    );
  }
}

class TopicPerformance {
  final String topic;
  final int questionsAnswered;
  final double averageScore;

  const TopicPerformance({
    required this.topic,
    required this.questionsAnswered,
    required this.averageScore,
  });

  factory TopicPerformance.fromJson(
      Map<String, dynamic> json,
      ) {
    return TopicPerformance(
      topic:
      json['topic'] as String,

      questionsAnswered:
      json['questions_answered'] as int,

      averageScore:
      (json['average_score'] as num)
          .toDouble(),
    );
  }
}