import 'package:android_app/screens/main/app_shell.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/dashboard_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/dashboard_model.dart';
import '../../controllers/interview_controller.dart';
import '../../widgets/ai_background.dart';
import '../controllers/recommendation_controller.dart';
import '../models/recommendation_model.dart';
import '../widgets/dashboard_skeleton.dart';
import '../widgets/performance_chart.dart';

class DashboardScreen extends StatelessWidget {
  DashboardScreen({super.key});

  final DashboardController controller =
  Get.find<DashboardController>();

  final InterviewController interviewController =
  Get.find<InterviewController>();

  final RecommendationController recommendationController =
  Get.find<RecommendationController>();

  @override
  Widget build(BuildContext context) {
    return AppShell(
      selectedIndex: 0,
      child: AiBackground(
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: controller.refreshDashboard,
            child: Obx(
                  () {
                    if (controller.isLoading.value &&
                        controller.dashboard.value == null) {
                      return const DashboardSkeleton();
                    }

                if (controller.errorMessage.value.isNotEmpty &&
                    controller.dashboard.value == null) {
                  return _buildErrorState();
                }

                final data = controller.dashboard.value;

                if (data == null) {
                  return _buildEmptyState();
                }

                return _buildDashboard(
                  context,
                  data,
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDashboard(
      BuildContext context,
      DashboardModel data,
      ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1000;

        final horizontalPadding =
        constraints.maxWidth < 600
            ? 20.0
            : constraints.maxWidth < 1000
            ? 40.0
            : 70.0;

        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: 28,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppDimensions.maxContentWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTopBar(context),

                  const SizedBox(height: 32),

                  _buildHeroCard(context),

                  const SizedBox(height: 16),

                  Obx(() {
                    if (!Get.find<DashboardController>()
                        .hasActiveInterview.value) {
                      return const SizedBox.shrink();
                    }

                    return _buildResumeInterviewCard();
                  }),

                  const SizedBox(height: 24),

                  _buildStats(
                    context,
                    data,
                    isDesktop,
                  ),

                  const SizedBox(height: 24),

                  _buildRecommendationsSection(),

                  const SizedBox(height: 24),

                  _buildResumePreparationCard(),

                  const SizedBox(height: 16),

                  _buildTargetedInterviewCard(),

                  const SizedBox(height: 24),

                  if (isDesktop)
                    _buildDesktopContent(
                      context,
                      data,
                    )
                  else
                    _buildMobileContent(
                      context,
                      data,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Text(
                'AI Interview Prep',
                style: AppTextStyles.heading2.copyWith(
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(height: 5),

              const Text(
                'Your interview journey',
                style: AppTextStyles.body,
              ),
            ],
          ),
        ),

        Container(
          height: 46,
          width: 46,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(
              AppDimensions.radiusMedium,
            ),
            border: Border.all(
              color: AppColors.border,
            ),
          ),
          child: GestureDetector(
            onTap: () {
              Get.toNamed('/profile');
            },
            child: const Icon(
              Icons.person_outline_rounded,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeroCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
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
        borderRadius: BorderRadius.circular(
          AppDimensions.radiusExtraLarge,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(
              alpha: 0.22,
            ),
            blurRadius: 35,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -35,
            top: -50,
            child: Container(
              height: 170,
              width: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(
                    alpha: 0.08,
                  ),
                  width: 25,
                ),
              ),
            ),
          ),

          Positioned(
            right: 35,
            bottom: -60,
            child: Container(
              height: 110,
              width: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(
                    alpha: 0.07,
                  ),
                  width: 18,
                ),
              ),
            ),
          ),

          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 650;

              final content = Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(
                        alpha: 0.14,
                      ),
                      borderRadius:
                      BorderRadius.circular(30),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.auto_awesome_rounded,
                          size: 16,
                          color: Colors.white,
                        ),
                        SizedBox(width: 7),
                        Text(
                          'AI INTERVIEW COACH',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  Text(
                    'Turn practice into\ninterview confidence.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isWide ? 34 : 28,
                      fontWeight: FontWeight.w800,
                      height: 1.08,
                    ),
                  ),

                  const SizedBox(height: 12),

                  const SizedBox(
                    width: 500,
                    child: Text(
                      'Practice realistic interviews, track your performance, and identify where you can improve.',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  ElevatedButton.icon(
                    onPressed: () {
                      Get.toNamed('/interview-setup');
                    },
                    icon: const Icon(
                      Icons.play_arrow_rounded,
                    ),
                    label: const Text(
                      'Start Interview',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor:
                      AppColors.primary,
                      minimumSize: const Size(
                        180,
                        50,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(
                          14,
                        ),
                      ),
                    ),
                  ),
                ],
              );

              if (isWide) {
                return SizedBox(
                  width: constraints.maxWidth * 0.72,
                  child: content,
                );
              }

              return content;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStats(
      BuildContext context,
      DashboardModel data,
      bool isDesktop,
      ) {
    final stats = [
      _StatData(
        title: 'Total Interviews',
        value: '${data.totalInterviews}',
        icon: Icons.mic_none_rounded,
      ),

      _StatData(
        title: 'Completed',
        value: '${data.completedInterviews}',
        icon: Icons.check_circle_outline_rounded,
      ),

      _StatData(
        title: 'Average Score',
        value: '${data.averageScore.toStringAsFixed(1)}%',
        icon: Icons.analytics_outlined,
      ),

      _StatData(
        title: 'Best Score',
        value: '${data.bestScore.toStringAsFixed(1)}%',
        icon: Icons.emoji_events_outlined,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 800
            ? 4
            : constraints.maxWidth >= 500
            ? 2
            : 1;

        final itemWidth =
            (constraints.maxWidth -
                ((columns - 1) * 12)) /
                columns;

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: stats.map(
                (stat) {
              return SizedBox(
                width: itemWidth,
                child: _buildStatCard(stat),
              );
            },
          ).toList(),
        );
      },
    );
  }

  Widget _buildInsights(DashboardModel data) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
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
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          const Text(
            'Your Practice Insights',
            style: AppTextStyles.heading3,
          ),

          const SizedBox(height: 6),

          const Text(
            'A quick look at your interview activity.',
            style: AppTextStyles.caption,
          ),

          const SizedBox(height: 20),

          LayoutBuilder(
            builder: (context, constraints) {
              final isMobile = constraints.maxWidth < 600;

              if (isMobile) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInsightItem(
                      icon: Icons.track_changes_rounded,
                      value: '${data.targetedInterviews}',
                      label: 'Targeted Interviews',
                    ),

                    const SizedBox(height: 18),

                    _buildInsightItem(
                      icon: Icons.description_outlined,
                      value: '${data.resumeBasedInterviews}',
                      label: 'Resume-based',
                    ),
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(
                    child: _buildInsightItem(
                      icon: Icons.quiz_outlined,
                      value: '${data.totalQuestionsAnswered}',
                      label: 'Questions answered',
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: _buildInsightItem(
                      icon: Icons.description_outlined,
                      value: '${data.resumeBasedInterviews}',
                      label: 'Resume-based',
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildInsightItem({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(
          AppDimensions.radiusMedium,
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(
                alpha: 0.08,
              ),
              borderRadius: BorderRadius.circular(
                12,
              ),
            ),
            child: Icon(
              icon,
              color: AppColors.primary,
              size: 20,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: AppTextStyles.heading3,
                ),

                const SizedBox(height: 3),

                Text(
                  label,
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationsSection() {
    return Obx(() {
      if (recommendationController.isLoading.value) {
        return _buildRecommendationLoading();
      }

      if (recommendationController.errorMessage.isNotEmpty) {
        return _buildRecommendationError();
      }

      if (recommendationController.recommendations.isEmpty) {
        return _buildNoRecommendations();
      }

      return _buildRecommendationList();
    });
  }

  Widget _buildRecommendationLoading() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: const Row(
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
            ),
          ),
          SizedBox(width: 14),
          Text(
            'Finding areas you can improve...',
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationList() {
    return Obx(() {
      // Copy recommendations so the original list remains unchanged.
      final recommendations = [
        ...recommendationController.recommendations,
      ];

      // Show the lowest-scoring topics first.
      recommendations.sort(
            (a, b) => a.score.compareTo(b.score),
      );

      const int initialLimit = 3;

      final showAll =
          recommendationController.showAllRecommendations.value;

      final visibleRecommendations = showAll
          ? recommendations
          : recommendations.take(initialLimit).toList();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recommended for you',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Focus on the areas that need the most attention.',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textMuted,
            ),
          ),

          const SizedBox(height: 16),

          ...visibleRecommendations.map(
                (recommendation) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildRecommendationCard(recommendation),
            ),
          ),

          if (recommendations.length > initialLimit)
            Center(
              child: TextButton.icon(
                onPressed: () {
                  recommendationController
                      .showAllRecommendations
                      .toggle();
                },
                icon: Icon(
                  showAll
                      ? Icons.expand_less
                      : Icons.expand_more,
                ),
                label: Text(
                  showAll
                      ? 'Show Less'
                      : 'View All (${recommendations.length})',
                ),
              ),
            ),
        ],
      );
    });
  }

  Widget _buildRecommendationCard(
      RecommendationModel recommendation,
      ) {
    final isHigh =
        recommendation.priority.toLowerCase() ==
            'high';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isHigh
              ? const Color(0xFFFFDADA)
              : const Color(0xFFFFE6C2),
        ),
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  borderRadius:
                  BorderRadius.circular(14),
                  color: isHigh
                      ? const Color(0xFFFFEEEE)
                      : const Color(0xFFFFF5E8),
                ),
                child: Icon(
                  isHigh
                      ? Icons.priority_high_rounded
                      : Icons.trending_up_rounded,
                  size: 20,
                  color: isHigh
                      ? const Color(0xFFD14343)
                      : const Color(0xFFD88A20),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  recommendation.topic,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),

              _buildPriorityBadge(
                recommendation.priority,
                isHigh,
              ),
            ],
          ),

          const SizedBox(height: 18),

          Row(
            children: [
              const Text(
                'Current score',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),

              const Spacer(),

              Text(
                '${recommendation.score.toStringAsFixed(0)}%',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          ClipRRect(
            borderRadius:
            BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value:
              (recommendation.score / 100)
                  .clamp(0.0, 1.0),
              minHeight: 7,
              backgroundColor:
              const Color(0xFFF0F1F5),
            ),
          ),

          const SizedBox(height: 14),

          Text(
            recommendation.message,
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriorityBadge(
      String priority,
      bool isHigh,
      ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: isHigh
            ? const Color(0xFFFFEEEE)
            : const Color(0xFFFFF4E5),
        borderRadius:
        BorderRadius.circular(20),
      ),
      child: Text(
        priority.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
          color: isHigh
              ? const Color(0xFFD14343)
              : const Color(0xFFD88A20),
        ),
      ),
    );
  }

  Widget _buildNoRecommendations() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
        BorderRadius.circular(22),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.auto_awesome_rounded,
            size: 32,
          ),

          SizedBox(height: 12),

          Text(
            'You’re doing great!',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),

          SizedBox(height: 6),

          Text(
            'No weak areas need attention right now.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationError() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
        BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.cloud_off_rounded,
          ),

          const SizedBox(width: 12),

          const Expanded(
            child: Text(
              'Recommendations are temporarily unavailable.',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ),

          IconButton(
            onPressed:
            recommendationController
                .loadRecommendations,
            icon: const Icon(
              Icons.refresh_rounded,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(_StatData stat) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(
          AppDimensions.radiusLarge,
        ),
        border: Border.all(
          color: AppColors.border,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: 0.025,
            ),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primary.withValues(
                    alpha: 0.12,
                  ),
                  AppColors.accent.withValues(
                    alpha: 0.08,
                  ),
                ],
              ),
              borderRadius: BorderRadius.circular(
                12,
              ),
            ),
            child: Icon(
              stat.icon,
              color: AppColors.primary,
              size: 21,
            ),
          ),

          const SizedBox(height: 18),

          Text(
            stat.value,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            stat.title,
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopContent(
      BuildContext context,
      DashboardModel data,
      ) {
    return Row(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        // Left column
        Expanded(
          flex: 3,
          child: Column(
            children: [
              _buildPerformanceCard(data),

              const SizedBox(height: 20),

              _buildInsights(data),
            ],
          ),
        ),

        const SizedBox(width: 20),

        // Right column
        Expanded(
          flex: 2,
          child: _buildRecentInterviews(data),
        ),
      ],
    );
  }

  Widget _buildMobileContent(
      BuildContext context,
      DashboardModel data,
      ) {
    return Column(
      children: [
        _buildPerformanceCard(data),

        const SizedBox(height: 20),

        _buildRecentInterviews(data),

        const SizedBox(height: 20),

        _buildInsights(data),
      ],
    );
  }

  Widget _buildPerformanceCard(
      DashboardModel data,
      ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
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
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          const Text(
            'Performance Trend',
            style: AppTextStyles.heading3,
          ),

          const SizedBox(height: 6),

          const Text(
            'Your completed interview scores',
            style: AppTextStyles.caption,
          ),

          const SizedBox(height: 24),

          _buildPerformanceChart(
            data.performanceTrend,
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceChart(
      List<PerformancePoint> points,
      ) {
    // Sort by completion date: oldest to newest.
    final sortedPoints = [...points]
      ..sort(
            (a, b) => a.completedAt.compareTo(b.completedAt),
      );

    // Keep only the latest 10 interviews.
    final lastTenPoints = sortedPoints.length > 10
        ? sortedPoints.sublist(sortedPoints.length - 10)
        : sortedPoints;

    return PerformanceChart(
      points: lastTenPoints,
    );
  }

  Widget _buildRecentInterviews(
      DashboardModel data,
      ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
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
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Your Progress',
                  style: AppTextStyles.heading3,
                ),
              ),

              TextButton(
                onPressed: () {
                  Get.toNamed('/progress');
                },
                child: const Text(
                  'View Progress',
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          const Text(
            'Your latest practice sessions',
            style: AppTextStyles.caption,
          ),

          const SizedBox(height: 18),

          if (data.recentInterviews.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(
                vertical: 24,
              ),
              child: Center(
                child: Text(
                  'No interviews yet.',
                  style: AppTextStyles.body,
                ),
              ),
            )
          else
            ...data.recentInterviews.map(
              _buildInterviewItem,
            ),
        ],
      ),
    );
  }


