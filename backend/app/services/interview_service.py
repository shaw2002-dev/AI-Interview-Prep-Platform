from datetime import datetime, timezone
from fastapi import HTTPException, status
from bson import ObjectId

from app.database.mongodb import db
from app.clients.ml_client import MLClient
from app.schemas.interview_schema import (
    AnswerEvaluationResponse,
    CompleteInterviewResponse,
    CreateInterviewRequest,
    InterviewReportResponse,
    InterviewResponse,
    InterviewHistoryResponse,
    InterviewDetailResponse,
    MessageResponse,
    GenerateQuestionsResponse,
    InterviewQuestion,
    SubmitAnswerRequest,
    QuestionReport
)

from app.schemas.targeted_interview_schema import(
    TargetedInterviewRequest,
    TargetedInterviewResponse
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
                question = q["question"],
                topic = q["topic"]
            )
            for q in ml_response["questions"]
        ]
        
        return GenerateQuestionsResponse(
            interview_id = interview_id,
            questions = questions
        )
    
# SUBMIT ANSWERS    
    @staticmethod
    async def submit_answer(
        interview_id: str,
        request: SubmitAnswerRequest,
        current_user: dict
    ) -> AnswerEvaluationResponse:
        
        interview = await InterviewService._get_owned_interview(
            interview_id,
            current_user
        )
        
        selected_question = None
        
        for question in interview["questions"]:
            
            if(
                question["question_number"] == request.question_number
            ):
                selected_question = question
                break
            
        if selected_question is None:
            raise HTTPException(
                status_code  = 404,
                detail = "Question not found."
            )
            
        # Handle unanswered question
        if not request.answer or not request.answer.strip():
            selected_question["answer"] = ""
            selected_question["score"] = 0
            selected_question["feedback"] = "No answer provided."
            
            await db.interviews.update_one(
                {
                    "_id": interview["_id"]
                },
                {
                    "$set": {
                        "questions": interview["questions"]
                    }
                }
            )
            
            return AnswerEvaluationResponse(
                question_number=request.question_number,
                score=0,
                feedback="No answer provided."
            )
                
        evaluation = await MLClient.evaluate_answer(
            job_role = interview["job_role"],
            difficulty = interview["difficulty"],
            question = selected_question["question"],
            answer = request.answer
        )
            
        selected_question["answer"] = request.answer
        selected_question["score"] = evaluation["score"]
        selected_question["feedback"] = evaluation["feedback"]
            
        await db.interviews.update_one(
            {
                "_id": interview["_id"]
            },
            {
                "$set": {
                    "questions": interview["questions"]
                }
            }
        )
            
        return AnswerEvaluationResponse(
            question_number = request.question_number,
            score = evaluation["score"],
            feedback = evaluation["feedback"]
        )
     
# COMPLETE INTERVIEW   
    @staticmethod
    async def complete_interview(
        interview_id: str,
        current_user: dict
    ) -> CompleteInterviewResponse:
        
        interview = await InterviewService._get_owned_interview(
            interview_id,
            current_user 
        )
        
        for question in interview["questions"]:
            
            if "score" not in question:
                raise HTTPException(
                    status_code = 400,
                    detail = "Interview is not finished yet."
                )
                
        total_score = sum(
            question["score"]
            for question in interview["questions"]
        )
        
        max_score = len(
            interview["questions"]
        ) * 10
        
        percentage = round(
            (total_score/ max_score) * 100, 2
        )
        
        feedback = await MLClient.generate_final_feedback(
            job_role = interview["job_role"],
            questions = interview["questions"]
        )
        
        await db.interviews.update_one(
            {
                "_id": interview["_id"]
            },
            {
                "$set": {
                    "status": "completed",
                    "total_score": total_score,
                    "max_score": max_score,
                    "percentage": percentage,
                    "overall_feedback": feedback["overall_feedback"],
                    "completed_at": datetime.now(timezone.utc)
                }
            }
        )
# This function returns a CompleteInterviewResponse object that includes the interview ID, total score, maximum score, percentage, and overall feedback. 
# This response is sent back to the client when the interview is completed.
        return CompleteInterviewResponse(
            interview_id = interview_id,
            total_score = total_score,
            max_score = max_score,
            percentage = percentage,
            overall_feedback = feedback["overall_feedback"]
        )
      
