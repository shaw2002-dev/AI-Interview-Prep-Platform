import httpx

from app.core.config import ML_API

class MLClient:
    
    @staticmethod
    
# This function is responsible for generating interview questions based on the provided job role, difficulty level, and total number of questions. 
    async def generate_questions(
        job_role: str,
        difficulty: str,
        total_questions: int
    ):
# The payload is a dictionary that contains the job role, difficulty level, and total number of questions for the interview. 
# This payload will be sent to the ML API to generate interview questions based on the provided parameters.
        payload = {
            "job_role": job_role,
            "difficulty": difficulty,
            "total_questions": total_questions
        }
 
        async with httpx.AsyncClient(
            timeout = 30 # Setting a timeout of 30 seconds for the request to the ML API. This ensures that if the API takes longer than 30 seconds to respond, the request will be aborted and an error will be raised.
        ) as client:
            
            response = await client.post(
                f"{ML_API}/generate_questions",
                json = payload
            )
         
            response.raise_for_status()
            
            return response.json()
        
    @staticmethod

# This function is responsible for evaluating the answer provided by the user for a specific interview question.  
    async def evaluate_answer(
        job_role: str,
        difficulty: str,
        question: str,
        answer: str
    ):
        
        payload = {
            "job_role": job_role,
            "difficulty": difficulty,
            "question": question,
            "answer": answer
        }
        
        async with httpx.AsyncClient(
            timeout = 30
        ) as client:
            
            response = await client.post(
                f"{ML_API}/evaluate-answer",
                json = payload
            )
            
            response.raise_for_status()
            
            return response.json()
        
    @staticmethod
# This function is responsible for generating final feedback for the interview based on the job role and the list of questions and answers provided by the user.
    async def generate_final_feedback(
        job_role: str,
        questions: list
    ):
        
        payload = {
            "job_role": job_role,
            "questions": questions
        }
        
        async with httpx.AsyncClient(
            timeout = 30
        ) as client:
            
            response = await client.post(
                f"{ML_API}/generate-final-feedback",
                json = payload
            )
            
            response.raise_for_status
            
            return response.json()
        
    @staticmethod
    
    async def parse_resume(
        file_path: str
    ):
        
        payload = {
            "file_path": file_path
        }
        
        async with httpx.AsyncClient(
            timeout = 30
        ) as client:
            
            response = await client.post(
                f"{ML_API}/parse-resume",
                json = payload
        )
        
        response.json()
        
    @staticmethod
    
    async def generate_resume_questions(
        job_role: str,
        difficulty: str,
        total_questions: int,
        resume_data: dict
    ):
        
        payload = {
            "job_role": job_role,
            "difficulty": difficulty,
            "total_questions": total_questions,
            "resume": resume_data
        }
        
        async with httpx.AsyncClient(
            timeout = 30
        ) as client:
            
            response = await client.post(
                f"{ML_API}/generate-resume-questions",
                json = payload
            )
            
            response.raise_for_status()
            
            return response.json()
        
    @staticmethod
    
    async def generate_targeted_questions(
        topic: str,
        difficulty: str,
        total_questions: int
    ):
        
        payload = {
            "topic": topic,
            "difficulty": difficulty,
            "total_questions": total_questions
        }
        
        async with httpx.AsyncClient(
            timeout = 30,
        ) as client:
            
            response = await client.post(
                f"{ML_API}/generate-targeted-questions",
                json = payload
            )
            
            response.raise_for_status()
            
            return response.json()