  Widget _buildResumePreparationCard() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(
          AppDimensions.radiusLarge,
        ),
        onTap: () {
          Get.toNamed('/resume-prep');
        },
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(
              AppDimensions.radiusLarge,
            ),
            border: Border.all(
              color: AppColors.border,
            ),
          ),
          child: Row(
            children: [
              Container(
                height: 52,
                width: 52,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(
                    alpha: 0.08,
                  ),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.description_rounded,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 15),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Resume-Based Preparation',
                      style: AppTextStyles.bodyMedium,
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Prepare questions based on your resume, skills and projects.',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 17,
              ),
            ],
          ),
        ),
      ),
    );
  }



  Widget _buildResumeInterviewCard() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(
          AppDimensions.radiusLarge,
        ),
        onTap: () {
          Get.toNamed('/interview');
        },
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(
              AppDimensions.radiusLarge,
            ),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            children: [
              Container(
                height: 52,
                width: 52,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.play_circle_outline_rounded,
                  color: AppColors.primary,
                  size: 28,
                ),
              ),
              const SizedBox(width: 15),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Resume Interview',
                      style: AppTextStyles.bodyMedium,
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Continue your unfinished interview from where you left off.',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 17,
              ),
            ],
          ),
        ),
      ),
    );
  }



  Widget _buildTargetedInterviewCard() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(
          AppDimensions.radiusLarge,
        ),
        onTap: () {
          Get.toNamed('/targeted-interview');
        },
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(
              AppDimensions.radiusLarge,
            ),
            border: Border.all(
              color: AppColors.border,
            ),
          ),
          child: Row(
            children: [
              Container(
                height: 52,
                width: 52,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(
                    alpha: 0.08,
                  ),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.track_changes_rounded,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 15),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Targeted Interview',
                      style: AppTextStyles.bodyMedium,
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Practice specifically for your target role and company.',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 17,
              ),
            ],
          ),
        ),
      ),
    );
  }


  Widget _buildInterviewItem(
      RecentInterview interview,
      ) {
    final completed =
        interview.status.toLowerCase() ==
            'completed';

    return Container(
      margin: const EdgeInsets.only(
        bottom: 12,
      ),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(
          AppDimensions.radiusMedium,
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(
                alpha: 0.08,
              ),
              borderRadius: BorderRadius.circular(
                12,
              ),
            ),
            child: const Icon(
              Icons.code_rounded,
              size: 20,
              color: AppColors.primary,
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
                  maxLines: 1,
                  overflow:
                  TextOverflow.ellipsis,
                  style: AppTextStyles.bodyMedium,
                ),

                const SizedBox(height: 4),

                Text(
                  '${interview.difficulty} • ${interview.status} • ${_formatInterviewDate(interview.createdAt)}',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),

          if (interview.percentage != null)
            Text(
              '${interview.percentage!.toStringAsFixed(0)}%',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: completed
                    ? AppColors.success
                    : AppColors.textMuted,
              ),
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

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 50,
              color: AppColors.textMuted,
            ),

            const SizedBox(height: 16),

            const Text(
              'Unable to load dashboard',
              style: AppTextStyles.heading3,
            ),

            const SizedBox(height: 8),

            Obx(
                  () => Text(
                controller.errorMessage.value,
                textAlign: TextAlign.center,
                style: AppTextStyles.body,
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: controller.loadDashboard,
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Text(
        'No dashboard data available.',
        style: AppTextStyles.body,
      ),
    );
  }
}

class _StatData {
  final String title;
  final String value;
  final IconData icon;

  const _StatData({
    required this.title,
    required this.value,
    required this.icon,
  });
}