from fastapi import APIRouter 

from app.schemas.auth_schema import (
    SignupRequest,
    LoginRequest,
    TokenResponse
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
async def login(user: LoginRequest):
    return await AuthService.login(user)