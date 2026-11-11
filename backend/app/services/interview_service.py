from datetime import datetime, timezone, timedelta
from os import error
from fastapi import HTTPException, status
from bson import ObjectId

from app.database.mongodb import db
from app.question_bank.questions import (
    get_questions,
    get_resume_questions,
    get_targeted_questions
)
from app.services.evaluation_service import EvaluationService
from app.services.gemini_service import GeminiService
from app.services.recommendation_service import RecommendationService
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
        started_at = datetime.now(timezone.utc)
        expires_at = started_at + timedelta(minutes=60)
        
        new_interview = {
            "user_email": current_user["email"],
            "job_role": interview.job_role or "Resume-Based",
            "difficulty": interview.difficulty,
            "total_questions": interview.total_questions,
            "status": "created",
            "started_at": started_at,
            "expires_at": expires_at,
            "created_at": started_at
        }
        
        result = await db.interviews.insert_one(new_interview)
        
        return InterviewResponse(
            id=str(result.inserted_id),
            job_role=new_interview["job_role"],
            difficulty=new_interview["difficulty"],
            total_questions=new_interview["total_questions"],
            status=new_interview["status"],
            created_at=new_interview["created_at"]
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
            
    # Check whether the interview session has expires
        if (
            interview.get("status") not in ["completed", "expired"]
            and interview.get("expires_at") is not None
        ):
            now = datetime.now(timezone.utc)
            expires_at = interview["expires_at"]
            
    # Handle timezone-naive MongoDB datetime values
            if expires_at.tzinfo is None:
                expires_at = expires_at.replace(tzinfo=timezone.utc)
                
            if now >= expires_at:
                await db.interviews.update_one(
                    {"_id": interview["_id"]},
                    {
                        "$set": {
                            "status": "expired",
                            "expired_at": now
                        }
                    }
                )
                
                raise HTTPException(
                    status_code=status.HTTP_410_GONE,
                    detail="This interview session has expired. Please start a new interview."
                )
                
        return interview
    
# FETCH ACTIVE INTERVIEW FOR RESUMING
    @staticmethod
    async def get_active_interview(
        current_user: dict
    ):
        now = datetime.now(timezone.utc)
        
    # Mark unfinished interviews as expired when their time limit has passed.
        await db.interviews.update_many(
            {
                "user_email": current_user["email"],
                "status": {"$in": ["created", "in_progress"]},
                "expires_at": {"$lte": now}
            },
            {
                "$set": {
                    "status": "expired",
                    "expired_at": now
                }
            }
        )
        
    # Find the latest unfinished interview that has not expired.
        interview = await db.interviews.find_one(
            {
                "user_email": current_user["email"],
                "status": {"$in": ["created", "in_progress"]},
                "expires_at": {"$gt": now}
            },
            sort=[("created_at", -1)]
        )

        if interview is None:
            return None

        questions = interview.get("questions", [])

        # Find the first question that has not been answered.
        current_question_number = 1

        for question in questions:
            if not question.get("answer"):
                current_question_number = question["question_number"]
                break
        else:
            if questions:
                current_question_number = questions[-1]["question_number"]

        return {
            "interview_id": str(interview["_id"]),
            "job_role": interview.get("job_role"),
            "topic": interview.get("topic"),
            "difficulty": interview["difficulty"],
            "total_questions": interview["total_questions"],
            "status": interview["status"],
            "interview_type": interview.get("interview_type", "normal"),
            "started_at": interview["started_at"].isoformat(),
            "expires_at": interview["expires_at"].isoformat(),
            "current_question_number": current_question_number,
            "questions": questions
        }
     
# FETCH INTERVIEW HISTORY   
    @staticmethod
    async def get_interview_history(
        current_user: dict
    ) -> list[InterviewHistoryResponse]:
        
        cursor = db.interviews.find(
            {
                "user_email": current_user["email"],
                "status": {
                    "$in": ["in_progress", "completed", "expired"]
                }
            }
        ).sort(
            "created_at", -1
        )
        
        interviews = await cursor.to_list(
            length = None
        )
        
        
        return [
            InterviewHistoryResponse(
                id=str(interview["_id"]),
                job_role=(
                    interview.get("job_role")
                    or {
                        "resume_based": "Resume-Based Interview",
                        "targeted": "Targeted Interview"
                    }.get(interview.get("interview_type"), "Technical Interview")
                ),
                difficulty=interview.get("difficulty") or "Medium",
                total_questions=interview.get("total_questions", 0),
                status=interview.get("status", "created"),
                created_at=interview["created_at"]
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
        
        # Verify interview ownership and session expiry.
        interview = await InterviewService._get_owned_interview(
            interview_id,
            current_user
        )
        
        existing_questions = interview.get("questions", [])

        if existing_questions:
            return GenerateQuestionsResponse(
                interview_id=interview_id,
                questions=[
                    InterviewQuestion(
                        question_number=q["question_number"],
                        question=q["question"],
                        topic=q["topic"]
                    )
                    for q in existing_questions
                ]
            )
        
        try:
            # Generate questions using Gemini.
            questions = await GeminiService.generate_questions(
                job_role=interview["job_role"],
                difficulty=interview["difficulty"],
                total_questions=interview["total_questions"]
            )
            
        except Exception as error:
            
            # Delete the failed interview if no questions were generated.
            await db.interviews.delete_one(
                {
                    "_id": interview["_id"],
                    "user_email": current_user["email"],
                    "questions": {"$in": [[], None]}
                }
            )
            
            error_message = str(error)

            if "GEMINI_QUOTA_EXCEEDED" in error_message:
                raise HTTPException(
                    status_code=status.HTTP_429_TOO_MANY_REQUESTS,
                    detail=(
                        "Gemini API daily usage limit reached. "
                        "Please try again later."
                    )
                )

            raise HTTPException(
                status_code=status.HTTP_502_BAD_GATEWAY,
                detail="Unable to generate interview questions. Please try again."
            )
            
    # Save generated questions in MongoDB.
        await db.interviews.update_one(
            {"_id": interview["_id"]},
            {
                "$set": {
                    "status": "in_progress",
                    "questions": questions
                }
            }
        )
        
    # Prepare the existing API response.
        response_questions = [
            InterviewQuestion(
                question_number=q["question_number"],
                question=q["question"],
                topic=q["topic"]
            )
            for q in questions
        ]
        
        return GenerateQuestionsResponse(
            interview_id=interview_id,
            questions=response_questions
        )

    
# SUBMIT ANSWERS    
    
    
    @staticmethod
    async def submit_answer(
        interview_id: str,
        request: SubmitAnswerRequest,
        current_user: dict
    ) -> AnswerEvaluationResponse:

        # Verify interview ownership and session expiry.
        interview = await InterviewService._get_owned_interview(
            interview_id,
            current_user
        )

        selected_question = None

        for question in interview.get("questions", []):
            if question["question_number"] == request.question_number:
                selected_question = question
                break

        if selected_question is None:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Question not found."
            )

        # Handle unanswered questions without calling Gemini.
        if not request.answer or not request.answer.strip():
            selected_question["answer"] = ""
            selected_question["score"] = 0
            selected_question["feedback"] = "No answer provided."

            await db.interviews.update_one(
                {"_id": interview["_id"]},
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

        # Evaluate the answer using Gemini.
        try:
            evaluation = await GeminiService.evaluate_answer(
                question=selected_question["question"],
                answer=request.answer,
                expected_keywords=selected_question.get(
                    "expected_keywords", []
                ),
                job_role=interview.get("job_role") or "Technical Interview"
            )

        except Exception as error:
            raise HTTPException(
                status_code=status.HTTP_502_BAD_GATEWAY,
                detail=f"Unable to evaluate answer: {str(error)}"
            )

        # Save the answer, score and AI feedback in MongoDB.
        selected_question["answer"] = request.answer
        selected_question["score"] = evaluation["score"]
        selected_question["feedback"] = evaluation["feedback"]

        await db.interviews.update_one(
            {"_id": interview["_id"]},
            {
                "$set": {
                    "questions": interview["questions"]
                }
            }
        )

        # Return the evaluation response.
        return AnswerEvaluationResponse(
            question_number=request.question_number,
            score=evaluation["score"],
            feedback=evaluation["feedback"]
        )

     
# COMPLETE INTERVIEW   
    
    
    @staticmethod
    async def complete_interview(
        interview_id: str,
        current_user: dict
    ) -> CompleteInterviewResponse:

        # Validate interview ID.
        if not ObjectId.is_valid(interview_id):
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Invalid interview ID."
            )

        # Fetch interview without blocking completion due to expiry.
        interview = await db.interviews.find_one(
            {"_id": ObjectId(interview_id)}
        )

        if interview is None:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Interview not found."
            )

        if interview["user_email"] != current_user["email"]:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="You do not have permission to access this interview."
            )

        questions = interview.get("questions", [])

        if not questions:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="No questions found for this interview."
            )

        # Give unanswered or unevaluated questions zero points.
        for question in questions:
            answer = question.get("answer") or ""
            score = question.get("score")

            question["answer"] = answer

            if score is None:
                question["score"] = 0

                question["feedback"] = (
                    "Not answered before the interview ended."
                    if not answer.strip()
                    else "Not evaluated before the interview ended."
                )

            elif not question.get("feedback"):
                question["feedback"] = "No additional feedback available."

        # Calculate the final score.
        total_score = sum(
            question["score"]
            for question in questions
        )

        max_score = len(questions) * 10

        percentage = round(
            (total_score / max_score) * 100, 2
        )

        # Generate personalized final feedback using Gemini.
        try:
            feedback = await GeminiService.generate_final_feedback(
                job_role=interview.get("job_role") or "Technical Interview",
                percentage=percentage,
                questions=questions
            )

        except Exception as error:
            raise HTTPException(
                status_code=status.HTTP_502_BAD_GATEWAY,
                detail=f"Unable to generate final interview feedback: {str(error)}"
            )

        # Save the completed interview and normalized question data.
        await db.interviews.update_one(
            {"_id": interview["_id"]},
            {
                "$set": {
                    "status": "completed",
                    "questions": questions,
                    "total_score": total_score,
                    "max_score": max_score,
                    "percentage": percentage,
                    "overall_feedback": feedback,
                    "completed_at": datetime.now(timezone.utc)
                }
            }
        )

        return CompleteInterviewResponse(
            interview_id=interview_id,
            total_score=total_score,
            max_score=max_score,
            percentage=percentage,
            overall_feedback=feedback
        )

