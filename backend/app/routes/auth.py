from fastapi import APIRouter,Depends
from fastapi.security import OAuth2PasswordRequestForm

from app.core.security import get_current_user
from app.schemas.auth_schema import (
    SignupRequest,
    TokenResponse,
    ChangePasswordRequest
)

from app.services.auth_service import AuthService

router = APIRouter(
    prefix = "/auth",
    tags = ["Authentication"] #tags are used to group endpoints in the automatically generated API Swagger documentation
)

@router.post("/signup", status_code = 201)
async def signup(user: SignupRequest):
    return await AuthService.signup(user) 

@router.post("/login", response_model = TokenResponse) #response_model is used to specify the expected response model for the endpoint, which will be used for validation and documentation purposes.
async def login(form_data: OAuth2PasswordRequestForm = Depends()):
    return await AuthService.login(
        email = form_data.username,
        password = form_data.password
    )
    
@router.put("/change-password")
async def change_password(
    data: ChangePasswordRequest,
    current_user: dict = Depends(get_current_user)
):
    return await AuthService.change_password(
        current_user,
        data
    )