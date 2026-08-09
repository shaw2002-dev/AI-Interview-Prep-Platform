from app.database.mongodb import db

from app.schemas.progress_schema import (
    ProgressResponse,
    TopicPerformance
)

class ProgressService:
    
    @staticmethod
    async def get_progress(
        current_user: dict
    ) -> ProgressResponse:
        
        interviews = await db.interviews.find(
            {
                "user_email": current_user["email"],
                "status": "completed"
            }
        ).to_list(
            length = None 
        )
        
        topic_scores = {}
        
        for interview in interviews:
            
            for question in interview.get(
                "questions",
                []
            ):
                
                score = question.get("score")
                topic = question.get("topic")
                
                if score is None or not topic:
                    continue
                
                if topic not in topic_scores:
                    topic_scores[topic] = []
                    
                topic_scores[topic].append(score)
                
        topic_performance = []
        
        for topic, scores in topic_scores.items():
            
            average = sum(scores) / len(scores)
            
            topic_performance.append(
                TopicPerformance(
                    topic = topic,
                    questions_answered = len(scores),
                    average_score = round(average*10, 2) 
                )
            )
            
            strongest = max(
                topic_performance,
                key = lambda item: item.average_score,
                default = None
            )
            
            weakest = min(
                topic_performance,
                key = lambda item: item.average_score,
                default = None
            )
            
            all_scores = [
                score
                for scores in topic_scores.values()
                for score in scores
            ]
            
            overall_average = (
                (sum(all_scores) / len(all_scores)) * 10
                if all_scores
                else 0
            )
            
            return ProgressResponse(
                overall_average = round(overall_average,2),
                strongest_topic = (
                    strongest.topic
                    if strongest
                    else None
                ),
                weakest_topic = (
                    weakest.topic
                    if weakest
                    else None
                ),
                topics = topic_performance
            )