# This function returns a CompleteInterviewResponse object that includes the interview ID, total score, maximum score, percentage, and overall feedback. 
# This response is sent back to the client when the interview is completed.
        return CompleteInterviewResponse(
            interview_id = interview_id,
            total_score = total_score,
            max_score = max_score,
            percentage = percentage,
            overall_feedback = feedback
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
        
    # Verify interview ownership and session expiry.
        interview = await InterviewService._get_owned_interview(
            interview_id,
            current_user
        )
        
        existing_questions = interview.get("questions", [])

        if existing_questions:
            return GenerateQuestionsResponse(
                interview_id=interview_id,
                questions=[
                    InterviewQuestion(
                        question_number=q["question_number"],
                        question=q["question"],
                        topic=q["topic"]
                    )
                    for q in existing_questions
                ]
            )
        
    # Fetch the user's uploaded and parsed resume.
        resume = await db.resumes.find_one(
            {
                "user_email": current_user["email"]
            }
        )
        
        if resume is None:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="No resume found. Please upload a resume first."
            )
            
        resume_skills = resume.get("skills", [])
        
        if not resume_skills:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Resume has not been parsed or no skills were identified."
            )
            
        # Generate personalized questions using Gemini.
        try:
            questions = await GeminiService.generate_questions(
                job_role="Resume-Based Technical Interview",
                difficulty=interview["difficulty"],
                total_questions=interview["total_questions"],
                topics=resume_skills,
                resume_skills=resume_skills
            )
            
        except Exception as error:
            
            # Delete the failed interview if no questions were generated.
            await db.interviews.delete_one(
                {
                    "_id": interview["_id"],
                    "user_email": current_user["email"],
                    "questions": {"$in": [[], None]}
                }
            )
            
            error_message = str(error)

            if "GEMINI_QUOTA_EXCEEDED" in error_message:
                raise HTTPException(
                    status_code=status.HTTP_429_TOO_MANY_REQUESTS,
                    detail=(
                        "Gemini API daily usage limit reached. "
                        "Please try again later."
                    )
                )

            raise HTTPException(
                status_code=status.HTTP_502_BAD_GATEWAY,
                detail="Unable to generate interview questions. Please try again."
            )
            
        # Save generated questions in MongoDB.
        await db.interviews.update_one(
            {
                "_id": interview["_id"]
            },
            {
                "$set": {
                    "status": "in_progress",
                    "questions": questions,
                    "interview_type": "resume_based"
                }
            }
        )
        
        # Prepare the existing API response.
        response_questions = [
            InterviewQuestion(
                question_number=q["question_number"],
                question=q["question"],
                topic=q["topic"]
            )
            for q in questions
        ]

        return GenerateQuestionsResponse(
            interview_id=interview_id,
            questions=response_questions
        )
     
