
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/interview_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/interview_analytics_model.dart';
import '../../widgets/ai_background.dart';

class TargetedInterviewScreen extends StatefulWidget {
  const TargetedInterviewScreen({super.key});

  @override
  State<TargetedInterviewScreen> createState() =>
      _TargetedInterviewScreenState();
}

class _TargetedInterviewScreenState
    extends State<TargetedInterviewScreen> {
  final InterviewController controller =
  Get.find<InterviewController>();

  static const double weakScoreThreshold = 70;

  bool _showAllTopics = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadInterviewAnalytics();
    });
  }

  List<TopicPerformance> get weakTopics {
    return controller.interviewAnalytics.value.topics
        .where(
          (topic) =>
      topic.averageScore < weakScoreThreshold,
    )
        .toList()
      ..sort(
            (a, b) => a.averageScore.compareTo(b.averageScore),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AiBackground(
        child: SafeArea(
          child: Obx(() {
            final isLoading =
                controller.isAnalyticsLoading.value;

            final error =
                controller.analyticsError.value;

            final topics = weakTopics;

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 24,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 900,
                  ),
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      _buildHeader(),

                      const SizedBox(height: 28),

                      _buildIntroCard(),

                      const SizedBox(height: 20),

                      _buildWeakAreaCard(
                        topics,
                        isLoading,
                        error,
                      ),

                      const SizedBox(height: 20),

                      _buildHowItWorks(),

                      const SizedBox(height: 30),

                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton.icon(
                          onPressed:
                          isLoading ||
                              error.isNotEmpty ||
                              topics.isEmpty
                              ? null
                              : () {
                            Get.toNamed(
                              '/interview-setup',
                              arguments: {
                                'isTargeted': true,
                              },
                            );
                          },
                          icon: const Icon(
                            Icons.play_arrow_rounded,
                          ),
                          label: const Text(
                            'Start Targeted Practice',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(
            Icons.arrow_back_rounded,
          ),
          style: IconButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: AppColors.textPrimary,
          ),
        ),

        const SizedBox(width: 12),

        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Targeted Practice',
                style: AppTextStyles.heading1,
              ),
              SizedBox(height: 5),
              Text(
                'Focus on the areas where you need the most improvement.',
                style: AppTextStyles.body,
              ),
            ],
          ),
        ),

        const Icon(
          Icons.track_changes_rounded,
          color: AppColors.primary,
          size: 28,
        ),
      ],
    );
  }

  Widget _buildIntroCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF5146D8),
            AppColors.primary,
          ],
        ),
        borderRadius: BorderRadius.circular(
          AppDimensions.radiusLarge,
        ),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.auto_awesome_rounded,
            color: Colors.white,
            size: 30,
          ),
          SizedBox(height: 15),
          Text(
            'Practice what matters most',
            style: TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Your previous interview performance helps us identify topics that need more practice.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildWeakAreaCard(
      List<TopicPerformance> topics,
      bool isLoading,
      String error,
      ) {
    final visibleTopics = _showAllTopics
        ? topics
        : topics.take(3).toList();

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.track_changes_rounded,
                  color: Colors.orange,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Your Improvement Areas',
                  style: AppTextStyles.heading3,
                ),
              ),
              if (!isLoading && error.isEmpty && topics.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${topics.length} topics',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 20),

          if (isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                ),
              ),
            )
          else if (error.isNotEmpty)
            _buildMessage(
              Icons.cloud_off_rounded,
              'Unable to load your progress',
              error,
            )
          else if (topics.isEmpty)
              _buildMessage(
                Icons.celebration_rounded,
                'No weak topics found',
                'Your current topics are all at or above 70%. '
                    'Complete more interviews to update your progress.',
              )
            else ...[
                Text(
                  'Focus on these topics first',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),

                const SizedBox(height: 14),

                ...visibleTopics.map(
                      (topic) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildTopicCard(topic),
                  ),
                ),

                if (topics.length > 3) ...[
                  const SizedBox(height: 4),

                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        setState(() {
                          _showAllTopics = !_showAllTopics;
                        });
                      },
                      icon: Icon(
                        _showAllTopics
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                      ),
                      label: Text(
                        _showAllTopics
                            ? 'Show less'
                            : 'View all ${topics.length} weak areas',
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: BorderSide(
                          color: AppColors.primary.withValues(alpha: 0.25),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ],
        ],
      ),
    );
  }

  Widget _buildTopicCard(TopicPerformance topic) {
    final score = topic.averageScore.clamp(0, 100);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFFED7AA),
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 50,
            width: 50,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.code_rounded,
              color: AppColors.primary,
            ),
          ),

          const SizedBox(width: 15),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  topic.topic,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  '${topic.questionsAnswered} questions answered',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          Text(
            '${topic.averageScore.toStringAsFixed(1)}%',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Colors.orange,
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildMessage(
      IconData icon,
      String title,
      String message,
      ) {
    final isSuccess = icon == Icons.celebration_rounded;

    final backgroundColor = isSuccess
        ? const Color(0xFF1F3B32)
        : const Color(0xFF402529);

    final accentColor = isSuccess
        ? const Color(0xFF65D6A0)
        : const Color(0xFFFF7373);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 38,
            color: accentColor,
          ),

          const SizedBox(height: 14),

          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 8),

          Text(
            message,
            style: const TextStyle(
              color: Color(0xFFE2E8F0),
              fontSize: 14,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }


  Widget _buildHowItWorks() {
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
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'How Targeted Practice Works',
            style: AppTextStyles.heading3,
          ),
          SizedBox(height: 20),
          _StepItem(
            number: '1',
            title: 'Analyze',
            description:
            'Your previous interview performance is analyzed.',
          ),
          SizedBox(height: 16),
          _StepItem(
            number: '2',
            title: 'Identify',
            description:
            'All topics below 70% are identified.',
          ),
          SizedBox(height: 16),
          _StepItem(
            number: '3',
            title: 'Practice',
            description:
            'A focused interview is created around those topics.',
          ),
        ],
      ),
    );
  }
}

class _StepItem extends StatelessWidget {
  final String number;
  final String title;
  final String description;

  const _StepItem({
    required this.number,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          height: 34,
          width: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            number,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),

        const SizedBox(width: 14),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.bodyMedium,
              ),
              const SizedBox(height: 3),
              Text(
                description,
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
