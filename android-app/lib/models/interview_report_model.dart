import 'interview_model.dart';

class InterviewReportItem {
  final InterviewQuestion question;
  final String answer;
  final AnswerEvaluation evaluation;

  const InterviewReportItem({
    required this.question,
    required this.answer,
    required this.evaluation,
  });
}