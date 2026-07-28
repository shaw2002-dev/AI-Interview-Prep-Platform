from fastapi import APIRouter, Depends

from app.core.security import get_current_user
from app.schemas.interview_schema import(
    CreateInterviewRequest,
    InterviewResponse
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