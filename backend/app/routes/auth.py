
from fastapi import APIRouter, Depends
from fastapi.security import OAuth2PasswordRequestForm

from app.schemas.auth_schema import (
    SignupRequest,
    TokenResponse,
    ChangePasswordRequest
)

from app.services.auth_service import AuthService
from app.core.security import get_current_user


router = APIRouter(
    prefix="/auth",
    tags=["Authentication"]
)


@router.post("/signup", status_code=201)
async def signup(user: SignupRequest):
    return await AuthService.signup(user)


@router.post("/login", response_model=TokenResponse)
async def login(
    form_data: OAuth2PasswordRequestForm = Depends()
):
    return await AuthService.login(
        email=form_data.username,
        password=form_data.password
    )


@router.put("/change-password")
async def change_password(
    request: ChangePasswordRequest,
    current_user: dict = Depends(get_current_user)
):
    return await AuthService.change_password(
        current_user=current_user,
        current_password=request.current_password,
        new_password=request.new_password
    )