# GENERATE WEAK TOPIC BASED QUESTIONS   
    @staticmethod
    async def create_targeted_interview(
        request: TargetedInterviewRequest,
        current_user: dict
    ) -> TargetedInterviewResponse:

        # Automatically fetch the user's weak topics
        recommendation_data = (
            await RecommendationService.get_recommendations(
                current_user
            )
        )

        weak_topics = [
            item.topic
            for item in recommendation_data.recommendations
        ]

        if not weak_topics:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail=(
                    "No weak topics found yet. "
                    "Complete more interviews to get targeted practice."
                )
            )
            
        started_at = datetime.now(timezone.utc)
        expires_at = started_at + timedelta(minutes=60)

        interview_data = {
            "user_email": current_user["email"],
            "job_role": None,
            "topics": weak_topics,
            "difficulty": request.difficulty,
            "total_questions": request.total_questions,
            "status": "created",
            "interview_type": "targeted",
            "questions": [],
            "started_at": started_at,
            "expires_at": expires_at,
            "created_at": datetime.now(timezone.utc)
        }

        result = await db.interviews.insert_one(interview_data)

        return TargetedInterviewResponse(
            interview_id=str(result.inserted_id),
            topics=weak_topics,
            difficulty=request.difficulty,
            total_questions=request.total_questions,
            status="created"
        )

    @staticmethod
    async def generate_targeted_questions(
        interview_id: str,
        current_user: dict
    ) -> GenerateQuestionsResponse:
        
    # Verify interview ownership and session expiry.
        interview = await InterviewService._get_owned_interview(
            interview_id,
            current_user
        )
        
        topics = interview.get("topics", [])
        
        existing_questions = interview.get("questions", [])

        if existing_questions:
            return GenerateQuestionsResponse(
                interview_id=interview_id,
                questions=[
                    InterviewQuestion(
                        question_number=q["question_number"],
                        question=q["question"],
                        topic=q["topic"]
                    )
                    for q in existing_questions
                ]
            )
        
        if not topics:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="No targeted topics found for this interview."
            )
            
        # Generate questions using Gemini.
        try:
            questions = await GeminiService.generate_questions(
                job_role="Technical Interview",
                difficulty=interview["difficulty"],
                total_questions=interview["total_questions"],
                topics=topics
            )
            
        except Exception as error:
            
            await db.interviews.delete_one(
                {
                    "_id": interview["_id"],
                    "user_email": current_user["email"],
                    "questions": {"$in": [[], None]}
                }
            )
            
            error_message = str(error)

            if "GEMINI_QUOTA_EXCEEDED" in error_message:
                raise HTTPException(
                    status_code=status.HTTP_429_TOO_MANY_REQUESTS,
                    detail=(
                        "Gemini API daily usage limit reached. "
                        "Please try again later."
                    )
                )

            raise HTTPException(
                status_code=status.HTTP_502_BAD_GATEWAY,
                detail="Unable to generate interview questions. Please try again."
            )
            
        # Save questions in MongoDB.
        await db.interviews.update_one(
            {"_id": interview["_id"]},
            {
                "$set": {
                    "questions": questions,
                    "status": "in_progress",
                    "interview_type": "targeted"
                }
            }
        )
        
        # Prepare the existing API response.
        response_questions = [
            InterviewQuestion(
                question_number=q["question_number"],
                question=q["question"],
                topic=q["topic"]
            )
            for q in questions
        ]

        return GenerateQuestionsResponse(
            interview_id=interview_id,
            questions=response_questions
        )
