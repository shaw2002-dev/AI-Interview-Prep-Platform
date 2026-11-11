
import re
import uuid
from pathlib import Path
from datetime import datetime, timezone

from fastapi import HTTPException, UploadFile
from pypdf import PdfReader

from app.database.mongodb import db
from app.schemas.resume_schema import (
    ResumeUploadResponse,
    ResumeParseResponse,
    ResumeData
)


# Absolute upload directory inside the backend folder
BASE_DIR = Path(__file__).resolve().parents[2]
UPLOAD_DIR = BASE_DIR / "uploads" / "resumes"

MAX_FILE_SIZE = 5 * 1024 * 1024  # 5 MB


# Skills that can be identified from resume text
SKILL_KEYWORDS = [
    "python", "java", "kotlin", "dart", "javascript",
    "c++", "c#", "flutter", "android", "react",
    "fastapi", "django", "flask", "firebase",
    "mongodb", "mysql", "postgresql", "sqlite",
    "html", "css", "git", "github", "rest api",
    "machine learning", "deep learning", "data analysis",
    "tensorflow", "pytorch", "docker", "aws",
    "sql", "oop", "data structures"
]


def extract_section(text: str, section_names: list) -> list:
    """
    Extract basic text under a resume section heading.
    """

    lines = text.splitlines()
    collected = []
    capturing = False

    headings = [
        "skills", "technical skills", "projects",
        "experience", "work experience",
        "education", "academic details",
        "certifications", "achievements"
    ]

    for line in lines:
        clean_line = line.strip()

        if not clean_line:
            continue

        normalized = clean_line.lower().strip(" :")

        if normalized in headings:
            capturing = normalized in section_names
            continue

        if capturing:
            collected.append(clean_line)

    return collected

RESUME_SECTION_HEADINGS = {
    "skills",
    "technical skills",
    "projects",
    "experience",
    "work experience",
    "education",
    "academic details",
    "certifications",
    "achievements",
    "professional summary",
    "summary",
    "career objective",
    "objective",
    "internships",
    "personal details",
}


def validate_resume_structure(text: str) -> bool:
    lines = [
        line.strip().lower().strip(" :")
        for line in text.splitlines()
        if line.strip()
    ]

    found_sections = {
        line for line in lines
        if line in RESUME_SECTION_HEADINGS
    }

    has_email = bool(
        re.search(r"[\w.+-]+@[\w-]+\.[\w.-]+", text)
    )

    has_phone = bool(
        re.search(r"(?:\+?\d[\d\s().-]{8,}\d)", text)
    )

    normalized_text = text.lower()

    has_known_skills = any(
        re.search(
            r"(?<!\w)" + re.escape(skill) + r"(?!\w)",
            normalized_text
        )
        for skill in SKILL_KEYWORDS
    )

    has_resume_indicator = (
        has_email or has_phone or has_known_skills
    )

    return len(found_sections) >= 2 and has_resume_indicator


class ResumeService:

    @staticmethod
    async def upload_resume(
        file: UploadFile,
        current_user: dict
    ) -> ResumeUploadResponse:

        if not file.filename or not file.filename.lower().endswith(".pdf"):
            raise HTTPException(
                status_code=400,
                detail="Only PDF files are allowed."
            )

        content = await file.read(MAX_FILE_SIZE + 1)

        if len(content) > MAX_FILE_SIZE:
            raise HTTPException(
                status_code=413,
                detail="Resume file must not exceed 5 MB."
            )

        if not content.startswith(b"%PDF-"):
            raise HTTPException(
                status_code=400,
                detail="The uploaded file is not a valid PDF."
            )

        UPLOAD_DIR.mkdir(parents=True, exist_ok=True)

        # Generate a safe unique filename
        filename = f"{uuid.uuid4().hex}.pdf"
        filepath = UPLOAD_DIR / filename

        
        with open(filepath, "wb") as buffer:
            buffer.write(content)

        uploaded_at = datetime.now(timezone.utc)

        resume_document = {
            "user_email": current_user["email"],
            "file_name": filename,
            "file_path": str(filepath),
            "uploaded_at": uploaded_at,
            "name": "",
            "skills": [],
            "projects": [],
            "experience": [],
            "education": []
        }

        try:
            await db.resumes.update_one(
                {
                    "user_email": current_user["email"]
                },
                {
                    "$set": resume_document
                },
                upsert=True
            )

        except Exception:
            filepath.unlink(missing_ok=True)
            raise HTTPException(
                status_code=500,
                detail="Could not save resume information."
        )

        return ResumeUploadResponse(
            file_name=filename,
            uploaded_at=uploaded_at,
            message="Resume uploaded successfully."
        )

    @staticmethod
    async def parse_resume(
        current_user: dict
    ) -> ResumeParseResponse:

        
        resume = await db.resumes.find_one(
            {
                "user_email": current_user["email"]
            }
        )

        if resume is None:
            raise HTTPException(
                status_code=404,
                detail="No resume found. Please upload a resume first."
            )

        filepath = Path(resume["file_path"])

        if not filepath.exists():
            raise HTTPException(
                status_code=404,
                detail="Uploaded resume file could not be found."
            )

        try:
            reader = PdfReader(str(filepath))

            if reader.is_encrypted:
                raise HTTPException(
                    status_code=400,
                    detail="Password-protected PDFs are not supported."
                )

            extracted_text = "\n".join(
                page.extract_text() or ""
                for page in reader.pages
            )

        except HTTPException:
            raise

        except Exception:
            raise HTTPException(
                status_code=400,
                detail="Could not read the PDF resume."
            )

        if not extracted_text.strip():
            raise HTTPException(
                status_code=422,
                detail="No readable text found in the PDF."
            )

        if not validate_resume_structure(extracted_text):
            raise HTTPException(
                status_code=422,
                detail=(
                    "This PDF does not appear to be a valid resume. "
                    "Please upload a properly formatted resume PDF."
                )
            )

        # Extract the first meaningful line as a basic name estimate
        lines = [
            line.strip()
            for line in extracted_text.splitlines()
            if line.strip()
        ]

        name = lines[0] if lines else "Not identified"

        # Identify known skills
        normalized_text = extracted_text.lower()

        skills = [
            skill
            for skill in SKILL_KEYWORDS
            if re.search(
                r"(?<!\w)" + re.escape(skill) + r"(?!\w)",
                normalized_text
            )
        ]

        # Extract basic resume sections
        projects = extract_section(
            extracted_text,
            ["projects"]
        )

        experience = extract_section(
            extracted_text,
            ["experience", "work experience"]
        )

        education = extract_section(
            extracted_text,
            ["education", "academic details"]
        )

        parsed_data = {
            "name": name,
            "skills": skills,
            "projects": projects,
            "experience": experience,
            "education": education
        }

        await db.resumes.update_one(
            {
                "_id": resume["_id"]
            },
            {
                "$set": parsed_data
            }
        )

        return ResumeParseResponse(
            message="Resume parsed successfully.",
            resume=ResumeData(**parsed_data)
        )
