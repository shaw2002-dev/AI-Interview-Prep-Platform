from pydantic import BaseModel

class Recommendation(BaseModel):
    topic: str
    score: float
    priority: str
    message: str

# This allows multiple recommendations.
class RecommendationResponse(BaseModel):
    recommendations: list[Recommendation]