from fastapi import(
    APIRouter,Depends,File,UploadFile
)

from app.core.security import get_current_user
from app.schemas.resume_schema import(
    ResumeUploadResponse,
    ResumeParseResponse
    ) 
from app.services.resume_service import ResumeService

router = APIRouter(
    prefix = "/resumes",
    tags = ["Resumes"]
)

@router.post(
    "/upload",
    response_model = ResumeUploadResponse,
)

async def upload_resume(
    file: UploadFile = File(...),
    current_user: dict = Depends(get_current_user)
):
   # Upload a resume file for the current user.
    return await ResumeService.upload_resume(
        file,
        current_user
    )  
    
@router.post(
    "/parse",
    response_model = ResumeParseResponse
)

async def parse_resume(
    current_user: dict = Depends(get_current_user)
):
    return await ResumeService.parse_resume(
        current_user
    )