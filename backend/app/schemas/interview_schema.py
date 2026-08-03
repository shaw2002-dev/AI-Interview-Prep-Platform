from datetime import datetime
from pydantic import BaseModel, Field
from typing import List

class CreateInterviewRequest(BaseModel):
    job_role: str = Field(..., min_length=2, max_length=100)
    
    difficulty: str = Field(...,pattern="^(Easy|Medium|Hard)$")
    
    total_questions: int = Field(..., ge=1, le=20)
    
# this class is used to define the structure of the response that will be sent back to the client when an interview is created.
# It includes fields for the interview ID, job role, difficulty level, total number of questions, status, and creation timestamp.
class InterviewResponse(BaseModel):
    id: str
    job_role: str
    difficulty: str
    total_questions: int
    status: str
    created_at: datetime
    
class InterviewHistoryResponse(BaseModel):
    id: str
    job_role: str
    difficulty: str
    status: str
    created_at: datetime
    
class InterviewDetailResponse(BaseModel):
    id: str
    job_role: str
    difficulty: str
    total_questions: int
    status: str
    created_at: datetime
    
class MessageResponse(BaseModel):
    message: str
    
# Using this instead of dict because it provides better validation and serialization capabilities.
class InterviewQuestion(BaseModel):
    question_number: int
    question: str
    
class GenerateQuestionsResponse(BaseModel):
    interview_id: str
    questions: list[InterviewQuestion] # Using List because an interview can have multiple questions.