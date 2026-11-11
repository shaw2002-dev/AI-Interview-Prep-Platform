
from fastapi import APIRouter, Depends

from app.core.security import get_current_user

from app.schemas.auth_schema import (
    UserResponse,
    ProfileUpdateRequest
)

from app.database.mongodb import db


router = APIRouter(
    prefix="/users",
    tags=["Users"]
)


@router.get("/me", response_model=UserResponse)
async def get_profile(
    current_user: dict = Depends(get_current_user)
):
    return {
        "full_name": current_user["full_name"],
        "email": current_user["email"]
    }


@router.put("/me", response_model=UserResponse)
async def update_profile(
    request: ProfileUpdateRequest,
    current_user: dict = Depends(get_current_user)
):
    # Update the authenticated user's name
    await db.users.update_one(
        {"email": current_user["email"]},
        {
            "$set": {
                "full_name": request.full_name.strip()
            }
        }
    )

    # Fetch the updated user
    updated_user = await db.users.find_one(
        {"email": current_user["email"]}
    )

    return {
        "full_name": updated_user["full_name"],
        "email": updated_user["email"]
    }
