from pydantic import BaseModel, EmailStr, Field

class SignupRequest(BaseModel):
    full_name: str = Field(..., min_length=2, max_length=50)
    email: EmailStr
    password: str = Field(..., min_length=8)
    
class LoginRequest(BaseModel):
    email:EmailStr
    password: str
    
# TokenResponse model to represent the response after successful login or token generation
class TokenResponse(BaseModel):
    access_token: str
    token_type: str
    
# To ensure that the password never comes out of the backend, we will not return the password in the response.
class UserResponse(BaseModel):
    full_name: str
    email:EmailStr
    
class UserUpdate(BaseModel):
    full_name: str = Field(..., min_length=2)
    
class ChangePasswordRequest(BaseModel):
    current_password: str
    new_password: str = Field(..., min_length=8)