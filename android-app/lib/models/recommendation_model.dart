class RecommendationModel {
  final String topic;
  final double score;
  final String priority;
  final String message;

  RecommendationModel({
    required this.topic,
    required this.score,
    required this.priority,
    required this.message,
  });

  factory RecommendationModel.fromJson(
      Map<String, dynamic> json,
      ) {
    return RecommendationModel(
      topic: json['topic'] as String,
      score: (json['score'] as num).toDouble(),
      priority: json['priority'] as String,
      message: json['message'] as String,
    );
  }
}

class RecommendationResponse {
  final List<RecommendationModel> recommendations;

  RecommendationResponse({
    required this.recommendations,
  });

  factory RecommendationResponse.fromJson(
      Map<String, dynamic> json,
      ) {
    final recommendations =
    (json['recommendations'] as List)
        .map(
          (item) =>
          RecommendationModel.fromJson(
            item as Map<String, dynamic>,
          ),
    )
        .toList();

    return RecommendationResponse(
      recommendations: recommendations,
    );
  }
}