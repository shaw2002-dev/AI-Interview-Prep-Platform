from fastapi import APIRouter, Depends
from typing import List

from app.core.security import get_current_user
from app.schemas.interview_schema import(
    CreateInterviewRequest,
    InterviewResponse,
    InterviewHistoryResponse,
    InterviewDetailResponse,
    MessageResponse,
    GenerateQuestionsResponse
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
    current_user: str = Depends(get_current_user)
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