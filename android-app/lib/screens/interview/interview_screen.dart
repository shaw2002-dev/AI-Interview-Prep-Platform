import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../../controllers/interview_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/interview_timer.dart';
import '../../models/interview_model.dart';
import '../../models/interview_state.dart';
import '../../widgets/ai_background.dart';
import '../../widgets/interview_error_state.dart';

class InterviewScreen extends StatefulWidget {
  const InterviewScreen({
    super.key,
  });

  @override
  State<InterviewScreen> createState() =>
      _InterviewScreenState();
}

class _InterviewScreenState extends State<InterviewScreen> {

  final InterviewController controller =
  Get.find<InterviewController>();

  final TextEditingController answerController =
  TextEditingController();

  final stt.SpeechToText _speech = stt.SpeechToText();

  bool _isListening = false;

  final FocusNode answerFocusNode =
  FocusNode();

  final InterviewTimer timer =
  Get.find<InterviewTimer>();

  Worker? _timerWorker;

  String _textBeforeListening = '';

  bool _hasShownWarning = false;

  bool _hasExpired = false;

  @override
  void initState() {
    super.initState();

    final interview = controller.interview.value;

    final difficulty =
        interview?.difficulty ?? 'Medium';

    final questionCount =
        interview?.totalQuestions ?? 10;

    final durationInMinutes =
    _getInterviewDurationInMinutes(
      difficulty: difficulty,
      questionCount: questionCount,
    );

    timer.start(
      minutes: durationInMinutes,
    );

    _timerWorker = ever<int>(
      timer.remainingSeconds,
          (_) {
        _checkTimerWarning();
      },
    );
  }

  @override
  void dispose() {
    _timerWorker?.dispose();

    timer.stop();

    answerController.dispose();
    answerFocusNode.dispose();

    super.dispose();
  }

  void _checkTimerWarning() {
    final seconds =
        timer.remainingSeconds.value;

    if (seconds == 60 &&
        !_hasShownWarning) {
      _hasShownWarning = true;

      Get.snackbar(
        '1 minute remaining',
        'Try to finish your current answer.',
        snackPosition:
        SnackPosition.BOTTOM,
        margin:
        const EdgeInsets.all(16),
        duration:
        const Duration(seconds: 4),
      );
    }

    if (seconds == 0 &&
        !_hasExpired) {
      _hasExpired = true;

      _handleTimeExpired();
    }
  }

  Future<void> _toggleListening() async {
    if (_isListening) {
      await _speech.stop();

      setState(() {
        _isListening = false;
      });

      return;
    }

    final available = await _speech.initialize(
      onStatus: (status) {

        if (status == 'done' || status == 'notListening') {
          if (mounted) {
            setState(() {
              _isListening = false;
            });
          }
        }
      },
      onError: (error) {

        if (mounted) {
          setState(() {
            _isListening = false;
          });
        }
      },
    );

    if (!available) {
      return;
    }

    // Save whatever is already in the answer field
    _textBeforeListening = answerController.text.trim();

    setState(() {
      _isListening = true;
    });

    await _speech.listen(
      onResult: (result) {
        final spokenText =
        result.recognizedWords.trim();

        if (spokenText.isEmpty) {
          return;
        }

        final newText = _textBeforeListening.isEmpty
            ? spokenText
            : '$_textBeforeListening $spokenText';

        setState(() {
          answerController.text = newText;

          answerController.selection =
              TextSelection.fromPosition(
                TextPosition(
                  offset: answerController.text.length,
                ),
              );
        });
      },
    );
  }

