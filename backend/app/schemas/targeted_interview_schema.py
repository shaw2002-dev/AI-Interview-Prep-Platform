from pydantic import BaseModel, Field

class TargetedInterviewRequest(BaseModel):
    topic: str = Field(
        ..., min_length = 2, max_length = 100
    )
    
    difficulty: str = Field(
        ..., min_length = 3, max_length = 20
    )
    
    total_questions: int = Field(
        ..., ge = 1, le = 50
    )
    
class TargetedInterviewResponse(BaseModel):
    interview_id: str
    topic: str
    difficulty: str
    total_questions: int
    status: str