# GET INTERVIEW REPORT  
    @staticmethod
    async def get_report(
        interview_id: str,
        current_user: dict
    ) -> InterviewReportResponse:
        
        interview = await InterviewService._get_owned_interview(
            interview_id,
            current_user
        )
        
        if interview["status"] != "completed":
            raise HTTPException(
                status_code = 400,
                detail = "Interview is not completed yet."
            )
            
        question_reports = [
            QuestionReport(
                question_number = q["question_number"],
                question = q["question"],
                topic = q["topic"],
                answer = q["answer"],
                score = q["score"],
                feedback = q["feedback"]
            )
            for q in interview["questions"]
        ]
        
        return InterviewReportResponse(
            interview_id = str(interview["_id"]),
            job_role = interview["job_role"],
            difficulty = interview["difficulty"],
            total_questions = interview["total_questions"],
            total_score = interview["total_score"],
            max_score = interview["max_score"],
            percentage = interview["percentage"],
            overall_feedback = interview["overall_feedback"],
            completed_at = interview["completed_at"],
            questions = question_reports
        )
     
# GENERATE RESUME BASED QUESTIONS   
    @staticmethod
    async def generate_resume_questions(
        interview_id: str,
        current_user: dict
    ) -> GenerateQuestionsResponse:
        
        interview = await InterviewService._get_owned_interview(
            interview_id,
            current_user
        )
        
        resume = await db.resumes.find_one(
            {
                "user_email": current_user["email"]
            }
        )
        
        if resume is None:
            raise HTTPException(
                status_code = 404,
                detail = "No resume found. Please upload a resume first."
            )
            
        if not resume.get("skills"):
            raise HTTPException(
                status_code = 404,
                detail = "Resume has not been parsed yet."
            )
            
        resume_data = {
            "name": resume.get("name", ""),
            "skills": resume.get("skills", []),
            "projects": resume.get("projects", []),
            "experience": resume.get("experience", []),
            "education": resume.get("education", [])
        }
        
        ml_response = await MLClient.generate_resume_questions(
            job_role = interview["job_role"],
            difficulty = interview["difficulty"],
            total_questions = interview["total_questions"],
            resume_data = resume_data
        )
        
        if "questions" not in ml_response:
            raise HTTPException(
                status_code = 502,
                detail = "Invalid response from ML service."
            )
            
        await db.interviews.update_one(
            {
                "_id": interview["_id"]
            },
            {
                "$set": {
                    "status": "in_progress",
                    "questions": ml_response["questions"],
                    "interview_type": "resume_based"
                }
            }
        )
        
        questions = [
            InterviewQuestion(
                question_number = q["question_number"],
                question = q["question"],
                topic = q["topic"]
            )
            for q in ml_response["questions"]
        ]
        
        return GenerateQuestionsResponse(
            interview_id = interview_id,
            questions = questions
        )
     
# GENERATE WEAK TOPIC BASED QUESTIONS   
    @staticmethod
    async def create_targeted_interview(
        request: TargetedInterviewRequest,
        current_user: dict
    ) -> TargetedInterviewResponse:
        
        interview_data = {
            "user_email": current_user["email"],
            "job_role": None,
            "topic": request.topic,
            "difficulty": request.difficulty,
            "total_questions": request.total_questions,
            "status": "created",
            "interview_type": "targeted",
            "questions": [],
            "created_at": datetime.now(timezone.utc)
        }
        
        result = await db.interviews.insert_one(
            interview_data
        )
        
        interview_id = str(
            result.inserted_id
        )
        
        return TargetedInterviewResponse(
            interview_id = interview_id,
            topic = request.topic,
            difficulty = request.difficulty,
            total_questions = request.total_questions,
            status = "created"
        )
        
    @staticmethod
    async def generate_targeted_questions(
        interview_id: str,
        current_user: dict
    ) -> GenerateQuestionsResponse:
        
        interview = await InterviewService._get_owned_interview(
            interview_id,
            current_user
        )
        
        ml_response = await MLClient.generate_targeted_questions(
            topic = interview["topic"],
            difficulty = interview["difficulty"],
            total_questions = interview["total_questions"]
        )
        
        if "questions" not in ml_response:
            raise HTTPException(
                status_code = 502,
                detail = "Invalid response from ML service."
            )
            
        await db.interviews.update_one(
            {
                "_id": interview["_id"]
            },
            {
                "$set": {
                    "questions": ml_response["questions"],
                    "status": "in_progress"
                }
            }
        )
        
        questions = [
            InterviewQuestion(
                question_number = q["question_number"],
                question = q["question"],
                topic = q["topic"]
            )
            for q in ml_response["questions"]
        ]
        
        return GenerateQuestionsResponse(
            interview_id = interview_id,
            questions = questions
        )