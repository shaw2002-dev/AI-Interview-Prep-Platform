import 'package:android_app/screens/main/app_shell.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/interview_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/interview_analytics_model.dart';
import '../../widgets/ai_background.dart';

class ProgressScreen
    extends StatefulWidget {
  const ProgressScreen({
    super.key,
  });

  @override
  State<ProgressScreen> createState() =>
      _ProgressScreenState();
}

class _ProgressScreenState
    extends State<ProgressScreen> {
  final InterviewController controller =
  Get.find<InterviewController>();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await controller.loadInterviewAnalytics();
      await controller.loadInterviewHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      selectedIndex: 2,
      child: AiBackground(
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
                      maxWidth: 1050,
                    ),
                    child: Obx(
                          () => _buildContent(
                        isMobile,
                      ),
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

  Widget _buildContent(
      bool isMobile,
      ) {
    if (controller.isAnalyticsLoading.value) {
      return _buildLoading();
    }

    if (controller.analyticsError.value
        .isNotEmpty) {
      return _buildAnalyticsError();
    }

    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        _buildHeader(isMobile),

        const SizedBox(height: 28),

        _buildOverview(isMobile),

        const SizedBox(height: 20),

        _buildTopicPerformance(isMobile),

        const SizedBox(height: 20),

        _buildInsightCard(isMobile),

        const SizedBox(height: 20),

        _buildRecentInterviews(isMobile),
      ],
    );
  }

  Widget _buildTopicPerformance(
      bool isMobile,
      ) {
    final analytics =
        controller.interviewAnalytics.value;

    if (analytics.topics.isEmpty) {
      return _buildNoDataCard();
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(
        isMobile ? 20 : 26,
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
            'Topic Performance',
            style:
            AppTextStyles.heading3,
          ),

          const SizedBox(height: 5),

          const Text(
            'See how you are performing across different interview topics.',
            style:
            AppTextStyles.caption,
          ),

          const SizedBox(height: 22),

          ...analytics.topics.map(
                (topic) {
              return Padding(
                padding:
                const EdgeInsets.only(
                  bottom: 18,
                ),
                child:
                _buildTopicPerformanceRow(
                  topic,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTopicPerformanceRow(
      TopicPerformance topic,
      ) {
    final score =
    topic.averageScore.clamp(
      0,
      100,
    );

    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                topic.topic,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight:
                  FontWeight.w700,
                  color:
                  AppColors.textPrimary,
                ),
              ),
            ),

            Text(
              '${topic.averageScore.toStringAsFixed(1)}%',
              style: const TextStyle(
                fontSize: 13,
                fontWeight:
                FontWeight.w800,
                color:
                AppColors.primary,
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        ClipRRect(
          borderRadius:
          BorderRadius.circular(20),
          child:
          LinearProgressIndicator(
            value: score / 100,
            minHeight: 8,
            backgroundColor:
            AppColors.border,
            valueColor:
            const AlwaysStoppedAnimation(
              AppColors.primary,
            ),
          ),
        ),

        const SizedBox(height: 5),

        Text(
          '${topic.questionsAnswered} questions answered',
          style:
          AppTextStyles.caption,
        ),
      ],
    );
  }

  Widget _buildHeader(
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
            backgroundColor: Colors.white,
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
                'Your Progress',
                style: TextStyle(
                  fontSize:
                  isMobile ? 27 : 34,
                  fontWeight:
                  FontWeight.w800,
                  color:
                  AppColors.textPrimary,
                ),
              ),

              const SizedBox(height: 5),

              const Text(
                'Track your interview preparation journey.',
                style:
                AppTextStyles.body,
              ),
            ],
          ),
        ),

        const Icon(
          Icons.insights_rounded,
          color: AppColors.primary,
        ),
      ],
    );
  }

  Widget _buildNoDataCard() {
    return Container(
      width: double.infinity,
      padding:
      const EdgeInsets.all(30),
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
            Icons.insights_outlined,
            size: 42,
            color: AppColors.primary,
          ),

          SizedBox(height: 12),

          Text(
            'Not enough data yet',
            style:
            AppTextStyles.heading3,
          ),

          SizedBox(height: 7),

          Text(
            'Complete an interview to start building your performance profile.',
            textAlign: TextAlign.center,
            style:
            AppTextStyles.body,
          ),
        ],
      ),
    );
  }

  Widget _buildOverview(
      bool isMobile,
      ) {
    final analytics =
        controller.interviewAnalytics.value;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(
        isMobile ? 22 : 30,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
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
            AppColors.primary.withValues(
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
          _buildAverageScore(
            analytics,
          ),
          const SizedBox(height: 24),
          _buildTopicSummary(
            analytics,
          ),
        ],
      )
          : Row(
        children: [
          Expanded(
            child:
            _buildAverageScore(
              analytics,
            ),
          ),
          _buildTopicSummary(
            analytics,
          ),
        ],
      ),
    );
  }

  Widget _buildAverageScore(
      InterviewAnalytics analytics,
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

        const SizedBox(height: 7),

        Text(
          '${analytics.overallAverage.toStringAsFixed(1)}%',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 52,
            fontWeight: FontWeight.w900,
          ),
        ),

        const SizedBox(height: 6),

        const Text(
          'Average performance across your completed interview questions.',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 12,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _buildTopicSummary(
      InterviewAnalytics analytics,
      ) {
    return Row(
      children: [
        _TopicSummaryItem(
          title: 'Strongest',
          value:
          analytics.strongestTopic ??
              '—',
          icon:
          Icons.trending_up_rounded,
        ),

        const SizedBox(width: 28),

        _TopicSummaryItem(
          title: 'Needs Work',
          value:
          analytics.weakestTopic ??
              '—',
          icon:
          Icons.track_changes_rounded,
        ),
      ],
    );
  }

  Widget _buildStats(
      dynamic analytics,
      ) {
    return Row(
      children: [
        _ProgressStat(
          value:
          '${analytics.totalInterviews}',
          label: 'Interviews',
        ),
        const SizedBox(width: 28),
        _ProgressStat(
          value:
          analytics.bestScore == 0
              ? '—'
              : '${analytics.bestScore}%',
          label: 'Best Score',
        ),
      ],
    );
  }

  Widget _buildPracticeActivity(
      bool isMobile,
      ) {
    return Container(
      width: double.infinity,
      padding:
      EdgeInsets.all(
        isMobile ? 20 : 26,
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
            'Practice Activity',
            style:
            AppTextStyles.heading3,
          ),

          const SizedBox(height: 6),

          const Text(
            'Your interview activity over time.',
            style:
            AppTextStyles.caption,
          ),

          const SizedBox(height: 24),

          _buildActivityBars(),
        ],
      ),
    );
  }

  Widget _buildActivityBars() {
    final interviews =
        controller.interviewHistory.length;

    final values = [
      interviews > 0 ? 1.0 : 0.1,
      interviews > 1 ? 0.8 : 0.1,
      interviews > 2 ? 0.65 : 0.1,
      interviews > 3 ? 0.9 : 0.1,
      interviews > 4 ? 0.75 : 0.1,
      interviews > 5 ? 0.95 : 0.1,
      interviews > 6 ? 0.85 : 0.1,
    ];

    return SizedBox(
      height: 150,
      child: Row(
        crossAxisAlignment:
        CrossAxisAlignment.end,
        mainAxisAlignment:
        MainAxisAlignment.spaceBetween,
        children: List.generate(
          values.length,
              (index) {
            return Column(
              mainAxisAlignment:
              MainAxisAlignment.end,
              children: [
                AnimatedContainer(
                  duration:
                  const Duration(
                    milliseconds: 400,
                  ),
                  width: 24,
                  height:
                  110 * values[index],
                  decoration: BoxDecoration(
                    gradient:
                    const LinearGradient(
                      begin:
                      Alignment.bottomCenter,
                      end:
                      Alignment.topCenter,
                      colors: [
                        AppColors.primary,
                        AppColors.accent,
                      ],
                    ),
                    borderRadius:
                    BorderRadius.circular(
                      8,
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'W${index + 1}',
                  style:
                  AppTextStyles.caption,
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildInsightCard(
      bool isMobile,
      ) {
    final analytics =
        controller.interviewAnalytics.value;

    if (analytics.topics.isEmpty) {
      return _buildNoDataCard();
    }

    return Container(
      width: double.infinity,
      padding:
      EdgeInsets.all(
        isMobile ? 20 : 26,
      ),
      decoration: BoxDecoration(
        color:
        AppColors.primary.withValues(
          alpha: 0.05,
        ),
        borderRadius:
        BorderRadius.circular(
          AppDimensions.radiusLarge,
        ),
        border: Border.all(
          color:
          AppColors.primary.withValues(
            alpha: 0.12,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius:
              BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color:
              AppColors.primary,
            ),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                const Text(
                  'Performance Insight',
                  style:
                  AppTextStyles.bodyMedium,
                ),

                const SizedBox(height: 6),

                Text(
                  _buildPerformanceInsight(analytics),
                  style: AppTextStyles.body,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _buildPerformanceInsight(
      InterviewAnalytics analytics,
      ) {
    final strongest = analytics.strongestTopic;
    final weakest = analytics.weakestTopic;

    if (strongest == null || weakest == null) {
      return 'Complete more interviews to get personalized performance insights.';
    }

    if (strongest == weakest) {
      return 'Your performance is currently consistent across the topics you have practiced.';
    }

    return 'You are performing strongest in $strongest. '
        'Spend some additional practice time on $weakest '
        'to strengthen your overall preparation.';
  }

  Widget _buildRecentInterviews(
      bool isMobile,
      ) {
    final interviews =
    controller.interviewHistory
        .take(3)
        .toList();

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
            children: [
              const Expanded(
                child: Text(
                  'Recent Interviews',
                  style:
                  AppTextStyles.heading3,
                ),
              ),

              TextButton(
                onPressed: () {
                  Get.toNamed(
                    '/interview-history',
                  );
                },
                child: const Text(
                  'View all',
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          if (interviews.isEmpty)
            const Padding(
              padding:
              EdgeInsets.symmetric(
                vertical: 20,
              ),
              child: Center(
                child: Text(
                  'No interview activity yet.',
                  style:
                  AppTextStyles.caption,
                ),
              ),
            )
          else
            ...interviews.map(
                  (interview) {
                return ListTile(
                  contentPadding:
                  EdgeInsets.zero,
                  leading: Container(
                    height: 40,
                    width: 40,
                    decoration:
                    BoxDecoration(
                      color:
                      AppColors.primary
                          .withValues(
                        alpha: 0.08,
                      ),
                      borderRadius:
                      BorderRadius
                          .circular(
                        12,
                      ),
                    ),
                    child: const Icon(
                      Icons
                          .psychology_rounded,
                      color:
                      AppColors.primary,
                    ),
                  ),
                  title: Text(
                    interview.jobRole,
                    style:
                    const TextStyle(
                      fontWeight:
                      FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    '${interview.difficulty} • '
                        '${interview.totalQuestions} questions • '
                        '${_formatInterviewDate(interview.createdAt)}',
                  ),
                  trailing:
                  const Icon(
                    Icons
                        .arrow_forward_ios_rounded,
                    size: 15,
                  ),
                  onTap: () {
                    Get.toNamed(
                      '/interview-history',
                    );
                  },
                );
              },
            ),
        ],
      ),
    );
  }

  String _formatInterviewDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 1) {
      return 'Just now';
    }

    if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    }

    if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    }

    if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    }

    return '${date.day}/${date.month}/${date.year}';
  }

  Widget _buildAnalyticsError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 64,
              width: 64,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1F1),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                size: 32,
                color: Color(0xFFD14343),
              ),
            ),

            const SizedBox(height: 18),

            const Text(
              'Unable to load your progress',
              textAlign: TextAlign.center,
              style: AppTextStyles.heading3,
            ),

            const SizedBox(height: 8),

            Text(
              controller.analyticsError.value,
              textAlign: TextAlign.center,
              style: AppTextStyles.body,
            ),

            const SizedBox(height: 20),

            OutlinedButton.icon(
              onPressed: () {
                controller.loadInterviewAnalytics();
              },
              icon: const Icon(
                Icons.refresh_rounded,
              ),
              label: const Text(
                'Try Again',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return const Center(
      child:
      CircularProgressIndicator(
        color: AppColors.primary,
      ),
    );
  }
}

class _ProgressStat
    extends StatelessWidget {
  final String value;
  final String label;

  const _ProgressStat({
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
            fontSize: 25,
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

class _TopicSummaryItem
    extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _TopicSummaryItem({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: Colors.white,
          size: 22,
        ),

        const SizedBox(height: 8),

        Text(
          title,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
          ),
        ),

        const SizedBox(height: 3),

        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight:
            FontWeight.w800,
          ),
        ),
      ],
    );
  }
}