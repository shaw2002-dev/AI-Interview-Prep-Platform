from fastapi import APIRouter, Depends
from typing import List

from app.core.security import get_current_user
from app.schemas.interview_schema import(
    CompleteInterviewResponse,
    CreateInterviewRequest,
    InterviewReportResponse,
    InterviewResponse,
    InterviewHistoryResponse,
    InterviewDetailResponse,
    MessageResponse,
    GenerateQuestionsResponse,
    SubmitAnswerRequest,
    AnswerEvaluationResponse
)

from app.schemas.targeted_interview_schema import(
    TargetedInterviewRequest,
    TargetedInterviewResponse
)

from app.services.interview_service import InterviewService

router = APIRouter(
    prefix = "/interviews",
    tags = ["Interviews"]
)

@router.post(
    "",
    response_model = InterviewResponse,
    status_code = 201
)

async def create_interview(
    interview: CreateInterviewRequest,
    current_user: dict = Depends(get_current_user)
):
    return await InterviewService.create_interview(
        interview,
        current_user
    )
    
@router.get(
    "",
    response_model=List[InterviewHistoryResponse]
)

async def get_interviews(
    current_user: dict = Depends(
        get_current_user
    )
):
    return await InterviewService.get_interview_history(
        current_user
    )
    
@router.get("/active")
async def get_active_interview(
    current_user: dict = Depends(get_current_user)
):
    return await InterviewService.get_active_interview(
        current_user
    )
    
@router.get(
    "/{interview_id}", # this is path parameter. Ex- 68876dbih75hkjo98796
    response_model=InterviewDetailResponse
)

async def get_interview(
    interview_id: str,
    current_user: dict = Depends(get_current_user)
):
    return await InterviewService.get_interview_by_id(
        interview_id,
        current_user
    )
    
@router.delete(
    "/{interview_id}",
    response_model=MessageResponse
)

async def delete_interview(
    interview_id: str,
    current_user: dict = Depends(get_current_user) # this is a dependency injection that will get the current user from the request and pass it to the function.
):
    return await InterviewService.delete_interview(
        interview_id,
        current_user
    )
    
@router.post(
    "/{interview_id}/generate-questions",
    response_model = GenerateQuestionsResponse
)

async def generate_questions(
    interview_id: str,
    current_user: dict = Depends(get_current_user)
):
    return await InterviewService.generate_questions(
        interview_id,
        current_user
    )

@router.post(
    "/{interview_id}/answer",
    response_model = AnswerEvaluationResponse
)

async def submit_answer(
    interview_id: str,
    request: SubmitAnswerRequest,
    current_user: dict = Depends(get_current_user)
):
    return await InterviewService.submit_answer(
        interview_id,
        request,
        current_user
    )
    
@router.post(
    "/{interview_id}/complete",
    response_model = CompleteInterviewResponse
)

async def complete_interview(
    interview_id: str,
    current_user: dict = Depends(get_current_user)
):
    return await InterviewService.complete_interview(
        interview_id,
        current_user
    )
    
@router.get(
    "/{interview_id}/report",
    response_model = InterviewReportResponse
)

async def get_report(
    interview_id: str,
    current_user: dict = Depends(get_current_user)
):
    return await InterviewService.get_report(
        interview_id,
        current_user
    )
    
@router.post(
    "/{interview_id}/generate-resume-questions",
    response_model = GenerateQuestionsResponse
)

async def generate_resume_questions(
    interview_id: str,
    current_user: dict = Depends(get_current_user)
):
    return await InterviewService.generate_resume_questions(
        interview_id,
        current_user
    )
    
@router.post(
    "/targeted",
    response_model = TargetedInterviewResponse
)

async def create_targeted_interview(
    request: TargetedInterviewRequest,
    current_user: dict = Depends(get_current_user)
):
    return await InterviewService.create_targeted_interview(
        request,
        current_user
    )
    
@router.post(
    "/{interview_id}/generate-targeted-questions",
    response_model = GenerateQuestionsResponse
)

async def generate_targeted_questions(
    interview_id: str,
    current_user: dict = Depends(get_current_user)
):
    return await InterviewService.generate_targeted_questions(
        interview_id,
        current_user
    )