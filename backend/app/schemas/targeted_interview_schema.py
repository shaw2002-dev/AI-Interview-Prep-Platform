from pydantic import BaseModel, Field
from typing import List


class TargetedInterviewRequest(BaseModel):
    difficulty: str = Field(
        ...,
        pattern="^(Easy|Medium|Hard)$"
    )
    total_questions: int = Field(
        ...,
        ge=1,
        le=50
    )


class TargetedInterviewResponse(BaseModel):
    interview_id: str
    topics: List[str]
    difficulty: str
    total_questions: int
    status: str