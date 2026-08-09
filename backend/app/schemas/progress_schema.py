from pydantic import BaseModel

class TopicPerformance(BaseModel):
    topic: str
    questions_answered: int
    average_score: float
    
class ProgressResponse(BaseModel):
    overall_average: float
    strongest_topic: str | None
    weakest_topic: str | None
    topics: list[TopicPerformance]