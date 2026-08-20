import '../../models/interview_model.dart';

class MockInterviewData {
  MockInterviewData._();

  static const List<InterviewQuestion> questions = [
    InterviewQuestion(
      questionNumber: 1,
      question:
      'What is the difference between ListView and RecyclerView, and when would you choose one over the other?',
      topic: 'Android',
    ),
    InterviewQuestion(
      questionNumber: 2,
      question:
      'Explain the role of state management in a Flutter application. What problems does it solve?',
      topic: 'Flutter',
    ),
    InterviewQuestion(
      questionNumber: 3,
      question:
      'How would you design a scalable REST API for an interview preparation platform?',
      topic: 'Backend',
    ),
    InterviewQuestion(
      questionNumber: 4,
      question:
      'What is the time complexity of binary search and what condition must be satisfied before using it?',
      topic: 'DSA',
    ),
    InterviewQuestion(
      questionNumber: 5,
      question:
      'How would you handle authentication securely in a mobile application?',
      topic: 'Security',
    ),
  ];
}