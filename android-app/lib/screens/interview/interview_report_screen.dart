import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/interview_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/interview_report_model.dart';
import '../../widgets/ai_background.dart';

class InterviewReportScreen
    extends StatelessWidget {
  const InterviewReportScreen({
    super.key,
  });

  InterviewController get controller =>
      Get.find<InterviewController>();

  @override
  Widget build(BuildContext context) {
    final report =
        controller.interviewReport;

    return Scaffold(
      body: AiBackground(
        child: SafeArea(
          child: LayoutBuilder(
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
                        _buildHeader(),

                        const SizedBox(
                          height: 24,
                        ),

                        _buildOverview(
                          isMobile,
                          report,
                        ),

                        const SizedBox(
                          height: 24,
                        ),

                        if (report.isEmpty)
                          _buildEmptyState()
                        else
                          ...List.generate(
                            report.length,
                                (index) {
                              return Padding(
                                padding:
                                const EdgeInsets
                                    .only(
                                  bottom: 16,
                                ),
                                child:
                                _buildQuestionReport(
                                  context,
                                  report[index],
                                  index,
                                  isMobile,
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
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        IconButton(
          onPressed: () {
            Get.offAllNamed('/home');
          },
          icon: const Icon(
            Icons.arrow_back_rounded,
          ),
          style: IconButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor:
            AppColors.textPrimary,
          ),
        ),

        const SizedBox(width: 12),

        const Expanded(
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Text(
                'Detailed Report',
                style:
                AppTextStyles.heading2,
              ),
              SizedBox(height: 3),
              Text(
                'Review your answers and feedback.',
                style:
                AppTextStyles.caption,
              ),
            ],
          ),
        ),

        const Icon(
          Icons.analytics_outlined,
          color: AppColors.primary,
        ),
      ],
    );
  }

  Widget _buildOverview(
      bool isMobile,
      List<InterviewReportItem> report,
      ) {
    final totalScore =
    report.fold<int>(
      0,
          (sum, item) =>
      sum + item.evaluation.score,
    );

    final maxScore =
        report.length * 100;

    final percentage = maxScore == 0
        ? 0.0
        : totalScore / maxScore * 100;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(
        isMobile ? 20 : 26,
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
          AppDimensions.radiusExtraLarge,
        ),
      ),
      child: isMobile
          ? Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          _buildOverviewScore(
            percentage,
          ),
          const SizedBox(height: 20),
          _buildOverviewStats(
            report,
          ),
        ],
      )
          : Row(
        children: [
          Expanded(
            child:
            _buildOverviewScore(
              percentage,
            ),
          ),
          _buildOverviewStats(
            report,
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewScore(
      double percentage,
      ) {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        const Text(
          'OVERALL PERFORMANCE',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          '${percentage.toStringAsFixed(0)}%',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 46,
            fontWeight: FontWeight.w900,
          ),
        ),

        const SizedBox(height: 4),

        const Text(
          'Based on your evaluated answers',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildOverviewStats(
      List<InterviewReportItem> report,
      ) {
    final strongAnswers =
        report.where(
              (item) =>
          item.evaluation.score >= 80,
        ).length;

    final improvementAnswers =
        report.where(
              (item) =>
          item.evaluation.score < 70,
        ).length;

    return Row(
      children: [
        _OverviewStat(
          value: '${report.length}',
          label: 'Answered',
        ),
        const SizedBox(width: 24),
        _OverviewStat(
          value: '$strongAnswers',
          label: 'Strong',
        ),
        const SizedBox(width: 24),
        _OverviewStat(
          value: '$improvementAnswers',
          label: 'Improve',
        ),
      ],
    );
  }

  Widget _buildQuestionReport(
      BuildContext context,
      InterviewReportItem item,
      int index,
      bool isMobile,
      ) {
    final score =
        item.evaluation.score;

    return Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(
          AppDimensions.radiusLarge,
        ),
        clipBehavior: Clip.antiAlias,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(
              AppDimensions.radiusLarge,
            ),
            border: Border.all(
              color: AppColors.border,
            ),
          ),
          child: Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
        ),
        child: ExpansionTile(
          tilePadding:
          EdgeInsets.symmetric(
            horizontal:
            isMobile ? 16 : 22,
            vertical: 8,
          ),
          childrenPadding:
          EdgeInsets.fromLTRB(
            isMobile ? 16 : 22,
            0,
            isMobile ? 16 : 22,
            22,
          ),
          leading: Container(
            height: 42,
            width: 42,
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
                '${index + 1}',
                style: const TextStyle(
                  color:
                  AppColors.primary,
                  fontWeight:
                  FontWeight.w800,
                ),
              ),
            ),
          ),
          title: Text(
            item.question.topic,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color:
              AppColors.textPrimary,
            ),
          ),
          subtitle: Padding(
            padding:
            const EdgeInsets.only(
              top: 5,
            ),
            child: Text(
              _scoreLabel(score),
              style: TextStyle(
                color: _scoreColor(score),
                fontWeight:
                FontWeight.w600,
              ),
            ),
          ),
          trailing: _ScoreBadge(
            score: score,
          ),
          children: [
            _buildQuestionContent(
              item,
              isMobile,
            ),
          ],
        ),
      ),
        )
    );
  }

  Widget _buildQuestionContent(
      InterviewReportItem item,
      bool isMobile,
      ) {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        const Divider(
          height: 1,
        ),

        const SizedBox(height: 20),

        const Text(
          'Question',
          style: AppTextStyles.bodyMedium,
        ),

        const SizedBox(height: 7),

        Text(
          item.question.question,
          style: AppTextStyles.body,
        ),

        const SizedBox(height: 20),

        const Text(
          'Your answer',
          style: AppTextStyles.bodyMedium,
        ),

        const SizedBox(height: 7),

        Container(
          width: double.infinity,
          padding:
          const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color:
            AppColors.background,
            borderRadius:
            BorderRadius.circular(14),
          ),
          child: Text(
            item.answer.isEmpty
                ? 'No answer submitted.'
                : item.answer,
            style: AppTextStyles.body,
          ),
        ),

        const SizedBox(height: 20),

        const Text(
          'Feedback',
          style: AppTextStyles.bodyMedium,
        ),

        const SizedBox(height: 7),

        Container(
          width: double.infinity,
          padding:
          const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color:
            AppColors.primary
                .withValues(
              alpha: 0.05,
            ),
            borderRadius:
            BorderRadius.circular(14),
            border: Border.all(
              color:
              AppColors.primary
                  .withValues(
                alpha: 0.10,
              ),
            ),
          ),
          child: Row(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.auto_awesome_rounded,
                size: 20,
                color:
                AppColors.primary,
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Text(
                  item.evaluation.feedback,
                  style:
                  AppTextStyles.body,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding:
      const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
        BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.article_outlined,
            size: 48,
            color: AppColors.primary,
          ),

          SizedBox(height: 14),

          Text(
            'No detailed report available.',
            style: AppTextStyles.heading3,
          ),

          SizedBox(height: 6),

          Text(
            'Complete an evaluated interview to see your detailed performance.',
            textAlign: TextAlign.center,
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }

  String _scoreLabel(int score) {
    if (score >= 90) {
      return 'Excellent';
    }

    if (score >= 80) {
      return 'Strong answer';
    }

    if (score >= 70) {
      return 'Good answer';
    }

    if (score >= 60) {
      return 'Needs improvement';
    }

    return 'Keep practicing';
  }

  Color _scoreColor(int score) {
    if (score >= 80) {
      return AppColors.primary;
    }

    if (score >= 60) {
      return const Color(0xFFD58B00);
    }

    return const Color(0xFFD14343);
  }
}

class _OverviewStat extends StatelessWidget {
  final String value;
  final String label;

  const _OverviewStat({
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
            fontSize: 24,
            fontWeight: FontWeight.w800,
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

class _ScoreBadge extends StatelessWidget {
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
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}