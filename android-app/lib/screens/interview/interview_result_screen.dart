import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:get/get.dart';

import '../../controllers/interview_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../widgets/ai_background.dart';

class InterviewResultScreen extends StatelessWidget {
  const InterviewResultScreen({
    super.key,
  });

  InterviewController get controller =>
      Get.find<InterviewController>();

  String _getScoreMessage(double percentage) {
    if (percentage >= 90) {
      return 'Outstanding performance!';
    }

    if (percentage >= 80) {
      return 'Great job! You are on the right track.';
    }

    if (percentage >= 70) {
      return 'Good work! There is room to improve.';
    }

    if (percentage >= 60) {
      return 'You are making progress.';
    }

    return 'Keep practicing. You will improve.';
  }

  IconData _getScoreIcon(double percentage) {
    if (percentage >= 90) {
      return Icons.emoji_events_rounded;
    }

    if (percentage >= 70) {
      return Icons.auto_awesome_rounded;
    }

    return Icons.trending_up_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final result =
        controller.completionResult.value;

    if (result == null) {
      return Scaffold(
        body: Center(
          child: ElevatedButton(
            onPressed: () => Get.back(),
            child: const Text(
              'Return to Interview',
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: AiBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context,
                constraints,) {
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
                      maxWidth: 900,
                    ),
                    child: Column(
                      children: [
                        _buildTopBar(),

                        const SizedBox(
                          height: 30,
                        ),

                        _buildCelebrationHeader(
                          isMobile,
                          result.percentage,
                        ),

                        const SizedBox(
                          height: 24,
                        ),

                        _buildScoreCard(
                          result.percentage,
                          isMobile,
                        ),

                        const SizedBox(
                          height: 18,
                        ),

                        _buildStats(
                          result,
                          isMobile,
                        ),

                        const SizedBox(
                          height: 18,
                        ),

                        _buildFeedbackCard(
                          result.overallFeedback,
                          isMobile,
                        ),

                        const SizedBox(
                          height: 24,
                        ),

                        _buildActions(
                          isMobile,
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

  Widget _buildTopBar() {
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

        const Text(
          'Interview Result',
          style: AppTextStyles.heading3,
        ),
      ],
    );
  }

  Widget _buildCelebrationHeader(bool isMobile,
      double percentage,) {
    return Column(
      children: [
        Container(
          height: isMobile ? 64 : 76,
          width: isMobile ? 64 : 76,
          decoration: BoxDecoration(
            gradient:
            const LinearGradient(
              colors: [
                AppColors.primary,
                AppColors.accent,
              ],
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color:
                AppColors.primary
                    .withValues(
                  alpha: 0.20,
                ),
                blurRadius: 25,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Icon(
            _getScoreIcon(percentage),
            color: Colors.white,
            size: isMobile ? 30 : 36,
          ),
        ),

        const SizedBox(height: 18),

        Text(
          'Interview completed!',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: isMobile ? 26 : 34,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          _getScoreMessage(percentage),
          textAlign: TextAlign.center,
          style: AppTextStyles.body,
        ),
      ],
    );
  }

  Widget _buildScoreCard(double percentage,
      bool isMobile,) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        vertical: isMobile ? 28 : 38,
        horizontal: 24,
      ),
      decoration: BoxDecoration(
        gradient:
        const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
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
        boxShadow: [
          BoxShadow(
            color:
            AppColors.primary
                .withValues(
              alpha: 0.20,
            ),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            'YOUR SCORE',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            '${percentage.toStringAsFixed(0)}%',
            style: TextStyle(
              color: Colors.white,
              fontSize: isMobile ? 52 : 70,
              fontWeight: FontWeight.w900,
              height: 1,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Interview performance',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStats(dynamic result,
      bool isMobile,) {
    final stats = [
      _ResultStat(
        icon: Icons.analytics_outlined,
        value:
        '${result.totalScore}',
        label: 'Score earned',
      ),
      _ResultStat(
        icon: Icons.stars_outlined,
        value:
        '${result.maxScore}',
        label: 'Maximum score',
      ),
    ];

    return Row(
      children: stats.map(
            (stat) {
          return Expanded(
            child: Container(
              margin:
              const EdgeInsets.symmetric(
                horizontal: 5,
              ),
              padding:
              EdgeInsets.all(
                isMobile ? 16 : 20,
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
                children: [
                  Icon(
                    stat.icon,
                    color:
                    AppColors.primary,
                    size: 24,
                  ),

                  const SizedBox(
                    height: 10,
                  ),

                  Text(
                    stat.value,
                    style:
                    AppTextStyles.heading2,
                  ),

                  const SizedBox(
                    height: 3,
                  ),

                  Text(
                    stat.label,
                    textAlign:
                    TextAlign.center,
                    style:
                    AppTextStyles.caption,
                  ),
                ],
              ),
            ),
          );
        },
      ).toList(),
    );
  }

  Widget _buildReportButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton.icon(
        onPressed: () {
          Get.toNamed(
            '/interview-report',
          );
        },
        icon: const Icon(
          Icons.article_outlined,
        ),
        label: const Text(
          'View Detailed Report',
        ),
      ),
    );
  }


  Widget _buildFeedbackCard(
      String feedback,
      bool isMobile,
      ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 20 : 26),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(
          AppDimensions.radiusLarge,
        ),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(
                    alpha: 0.08,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'AI Feedback',
                style: AppTextStyles.heading3,
              ),
            ],
          ),

          const SizedBox(height: 18),

          MarkdownBody(
            data: feedback,
            selectable: true,
            styleSheet: MarkdownStyleSheet(
              p: AppTextStyles.body.copyWith(
                height: 1.7,
              ),
              h1: AppTextStyles.heading2,
              h2: AppTextStyles.heading3,
              h3: AppTextStyles.heading3.copyWith(
                fontSize: 17,
              ),
              strong: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
              listBullet: AppTextStyles.body,
              blockquote: AppTextStyles.body.copyWith(
                color: AppColors.textSecondary,
              ),
              horizontalRuleDecoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: AppColors.border,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions(bool isMobile,) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton.icon(
            onPressed: () {
              Get.toNamed(
                '/interview-report',
              );
            },
            icon: const Icon(
              Icons.article_outlined,
            ),
            label: const Text(
              'View Detailed Report',
            ),
          ),
        ),

        const SizedBox(height: 12),

        SizedBox(
          width: double.infinity,
          height: 52,
          child: OutlinedButton.icon(
            onPressed: () {
              controller.resetInterview();

              Get.offNamed(
                '/interview-setup',
              );
            },
            icon: const Icon(
              Icons.refresh_rounded,
            ),
            label: const Text(
              'Practice Again',
            ),
          ),
        ),

        const SizedBox(height: 12),

        TextButton.icon(
          onPressed: () {
            controller.resetInterview();

            Get.offAllNamed(
              '/home',
            );
          },
          icon: const Icon(
            Icons.dashboard_outlined,
          ),
          label: const Text(
            'Back to Dashboard',
          ),
        ),
      ],
    );
  }
}

class _ResultStat {
  final IconData icon;
  final String value;
  final String label;

  const _ResultStat({
    required this.icon,
    required this.value,
    required this.label,
  });
}
