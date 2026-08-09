from app.database.mongodb import db
from app.schemas.dashboard_schema import (
    DashboardResponse,
    RecentInterview,
    PerformancePoint
)

class DashboardService:
    
    @staticmethod

# MAKING DASHBOARD
    async def get_dashboard(
        current_user: dict
    ) -> DashboardResponse:
        
        interviews = await db.interviews.find(
            {
                "user_email": current_user["email"] # Only the logged-in users's interviews are retrieved.
            }
        ).sort(
            "created_at",-1 # this will give us the newest first
        ).to_list(
            length = None
        )
        
        total_interviews = len(interviews)
        
    # this will contain the list of only completed interviews    
        completed_interviews = [
            interview for interview in interviews
            if interview.get("status") == "completed"
        ]
        
        completed_count = len(completed_interviews)
        
        scores = [
            interview.get("percentage", 0)
            for interview in completed_interviews
        ]
        
        average_score = (
            sum(scores) / len(scores)
            if scores
            else 0
        )
        
        best_score = max(scores) if scores else 0
        
        total_questions_answered = sum(
            1 
            for interview in interviews
            for question in interview.get("questions", [])
            if question.get("answer")
        )
        
        resume_based_interviews = sum(
            1
            for interview in interviews
            if interview.get("interview_type") == "resume_based"
        )
        
        recent_interviews = [
            RecentInterview (
                id = str(interview["_id"]),
                job_role = interview["job_role"],
                difficulty = interview["difficulty"],
                status = interview["status"],
                percentage = interview.get("percentage"),
                created_at = interview["created_at"]
            )
            for interview in interviews[:5] # Show us the latest 5 interviews
        ]
        
    # Showing graphical performance of the particular user.
        performance_trend = [
            PerformancePoint(
                interview_id = str(interview["_id"]),
                score = interview.get("percentage", 0),
                completed_at = interview["completed_at"]
            )
            for interview in reversed(  # Oldest to newest
                completed_interviews
            )
        ]
        
        return DashboardResponse(
            total_interviews = total_interviews,
            completed_interviews = completed_count,
            average_score = round(average_score, 2),
            best_score = best_score,
            total_questions_answered = total_questions_answered,
            resume_based_interviews = resume_based_interviews,
            recent_interviews = recent_interviews,
            performance_trend = performance_trend
        )