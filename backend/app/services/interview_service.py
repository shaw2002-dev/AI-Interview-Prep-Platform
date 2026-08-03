from datetime import datetime, timezone
from fastapi import HTTPException, status
from bson import ObjectId

from app.database.mongodb import db
from app.clients.ml_client import MLClient
from app.schemas.interview_schema import (
    CreateInterviewRequest,
    InterviewResponse,
    InterviewHistoryResponse,
    InterviewDetailResponse,
    MessageResponse,
    GenerateQuestionsResponse,
    InterviewQuestion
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
   
# This function is for checking if the interview exists and if the current user is the owner of the interview. 
# It raises appropriate HTTP exceptions if the interview ID is invalid, the interview is not found, or the user does not have permission to access the interview.     
    @staticmethod
    async def _get_owned_interview(
        interview_id: str,
        current_user: dict,
    ):

        if not ObjectId.is_valid(interview_id):
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Invalid interview ID.",
            )

        interview = await db.interviews.find_one(
            {
                "_id": ObjectId(interview_id)
            }
        )

        if interview is None:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Interview not found.",
            )

        if interview["user_email"] != current_user["email"]:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="You do not have permission to access this interview.",
            )

        return interview
     
# FETCH INTERVIEW HISTORY   
    @staticmethod
    async def get_interview_history(
        current_user: dict
    ) -> list[InterviewHistoryResponse]:
        
        cursor = db.interviews.find(
            {
                "user_email": current_user["email"] # to ensure users can only access their own interviews.
            }
        ).sort(
            "created_at",-1 # it will sorts the results in descending order by which the newest interviews appear first.
        )
        
        interviews = await cursor.to_list(
            length = None
        )
        
        return [
            InterviewHistoryResponse(
                id = str(interview["_id"]),
                job_role = interview["job_role"],
                difficulty = interview["difficulty"],
                status = interview["status"],
                created_at = interview["created_at"]
            )
            for interview in interviews
        ]

# GETTING INTERVIEW DETAILS      
    @staticmethod
    async def get_interview_by_id(
        interview_id: str,
        current_user: dict
    ) -> InterviewDetailResponse:
        
        interview = await InterviewService._get_owned_interview(
            interview_id,
            current_user
        )
            
        return InterviewDetailResponse(
            id = str(interview["_id"]),
            job_role = interview["job_role"],
            difficulty = interview["difficulty"],
            total_questions = interview["total_questions"],
            status = interview["status"],
            created_at = interview["created_at"]
        )
    
# DELETE INTERVIEWS
    @staticmethod
    async def delete_interview(
        interview_id: str,
        current_user: dict
    ) -> MessageResponse:
        
        interview = await InterviewService._get_owned_interview(
            interview_id,
            current_user
        )
            
        await db.interviews.delete_one(
            {
                "_id": ObjectId(interview_id)
            }
        )
        
        return MessageResponse(
            message = "Interview deleted successfully."
        )
        
# GENERATE INTERVIEW QUESTIONS   
    @staticmethod
    async def generate_questions(
        interview_id: str,
        current_user: dict
    ) -> GenerateQuestionsResponse:
        
        interview = await InterviewService._get_owned_interview(
            interview_id,
            current_user
        )
        
        ml_response = await MLClient.generate_questions(
            job_role = interview["job_role"],
            difficulty = interview["difficulty"],
            total_questions = interview["total_questions"]
        )
        
        await db.interviews.update_one(
            {
                "_id": interview["_id"]
            },
            {
                "$set": {
                    "status": "in_progress",
                    "questions": ml_response["questions"]
                }
            }
        )
        
        questions = [
            InterviewQuestion(
                question_number = q["question_number"],
                question = q["question"]
            )
            for q in ml_response["questions"]
        ]
        
        return GenerateQuestionsResponse(
            interview_id = interview_id,
            questions = questions
        )