  Future<void> _handleTimeExpired() async {
    FocusScope.of(context).unfocus();

    Get.dialog(
      AlertDialog(
        title: const Text(
          'Time is up',
        ),
        content: const Text(
          'Your interview time has ended. '
              'We will finish this session and show your result.',
        ),
        actions: [
          ElevatedButton(
            onPressed: () async {
              Get.back();

              await _finishInterview();
            },
            child: const Text(
              'View Result',
            ),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  int _getInterviewDurationInMinutes({
    required String difficulty,
    required int questionCount,
  }) {
    int minutesPerQuestion;

    switch (difficulty.toLowerCase()) {
      case 'easy':
        minutesPerQuestion = 2;
        break;

      case 'medium':
        minutesPerQuestion = 3;
        break;

      case 'hard':
        minutesPerQuestion = 4;
        break;

      default:
        minutesPerQuestion = 3;
    }

    return questionCount * minutesPerQuestion;
  }

  Future<void> _submitAnswer() async {
    final answer =
    answerController.text.trim();

    if (answer.isEmpty) {
      _showError(
        'Please write an answer before submitting.',
      );

      answerFocusNode.requestFocus();

      return;
    }

    final success =
    await controller.submitAnswer(
      answer,
    );

    if (!success) {
      _showError(
        controller.errorMessage.value,
      );
    }
  }

  void _nextQuestion() {
    answerController.clear();
    controller.moveToNextQuestion();

    answerFocusNode.requestFocus();
  }

  Future<void> _finishInterview() async {
    final success =
    await controller.completeInterview();

    if (!success) {
      _showError(
        controller.errorMessage.value,
      );
      return;
    }

    // Interview is completed, so stop the timer.
    timer.stop();

    Get.toNamed('/interview-result');
  }

  void _showError(String message) {
    if (message.isEmpty) {
      return;
    }

    Get.snackbar(
      'Something went wrong',
      message,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AiBackground(
        child: SafeArea(
          child: Obx(
                () {
              if (controller.interviewState.value == InterviewState.error) {
                return InterviewErrorState(
                  message:
                  controller.errorMessage.value,
                  onRetry: () async {
                    await controller.generateQuestions();
                  },
                  onExit: () {
                    Get.back();
                  },
                );
              }

              final question =
                  controller.currentQuestion;

              if (question == null) {
                return _buildLoadingState();
              }

              return _buildInterview(
                context,
                question,
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildInterview(
      BuildContext context,
      InterviewQuestion question,
      ) {
    return LayoutBuilder(
      builder: (
          context,
          constraints,
          ) {
        final isMobile =
            constraints.maxWidth < 600;

        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal:
            isMobile ? 18 : 40,
            vertical: 22,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints:
              const BoxConstraints(
                maxWidth: 1000,
              ),
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  _buildHeader(
                    context,
                    question,
                    isMobile
                  ),

                  const SizedBox(height: 20),

                  _buildProgress(isMobile),

                  const SizedBox(height: 28),

                  AnimatedSwitcher(
                    duration:
                    const Duration(milliseconds: 300),
                    transitionBuilder:
                        (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0.05, 0),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: _buildQuestionCard(
                      question,
                      isMobile,
                      key: ValueKey(
                        question.questionNumber,
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  Obx(
                        () {
                      final evaluation =
                          controller.lastEvaluation.value;

                      return AnimatedSwitcher(
                        duration:
                        const Duration(milliseconds: 350),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder:
                            (child, animation) {
                          return FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin:
                                const Offset(0, 0.04),
                                end: Offset.zero,
                              ).animate(animation),
                              child: child,
                            ),
                          );
                        },
                        child: evaluation == null
                            ? _buildAnswerCard(
                          isMobile,
                          key: const ValueKey(
                            'answer',
                          ),
                        )
                            : _buildEvaluationCard(
                          evaluation,
                          isMobile,
                          key: const ValueKey(
                            'evaluation',
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTimer() {
    return Obx(
          () {
        final warning =
            timer.isAlmostFinished;

        return AnimatedContainer(
          duration:
          const Duration(milliseconds: 250),
          padding:
          const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: warning
                ? const Color(0xFFFFF1F1)
                : Colors.white,
            borderRadius:
            BorderRadius.circular(30),
            border: Border.all(
              color: warning
                  ? const Color(0xFFE45757)
                  : AppColors.border,
            ),
          ),
          child: Row(
            mainAxisSize:
            MainAxisSize.min,
            children: [
              Icon(
                warning
                    ? Icons.timer_outlined
                    : Icons.schedule_outlined,
                size: 17,
                color: warning
                    ? const Color(0xFFE45757)
                    : AppColors.primary,
              ),

              const SizedBox(width: 7),

              Text(
                timer.formattedTime,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight:
                  FontWeight.w800,
                  color: warning
                      ? const Color(0xFFE45757)
                      : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(
      BuildContext context,
      InterviewQuestion question,
      bool isMobile,
      ) {
    return Row(
      children: [
        IconButton(
          onPressed: () => _showExitDialog(),
          icon: const Icon(
            Icons.arrow_back_rounded,
          ),
          style: IconButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor:
            AppColors.textPrimary,
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              const Text(
                'AI Interview',
                style: AppTextStyles.heading3,
              ),
              const SizedBox(height: 3),
              Text(
                question.topic,
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ),

        if (!isMobile) ...[
          _buildTimer(),
          const SizedBox(width: 8),
        ],

        _buildDifficultyBadge(),
      ],
    );
  }

  Widget _buildDifficultyBadge() {
    final difficulty =
        controller.interview.value?.difficulty ??
            'Medium';

    return Container(
      padding:
      const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
        BorderRadius.circular(30),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Text(
        difficulty,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
        ),
      ),
    );
  }

  Widget _buildProgress(
      bool isMobile,
      ) {
    return Obx(
          () {
        final current =
            controller.currentQuestionIndex.value + 1;

        final total =
            controller.questions.length;

        final progress =
        total == 0
            ? 0.0
            : current / total;

        return Column(
          children: [
            Row(
              children: [
                Text(
                  'Question $current',
                  style:
                  AppTextStyles.bodyMedium,
                ),

                const Spacer(),

                if (isMobile) ...[
                  _buildTimer(),
                  const SizedBox(width: 8),
                ],

                Text(
                  '$total total',
                  style:
                  AppTextStyles.caption,
                ),
              ],
            ),

            const SizedBox(height: 10),

            ClipRRect(
              borderRadius:
              BorderRadius.circular(20),
              child:
              LinearProgressIndicator(
                value: progress,
                minHeight: 7,
                backgroundColor:
                AppColors.border,
                valueColor:
                const AlwaysStoppedAnimation(
                  AppColors.primary,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildQuestionCard(
      InterviewQuestion question,
      bool isMobile, {
      Key? key,
      }) {
    return Container(
      key: key,
      width: double.infinity,
      padding: EdgeInsets.all(
        isMobile ? 22 : 32,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
        BorderRadius.circular(
          AppDimensions.radiusExtraLarge,
        ),
        border: Border.all(
          color: AppColors.border,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: 0.03,
            ),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  gradient:
                  const LinearGradient(
                    colors: [
                      AppColors.primary,
                      AppColors.accent,
                    ],
                  ),
                  borderRadius:
                  BorderRadius.circular(
                    12,
                  ),
                ),
                child: const Icon(
                  Icons.psychology_rounded,
                  color: Colors.white,
                ),
              ),

              const SizedBox(width: 12),

              const Text(
                'Interview Question',
                style:
                AppTextStyles.bodyMedium,
              ),
            ],
          ),

          const SizedBox(height: 26),

          Text(
            question.question,
            style: TextStyle(
              fontSize: isMobile ? 21 : 26,
              fontWeight: FontWeight.w700,
              height: 1.35,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnswerCard(
      bool isMobile, {
        Key? key,
      }) {
    return Container(
      key: key,
      width: double.infinity,
      padding: EdgeInsets.all(
        isMobile ? 18 : 24,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
        BorderRadius.circular(
          AppDimensions.radiusLarge,
        ),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          const Text(
            'Your answer',
            style: AppTextStyles.heading3,
          ),

          const SizedBox(height: 8),

          const Text(
            'Explain your reasoning clearly. '
                'The AI interviewer will evaluate your response.',
            style: AppTextStyles.caption,
          ),

          const SizedBox(height: 16),

          TextField(
            controller: answerController,
            focusNode: answerFocusNode,
            minLines: isMobile ? 7 : 10,
            maxLines: isMobile ? 10 : 14,
            maxLength: 5000,
            textCapitalization:
            TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: 'Type your answer here...',
              alignLabelWithHint: true,

              suffixIcon: IconButton(
                onPressed: _toggleListening,
                icon: Icon(
                  _isListening
                      ? Icons.mic_rounded
                      : Icons.mic_none_rounded,
                ),
                color: _isListening
                    ? AppColors.primary
                    : AppColors.textMuted,
              ),
            ),
          ),

          const SizedBox(height: 8),

          Obx(
                () => SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed:
                controller.isSubmitting.value
                    ? null
                    : _submitAnswer,
                icon:
                controller.isSubmitting.value
                    ? const SizedBox(
                  height: 18,
                  width: 18,
                  child:
                  CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Icon(
                  Icons
                      .send_rounded,
                ),
                label: Text(
                  controller.isSubmitting.value
                      ? 'Evaluating...'
                      : 'Submit Answer',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEvaluationCard(
      AnswerEvaluation evaluation,
      bool isMobile, {
        Key? key,
      }) {
    final score = evaluation.score;

    final scoreLabel = score >= 80
        ? 'Excellent'
        : score >= 60
        ? 'Good'
        : 'Needs Improvement';

    return Container(
      key: key,
      width: double.infinity,
      padding: EdgeInsets.all(
        isMobile ? 20 : 28,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
        BorderRadius.circular(
          AppDimensions.radiusLarge,
        ),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 56,
                width: 56,
                decoration: BoxDecoration(
                  gradient:
                  const LinearGradient(
                    colors: [
                      AppColors.primary,
                      AppColors.accent,
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '$score',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight:
                      FontWeight.w800,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Answer evaluated',
                      style:
                      AppTextStyles.heading3,
                    ),

                    const SizedBox(height: 3),

                    Text(
                      scoreLabel,
                      style: const TextStyle(
                        color:
                        AppColors.primary,
                        fontWeight:
                        FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          const Text(
            'Feedback',
            style: AppTextStyles.bodyMedium,
          ),

          const SizedBox(height: 8),

          Text(
            evaluation.feedback,
            style: AppTextStyles.body,
          ),

          const SizedBox(height: 22),

          if (controller.isLastQuestion)
            Obx(
                  () => SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed:
                  controller.isLoading.value
                      ? null
                      : _finishInterview,
                  icon: controller.isLoading.value
                      ? const SizedBox(
                    height: 18,
                    width: 18,
                    child:
                    CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Icon(
                    Icons.flag_rounded,
                  ),
                  label: Text(
                    controller.isLoading.value
                        ? 'Preparing your result...'
                        : 'Finish Interview',
                  ),
                ),
              ),
            )
          else
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed:
                _nextQuestion,
                icon: const Icon(
                  Icons.arrow_forward_rounded,
                ),
                label: const Text(
                  'Next Question',
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: CircularProgressIndicator(
        color: AppColors.primary,
      ),
    );
  }

  Future<void> _showExitDialog() async {
    final shouldExit =
    await Get.dialog<bool>(
      AlertDialog(
        title: const Text(
          'Leave interview?',
        ),
        content: const Text(
          'Your current interview progress may be lost.',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Get.back(result: false),
            child: const Text('Stay'),
          ),
          ElevatedButton(
            onPressed: () =>
                Get.back(result: true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );

    if (shouldExit == true) {
      Get.back();
    }
  }
}