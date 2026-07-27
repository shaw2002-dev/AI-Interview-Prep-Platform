from fastapi import APIRouter, Depends
from app.core.security import  get_current_user
from app.schemas.auth_schema import UserResponse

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