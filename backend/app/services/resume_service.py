import os
from datetime import datetime, timezone

from fastapi import HTTPException, UploadFile

from app.database.mongodb import db
from app.clients.ml_client import MLClient
from app.schemas.resume_schema import(
    ResumeUploadResponse,
    ResumeParseResponse,
    ResumeData
    ) 


class ResumeService:

    @staticmethod
    async def upload_resume(
        file: UploadFile,
        current_user: dict,
    ) -> ResumeUploadResponse:

        if (
            file.filename is None
            or not file.filename.lower().endswith(".pdf")
        ):
            raise HTTPException(
                status_code=400,
                detail="Only PDF files are allowed.",
            )

        os.makedirs(
            os.path.join("uploads", "resumes"),
            exist_ok=True,
        )
         
        timestamp = int(
            datetime.now(timezone.utc).timestamp()
        )

        filename = (
            f"{timestamp}_{file.filename}"
        )

        filepath = os.path.join(
            "uploads",
            "resumes",
            filename,
        )

        with open(filepath, "wb") as buffer:
            buffer.write(await file.read())
            
        await db.resumes.update_one(
            {
                "user_email": current_user["email"]
                },
            {
                "$set": {
                    "user_email": current_user["email"],
                    "file_name": filename,
                    "file_path": filepath,
                    "uploaded_at": datetime.now(timezone.utc),
                    }
                },
            upsert=True,  # this will update the existing user's resume in MongoDB preventing from holding the same user's resume multiple times.
        )
        
        return ResumeUploadResponse(
            file_name=filename,
            uploaded_at=datetime.now(timezone.utc),
            message="Resume uploaded successfully.",
        )
        
    @staticmethod
    async def parse_resume(
        current_user: dict
    ):
        resume = await db.resumes.find_one(
            {
                "user_email": current_user["email"]
                }
            )
        
        if not resume:
            raise HTTPException(
                status_code=404,
                detail="No resume uploaded. Please upload a resume first.",
            )
        
        parsed = await MLClient.parse_resume(
            resume["file_path"]
        )
        
        await db.resumes.update_one(
            {
                "_id": resume["_id"]
            },
            {
                "$set": parsed
            }
        )
        
        return ResumeParseResponse(
            message = "Resume parsed successfully.",
            
            resume = ResumeData(
                **parsed # 
            )
        )