import os
from datetime import datetime, timezone

from fastapi import HTTPException, UploadFile

from app.schemas.resume_schema import ResumeUploadResponse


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

        return ResumeUploadResponse(
            file_name=filename,
            uploaded_at=datetime.now(timezone.utc),
            message="Resume uploaded successfully.",
        )