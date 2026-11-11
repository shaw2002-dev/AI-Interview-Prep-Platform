
from app.services.progress_service import ProgressService

from app.schemas.recommendation_schema import (
    Recommendation,
    RecommendationResponse
)

WEAK_SCORE_THRESHOLD = 70


class RecommendationService:

    @staticmethod
    async def get_recommendations(
        current_user: dict
    ) -> RecommendationResponse:

        # Fetch all topic performance data from ProgressService
        progress = await ProgressService.get_progress(current_user)

        if progress is None:
            return RecommendationResponse(
                recommendations=[]
            )

        recommendations = []

        # Include every topic below 70%
        for topic in progress.topics:

            if topic.average_score < WEAK_SCORE_THRESHOLD:

                if topic.average_score < 60:
                    priority = "high"
                else:
                    priority = "medium"

                message = (
                    f"Practice more {topic.topic} questions "
                    f"to improve your performance."
                )

                recommendations.append(
                    Recommendation(
                        topic=topic.topic,
                        score=topic.average_score,
                        priority=priority,
                        message=message
                    )
                )

        # Show weakest topics first
        recommendations.sort(
            key=lambda item: item.score
        )

        return RecommendationResponse(
            recommendations=recommendations
        )
