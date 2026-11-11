
import os
import json

from dotenv import load_dotenv
from google import genai
from google.genai import types


load_dotenv()


class GeminiService:

    MODEL = os.getenv("GEMINI_MODEL", "gemini-2.5-flash")

    _client = None

    @classmethod
    def get_client(cls):
        """Create Gemini client only when needed."""

        if cls._client is None:
            api_key = os.getenv("GEMINI_API_KEY")

            if not api_key:
                raise RuntimeError("GEMINI_API_KEY is missing from .env")

            cls._client = genai.Client(
                api_key=api_key,
                http_options=types.HttpOptions(
                    api_version="v1beta"
                )
            )

        return cls._client

    @staticmethod
    async def generate_questions(
        job_role: str,
        difficulty: str,
        total_questions: int,
        topics: list[str] | None = None,
        resume_skills: list[str] | None = None
    ) -> list[dict]:

        client = GeminiService.get_client()

        prompt = f"""
        You are an expert technical interviewer.

        Generate exactly {total_questions} unique interview questions.

        Job role: {job_role}
        Difficulty: {difficulty}
        Topics: {topics or "Choose relevant topics for this job role"}
        Resume skills: {resume_skills or "Not provided"}

        Requirements:
        1. Questions must be relevant to the job role.
        2. Match the requested difficulty.
        3. Include a clear technical topic for every question.
        4. Include 3-6 important expected keywords for evaluation.
        5. Avoid duplicate questions.
        6. Questions should sound like real interview questions.
        """

        schema = {
            "type": "ARRAY",
            "items": {
                "type": "OBJECT",
                "properties": {
                    "question_number": {"type": "INTEGER"},
                    "question": {"type": "STRING"},
                    "topic": {"type": "STRING"},
                    "expected_keywords": {
                        "type": "ARRAY",
                        "items": {"type": "STRING"}
                    }
                },
                "required": [
                    "question_number",
                    "question",
                    "topic",
                    "expected_keywords"
                ]
            }
        }

        try:
            response = await client.aio.models.generate_content(
                model=GeminiService.MODEL,
                contents=prompt,
                config=types.GenerateContentConfig(
                    response_mime_type="application/json",
                    response_json_schema=schema,
                    temperature=0.7
                )
            )

            questions = json.loads(response.text)

            if not isinstance(questions, list):
                raise ValueError("Gemini returned an invalid question list.")

            if len(questions) != total_questions:
                raise ValueError("Gemini returned an incorrect number of questions.")

            for index, question in enumerate(questions, start=1):
                question["question_number"] = index

            return questions

        except Exception as error:
            error_message = str(error)
            error_lower = error_message.lower()

            if (
                "429" in error_message
                or "resource_exhausted" in error_lower
                or "quota" in error_lower
            ):
                raise RuntimeError(
                    "GEMINI_QUOTA_EXCEEDED: "
                    "The Gemini API usage limit has been reached. "
                    "Please try again later."
                ) from error

            raise RuntimeError(
                f"Gemini question generation failed: {error_message}"
            ) from error

    @staticmethod
    async def evaluate_answer(
        question: str,
        answer: str,
        expected_keywords: list[str],
        job_role: str = "Technical Interview"
    ) -> dict:

        client = GeminiService.get_client()

        prompt = f"""
        You are an experienced technical interview evaluator.

        Evaluate the candidate's answer fairly.

        Job role: {job_role}
        Interview question: {question}
        Expected concepts: {expected_keywords}
        Candidate answer: {answer}

        Evaluation rules:
        1. Score the answer from 0 to 10.
        2. Evaluate technical correctness and relevance.
        3. Consider the explanation and completeness.
        4. Do not give high marks for irrelevant answers.
        5. Provide constructive and specific feedback.
        """

        schema = {
            "type": "OBJECT",
            "properties": {
                "score": {
                    "type": "INTEGER",
                    "minimum": 0,
                    "maximum": 10
                },
                "feedback": {
                    "type": "STRING"
                }
            },
            "required": ["score", "feedback"]
        }

        try:
            response = await client.aio.models.generate_content(
                model=GeminiService.MODEL,
                contents=prompt,
                config=types.GenerateContentConfig(
                    response_mime_type="application/json",
                    response_json_schema=schema,
                    temperature=0.2
                )
            )

            evaluation = json.loads(response.text)

            score = int(evaluation["score"])

            if not 0 <= score <= 10:
                raise ValueError("Invalid evaluation score.")

            return {
                "score": score,
                "feedback": str(evaluation["feedback"])
            }

        except Exception as error:
            raise RuntimeError(
                f"Gemini answer evaluation failed: {str(error)}"
            ) from error

    
    @staticmethod
    async def generate_final_feedback(
        job_role: str,
        percentage: float,
        questions: list[dict]
    ) -> str:

        client = GeminiService.get_client()

        question_summary = []

        for question in questions:
            question_summary.append({
                "question": question.get("question", ""),
                "topic": question.get("topic", ""),
                "answer": question.get("answer", ""),
                "score": question.get("score", 0),
                "individual_feedback": question.get("feedback", "")
            })

        prompt = f"""
        You are an expert technical interview coach.

        Analyze the candidate's complete interview performance.

        Job Role: {job_role}
        Overall Percentage: {percentage}%

        Question-wise performance:
        {json.dumps(question_summary, indent=2)}

        Generate personalized final feedback covering:

        1. Overall performance summary.
        2. Technical strengths demonstrated.
        3. Weak topics that need improvement.
        4. Specific suggestions for improvement.
        5. Recommended topics to study next.
        6. A short motivational closing statement.

        Instructions:
        - Base your feedback only on the provided interview data.
        - Be specific and constructive.
        - Avoid generic or repetitive statements.
        - Keep the feedback easy to understand.
        - Do not invent skills or achievements.
        """

        try:
            response = await client.aio.models.generate_content(
                model=GeminiService.MODEL,
                contents=prompt,
                config=types.GenerateContentConfig(
                    temperature=0.4
                )
            )

            feedback = response.text

            if not feedback or not feedback.strip():
                raise ValueError("Gemini returned empty final feedback.")

            return feedback.strip()

        except Exception as error:
            raise RuntimeError(
                f"Gemini final feedback generation failed: {str(error)}"
            ) from error
