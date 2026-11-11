
import re


class EvaluationService:

    @staticmethod
    def evaluate_answer(
        answer: str,
        expected_keywords: list
    ) -> dict:

        # Normalize the submitted answer
        normalized_answer = answer.lower()

        # Find keywords present in the answer
        matched_keywords = []

        for keyword in expected_keywords:

            keyword = keyword.lower().strip()

            pattern = (
                r"(?<!\w)"
                + re.escape(keyword)
                + r"(?!\w)"
            )

            if re.search(pattern, normalized_answer):
                matched_keywords.append(keyword)

        # Calculate score out of 10
        total_keywords = len(expected_keywords)

        if total_keywords == 0:
            score = 0
        else:
            score = round(
                (len(matched_keywords) / total_keywords) * 10
            )

        # Generate feedback
        if score >= 8:
            feedback = (
                "Excellent answer! You covered most of the "
                "important concepts. Keep up the good work."
            )

        elif score >= 6:
            feedback = (
                "Good answer! You covered several important "
                "concepts, but you can improve it with more detail."
            )

        elif score >= 4:
            feedback = (
                "Average answer. Some important concepts are "
                "missing. Try explaining your answer more clearly."
            )

        else:
            feedback = (
                "Your answer needs improvement. Review the topic "
                "and include more relevant technical concepts."
            )

        return {
            "score": score,
            "feedback": feedback,
            "matched_keywords": matched_keywords
        }
        
    
    @staticmethod
    def generate_final_feedback(percentage: float) -> str:

        if percentage >= 85:
            return (
                "Outstanding performance! You demonstrated "
                "strong knowledge across the interview topics. "
                "Continue practising to maintain your skills."
            )

        elif percentage >= 70:
            return (
                "Good performance! You have a solid understanding "
                "of many concepts. Focus on improving the topics "
                "where you lost marks."
            )

        elif percentage >= 50:
            return (
                "Average performance. You understand some important "
                "concepts, but need more practice. Revise the topics "
                "where your answers were weak."
            )

        else:
            return (
                "Your performance needs improvement. Spend more time "
                "reviewing fundamental concepts and practise answering "
                "technical questions regularly."
            )

