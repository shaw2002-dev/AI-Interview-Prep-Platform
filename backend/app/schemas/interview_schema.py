from datetime import datetime
from pydantic import BaseModel, Field
from typing import List

class CreateInterviewRequest(BaseModel):
    job_role: str | None = Field(
        default=None,
        min_length=2,
        max_length=100
    )

    difficulty: str = Field(
        ...,
        pattern="^(Easy|Medium|Hard)$"
    )

    total_questions: int = Field(
        ...,
        ge=1,
        le=20
    )
    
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
    total_questions: int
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
    topic: str
    
class GenerateQuestionsResponse(BaseModel):
    interview_id: str
    questions: list[InterviewQuestion] # Using List because an interview can have multiple questions.
    
class SubmitAnswerRequest(BaseModel):
    question_number: int = Field(..., ge=1) # Using Field to enforce that the question number must be greater than or equal to 1.
    answer: str = Field(..., min_length=5, max_length=5000)
    
class AnswerEvaluationResponse(BaseModel):
    question_number: int
    score: int
    feedback: str
    
class CompleteInterviewResponse(BaseModel):
    interview_id: str
    total_score: int
    max_score: int
    percentage: float
    overall_feedback: str
    
# This class is used to define the structure of the response that will be sent back to the client when an interview report is generated.
class QuestionReport(BaseModel):
    question_number: int
    question: str
    topic: str
    answer: str
    score: int
    feedback: str
    
class InterviewReportResponse(BaseModel):
    interview_id: str
    job_role: str
    difficulty: str
    total_questions: int
    total_score: int
    max_score: int
    percentage: float
    overall_feedback: str
    completed_at: datetime
    questions: List[QuestionReport] # Using List because an interview report can have multiple questions.