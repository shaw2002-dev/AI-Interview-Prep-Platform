from fastapi import APIRouter, Depends

from app.core.security import get_current_user
from app.schemas.progress_schema import (
    ProgressResponse
)

from app.services.progress_service import (
    ProgressService
)

router = APIRouter(
    prefix = "/dashboard",
    tags = ["Progress"]
)

@router.get(
    "/progress",
    response_model = ProgressResponse
)

async def get_progress(
    current_user: dict = Depends(
        get_current_user
    )
):
    return await ProgressService.get_progress(
        current_user
    )