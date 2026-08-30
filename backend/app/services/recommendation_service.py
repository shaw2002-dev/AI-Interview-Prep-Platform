from app.services.progress_service import ProgressService

from app.schemas.recommendation_schema import (
    Recommendation,
    RecommendationResponse
)

WEAK_SCORE_THRESHOLD = 70
MIN_QUESTIONS_FOR_RECOMMENDATION = 3

class RecommendationService:

# RECOMMENDATIONS FOR WEAK TOPICS
    @staticmethod
    async def get_recommendations(
        current_user: dict
    ) -> RecommendationResponse:
        
        progress = await ProgressService.get_progress(current_user)

        if progress is None:
         return RecommendationResponse(
            recommendations=[]
        )

        recommendations = []
        
        for topic in progress.topics:
            if (
                topic.average_score < WEAK_SCORE_THRESHOLD
                and topic.questions_answered >= MIN_QUESTIONS_FOR_RECOMMENDATION
            ):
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
                        topic = topic.topic,
                        score = topic.average_score,
                        priority = priority,
                        message = message
                    )
                ) 
            
        recommendations.sort(
            key = lambda item: item.score
        ) 
        
        recommendations = recommendations[:3]
        
        return RecommendationResponse(
            recommendations = recommendations
        )