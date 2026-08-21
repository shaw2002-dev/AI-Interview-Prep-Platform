import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/interview_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/interview_detail_model.dart';
import '../../widgets/ai_background.dart';

class PreviousInterviewScreen
    extends StatelessWidget {
  const PreviousInterviewScreen({
    super.key,
  });

  InterviewController get controller =>
      Get.find<InterviewController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AiBackground(
        child: SafeArea(
          child: Obx(
                () {
              final interview =
                  controller
                      .selectedInterview
                      .value;

              if (controller
                  .isDetailLoading
                  .value) {
                return const Center(
                  child:
                  CircularProgressIndicator(
                    color:
                    AppColors.primary,
                  ),
                );
              }

              if (interview == null) {
                return _buildErrorState();
              }

              return _buildContent(
                context,
                interview,
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildContent(
      BuildContext context,
      InterviewDetailModel interview,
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
            vertical: 24,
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
                    interview,
                    isMobile,
                  ),

                  const SizedBox(
                    height: 24,
                  ),

                  _buildScoreSummary(
                    interview,
                    isMobile,
                  ),

                  const SizedBox(
                    height: 24,
                  ),

                  const Text(
                    'Question Review',
                    style:
                    AppTextStyles.heading2,
                  ),

                  const SizedBox(
                    height: 14,
                  ),

                  ...interview.questions
                      .map(
                        (question) =>
                        Padding(
                          padding:
                          const EdgeInsets
                              .only(
                            bottom: 14,
                          ),
                          child:
                          _buildQuestionCard(
                            question,
                            isMobile,
                          ),
                        ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(
      InterviewDetailModel interview,
      bool isMobile,
      ) {
    return Row(
      children: [
        IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(
            Icons.arrow_back_rounded,
          ),
          style: IconButton.styleFrom(
            backgroundColor:
            Colors.white,
            foregroundColor:
            AppColors.textPrimary,
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Text(
                interview.jobRole,
                style: TextStyle(
                  fontSize:
                  isMobile ? 25 : 32,
                  fontWeight:
                  FontWeight.w800,
                  color:
                  AppColors.textPrimary,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                '${interview.difficulty} • '
                    '${_formatDate(interview.createdAt)}',
                style:
                AppTextStyles.caption,
              ),
            ],
          ),
        ),

        _buildStatusBadge(
          interview.status,
        ),
      ],
    );
  }

  Widget _buildScoreSummary(
      InterviewDetailModel interview,
      bool isMobile,
      ) {
    final totalScore =
    interview.questions.fold<int>(
      0,
          (sum, question) =>
      sum + question.score,
    );

    final maxScore =
        interview.questions.length * 100;

    final percentage =
    maxScore == 0
        ? 0.0
        : totalScore /
        maxScore *
        100;

    return Container(
      width: double.infinity,
      padding:
      EdgeInsets.all(
        isMobile ? 22 : 30,
      ),
      decoration: BoxDecoration(
        gradient:
        const LinearGradient(
          colors: [
            Color(0xFF5146D8),
            AppColors.primary,
            Color(0xFF00B8E6),
          ],
        ),
        borderRadius:
        BorderRadius.circular(
          AppDimensions
              .radiusExtraLarge,
        ),
        boxShadow: [
          BoxShadow(
            color:
            AppColors.primary
                .withValues(
              alpha: 0.18,
            ),
            blurRadius: 30,
            offset:
            const Offset(0, 14),
          ),
        ],
      ),
      child: isMobile
          ? Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          _buildPercentage(
            percentage,
          ),
          const SizedBox(
            height: 22,
          ),
          _buildScoreStats(
            totalScore,
            maxScore,
            interview,
          ),
        ],
      )
          : Row(
        children: [
          Expanded(
            child:
            _buildPercentage(
              percentage,
            ),
          ),
          _buildScoreStats(
            totalScore,
            maxScore,
            interview,
          ),
        ],
      ),
    );
  }

  Widget _buildPercentage(
      double percentage,
      ) {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        const Text(
          'INTERVIEW SCORE',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 11,
            fontWeight:
            FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),

        const SizedBox(height: 7),

        Text(
          '${percentage.toStringAsFixed(0)}%',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 48,
            fontWeight:
            FontWeight.w900,
          ),
        ),

        const SizedBox(height: 5),

        const Text(
          'Previous interview performance',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildScoreStats(
      int totalScore,
      int maxScore,
      InterviewDetailModel interview,
      ) {
    final strong =
        interview.questions
            .where(
              (q) => q.score >= 80,
        )
            .length;

    return Row(
      children: [
        _ScoreStat(
          value: '$totalScore',
          label: 'Score',
        ),
        const SizedBox(width: 28),
        _ScoreStat(
          value: '$maxScore',
          label: 'Maximum',
        ),
        const SizedBox(width: 28),
        _ScoreStat(
          value: '$strong',
          label: 'Strong',
        ),
      ],
    );
  }

  Widget _buildQuestionCard(
      InterviewQuestionResult question,
      bool isMobile,
      ) {
    return Container(
      width: double.infinity,
      padding:
      EdgeInsets.all(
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
          Row(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  color:
                  AppColors.primary
                      .withValues(
                    alpha: 0.08,
                  ),
                  borderRadius:
                  BorderRadius.circular(
                    12,
                  ),
                ),
                child: Center(
                  child: Text(
                    '${question.questionNumber}',
                    style:
                    const TextStyle(
                      color:
                      AppColors.primary,
                      fontWeight:
                      FontWeight.w800,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  question.question,
                  style: TextStyle(
                    fontSize:
                    isMobile ? 16 : 18,
                    fontWeight:
                    FontWeight.w700,
                    height: 1.4,
                    color:
                    AppColors.textPrimary,
                  ),
                ),
              ),

              const SizedBox(width: 10),

              _ScoreBadge(
                score: question.score,
              ),
            ],
          ),

          const SizedBox(height: 20),

          _buildSection(
            title: 'Your Answer',
            icon:
            Icons.person_outline_rounded,
            child: Text(
              question.answer.isEmpty
                  ? 'No answer submitted.'
                  : question.answer,
              style:
              AppTextStyles.body,
            ),
          ),

          const SizedBox(height: 16),

          _buildSection(
            title: 'Feedback',
            icon:
            Icons.auto_awesome_rounded,
            child: Text(
              question.feedback.isEmpty
                  ? 'No feedback available.'
                  : question.feedback,
              style:
              AppTextStyles.body,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding:
      const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:
        AppColors.background,
        borderRadius:
        BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 18,
                color:
                AppColors.primary,
              ),

              const SizedBox(width: 7),

              Text(
                title,
                style:
                AppTextStyles.bodyMedium,
              ),
            ],
          ),

          const SizedBox(height: 9),

          child,
        ],
      ),
    );
  }

  Widget _buildStatusBadge(
      String status,
      ) {
    final completed =
        status.toLowerCase() ==
            'completed';

    return Container(
      padding:
      const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: completed
            ? AppColors.primary
            .withValues(
          alpha: 0.08,
        )
            : Colors.orange
            .withValues(
          alpha: 0.08,
        ),
        borderRadius:
        BorderRadius.circular(30),
      ),
      child: Text(
        completed
            ? 'Completed'
            : _capitalize(status),
        style: TextStyle(
          fontSize: 11,
          fontWeight:
          FontWeight.w700,
          color: completed
              ? AppColors.primary
              : Colors.orange.shade700,
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding:
        const EdgeInsets.all(24),
        child: Column(
          mainAxisSize:
          MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 50,
              color:
              Color(0xFFD14343),
            ),

            const SizedBox(height: 14),

            const Text(
              'Interview details unavailable',
              style:
              AppTextStyles.heading3,
            ),

            const SizedBox(height: 16),

            ElevatedButton(
              onPressed: () =>
                  Get.back(),
              child: const Text(
                'Go Back',
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _scoreLabel(int score) {
    if (score >= 80) {
      return 'Strong';
    }

    if (score >= 60) {
      return 'Average';
    }

    return 'Needs improvement';
  }

  String _formatDate(
      DateTime date,
      ) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${months[date.month - 1]} '
        '${date.day}, ${date.year}';
  }

  String _capitalize(
      String value,
      ) {
    if (value.isEmpty) {
      return value;
    }

    return value[0].toUpperCase() +
        value.substring(1);
  }
}

class _ScoreStat
    extends StatelessWidget {
  final String value;
  final String label;

  const _ScoreStat({
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 23,
            fontWeight:
            FontWeight.w800,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

class _ScoreBadge
    extends StatelessWidget {
  final int score;

  const _ScoreBadge({
    required this.score,
  });

  @override
  Widget build(BuildContext context) {
    final color = score >= 80
        ? AppColors.primary
        : score >= 60
        ? const Color(0xFFD58B00)
        : const Color(0xFFD14343);

    return Container(
      padding:
      const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(
          alpha: 0.08,
        ),
        borderRadius:
        BorderRadius.circular(30),
      ),
      child: Text(
        '$score%',
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight:
          FontWeight.w800,
        ),
      ),
    );
  }
}