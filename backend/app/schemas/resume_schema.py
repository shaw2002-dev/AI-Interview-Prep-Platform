from datetime import datetime
from pydantic import BaseModel

class ResumeUploadResponse(BaseModel):
    file_name: str
    uploaded_at: datetime
    message: str