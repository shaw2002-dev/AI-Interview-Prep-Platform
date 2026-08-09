from datetime import datetime
from pydantic import BaseModel

class ResumeUploadResponse(BaseModel):
    file_name: str
    uploaded_at: datetime
    message: str
    
class ResumeData(BaseModel):
    name: str
    skills: list[str]
    projects: list[str]
    experience: list[str]
    education: list[str]
    
class ResumeParseResponse(BaseModel):
    message: str
    resume: ResumeData