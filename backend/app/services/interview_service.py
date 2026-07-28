from datetime import datetime, timezone

from app.database.mongodb import db
from app.schemas.interview_schema import (
    CreateInterviewRequest,
    InterviewResponse
)

class InterviewService:
    
    @staticmethod
    async def create_interview(
        interview: CreateInterviewRequest,
        current_user: dict
    ) -> InterviewResponse:
       # creating interview document 
        new_interview = {
            "user_email": current_user["email"],
            "job_role": interview.job_role,
            "difficulty": interview.difficulty,
            "total_questions": interview.total_questions,
            "status": "created",
            "created_at": datetime.now(timezone.utc)
        }
        
        result = await db.interviews.insert_one(
            new_interview
        )
# this will return our response schema, not the raw MongoDB document.   
        return InterviewResponse(
            id = str(result.inserted_id),
            job_role = new_interview["job_role"],
            difficulty = new_interview["difficulty"],
            total_questions = new_interview["total_questions"],
            status = new_interview["status"],
            created_at = new_interview["created_at"]
        )