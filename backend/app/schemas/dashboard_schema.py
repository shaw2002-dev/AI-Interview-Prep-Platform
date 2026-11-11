from pydantic import BaseModel
from datetime import datetime

class RecentInterview(BaseModel):
    id: str
    job_role: str
    difficulty: str
    status: str
    percentage: float | None = None
    created_at: datetime
    
class PerformancePoint(BaseModel):
    interview_id: str
    score: float
    completed_at: datetime
    
class DashboardResponse(BaseModel):
    total_interviews: int
    completed_interviews: int
    average_score: float
    best_score: float
    total_questions_answered: int
    resume_based_interviews: int
    targeted_interviews: int
    recent_interviews: list[RecentInterview]
    performance_trend: list[PerformancePoint]
