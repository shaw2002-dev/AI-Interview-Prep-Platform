from fastapi import APIRouter, Depends

from app.core.security import get_current_user

from app.schemas.recommendation_schema import (
    RecommendationResponse
)

from app.services.recommendation_service import (
    RecommendationService
)

router = APIRouter(
    prefix = "/dashboard",
    tags = ["Recommendations"]
)

@router.get(
    "/recommendations",
    response_model = RecommendationResponse
)

async def get_recommnedations(
    current_user: dict = Depends(get_current_user)
):
    return await RecommendationService.get_recommendations(current_user)