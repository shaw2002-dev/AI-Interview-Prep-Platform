from fastapi import APIRouter, Depends
from app.core.security import  get_current_user
from app.schemas.auth_schema import UserResponse, UserUpdate
from app.database.mongodb import db

router = APIRouter(
    prefix = "/users",
    tags = ["Users"]
)

# response_model checks that the response returned by the endpoint matches the UserResponse model defined in auth_schema.py.
@router.get("/me", response_model = UserResponse)

# This endpoint is used to get the profile of the currently logged-in user. 
# It uses the get_current_user function to get the user from the token and returns the user's full name and email.
async def get_profile(
    # dict will make sure that the current_user is a dictionary, which is what we expect it to be after decoding the JWT token.
    current_user: dict = Depends(get_current_user)
):
    return {
        "full_name": current_user["full_name"],
        "email": current_user["email"]
    }
    
@router.put("/me", response_model=UserResponse)
async def update_profile(
    user_data: UserUpdate,
    current_user: dict = Depends(get_current_user)
):
    result = await db.users.update_one(
        {"email": current_user["email"]},
        {
            "$set": {
                "full_name": user_data.full_name
            }
        }
    )

    if result.modified_count == 0:
        # Even if the name is unchanged, the user still exists.
        # So return the current profile.
        pass

    updated_user = await db.users.find_one(
        {"email": current_user["email"]}
    )

    return {
        "full_name": updated_user["full_name"],
        "email": updated_user["email"]
    }