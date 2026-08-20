import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/interview_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../widgets/ai_background.dart';

class InterviewSetupScreen extends StatefulWidget {
  const InterviewSetupScreen({
    super.key,
  });

  @override
  State<InterviewSetupScreen> createState() =>
      _InterviewSetupScreenState();
}

class _InterviewSetupScreenState
    extends State<InterviewSetupScreen> {
  final InterviewController controller =
  Get.find<InterviewController>();

  final TextEditingController jobRoleController =
  TextEditingController();

  String selectedDifficulty = 'Medium';

  double questionCount = 10;

  @override
  void dispose() {
    jobRoleController.dispose();
    super.dispose();
  }

  Future<void> _startInterview() async {
    FocusScope.of(context).unfocus();

    final jobRole =
    jobRoleController.text.trim();

    if (jobRole.length < 2) {
      Get.snackbar(
        'Job role required',
        'Enter the role you want to practice for.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final success =
    await controller.createInterview(
      jobRole: jobRole,
      difficulty: selectedDifficulty,
      totalQuestions:
      questionCount.round(),
    );

    if (!success) {
      Get.snackbar(
        'Unable to create interview',
        controller.errorMessage.value,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final questionsGenerated =
    await controller.generateQuestions();

    if (!questionsGenerated) {
      Get.snackbar(
        'Unable to generate questions',
        controller.errorMessage.value,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    Get.toNamed('/interview');
  }

  @override
  Widget build(BuildContext context) {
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
                  isMobile ? 20 : 40,
                  vertical: 28,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints:
                    const BoxConstraints(
                      maxWidth: 850,
                    ),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        _buildBackButton(),

                        const SizedBox(
                          height: 30,
                        ),

                        _buildHeader(
                          isMobile,
                        ),

                        const SizedBox(
                          height: 30,
                        ),

                        _buildSetupCard(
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

  Widget _buildBackButton() {
    return IconButton(
      onPressed: () => Get.back(),
      icon: const Icon(
        Icons.arrow_back_rounded,
      ),
      style: IconButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor:
        AppColors.textPrimary,
      ),
    );
  }

  Widget _buildHeader(
      bool isMobile,
      ) {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 7,
          ),
          decoration: BoxDecoration(
            color: AppColors.primary
                .withValues(alpha: 0.08),
            borderRadius:
            BorderRadius.circular(30),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.auto_awesome_rounded,
                size: 16,
                color: AppColors.primary,
              ),
              SizedBox(width: 7),
              Text(
                'AI INTERVIEW STUDIO',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        Text(
          'Build your interview.',
          style: TextStyle(
            fontSize: isMobile ? 30 : 40,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
            height: 1.1,
          ),
        ),

        const SizedBox(height: 8),

        const Text(
          'Choose your role, difficulty, and session length. '
              'Our AI will generate questions tailored to your selection.',
          style: AppTextStyles.body,
        ),
      ],
    );
  }

  Widget _buildSetupCard(
      bool isMobile,
      ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(
        isMobile ? 20 : 30,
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
              alpha: 0.035,
            ),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          const Text(
            'Interview details',
            style: AppTextStyles.heading3,
          ),

          const SizedBox(height: 24),

          const Text(
            'Job role',
            style: AppTextStyles.bodyMedium,
          ),

          const SizedBox(height: 8),

          TextField(
            controller: jobRoleController,
            textInputAction:
            TextInputAction.done,
            decoration:
            const InputDecoration(
              hintText:
              'e.g. Android Developer',
              prefixIcon: Icon(
                Icons.work_outline_rounded,
              ),
            ),
          ),

          const SizedBox(height: 28),

          const Text(
            'Difficulty',
            style: AppTextStyles.bodyMedium,
          ),

          const SizedBox(height: 12),

          _buildDifficultySelector(
            isMobile,
          ),

          const SizedBox(height: 28),

          const Text(
            'Number of questions',
            style: AppTextStyles.bodyMedium,
          ),

          const SizedBox(height: 8),

          Text(
            '${questionCount.round()} questions',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),

          Slider(
            value: questionCount,
            min: 1,
            max: 20,
            divisions: 19,
            activeColor:
            AppColors.primary,
            onChanged: (value) {
              setState(() {
                questionCount = value;
              });
            },
          ),

          const SizedBox(height: 18),

          _buildSessionSummary(),

          const SizedBox(height: 24),

          Obx(
                () => SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                onPressed:
                controller.isLoading.value
                    ? null
                    : _startInterview,
                icon:
                controller.isLoading.value
                    ? const SizedBox(
                  height: 19,
                  width: 19,
                  child:
                  CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Icon(
                  Icons
                      .auto_awesome_rounded,
                ),
                label: Text(
                  controller.isLoading.value
                      ? 'Preparing interview...'
                      : 'Generate My Interview',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDifficultySelector(
      bool isMobile,
      ) {
    final difficulties = [
      (
      'Easy',
      Icons.sentiment_satisfied_alt_rounded,
      ),
      (
      'Medium',
      Icons.psychology_alt_rounded,
      ),
      (
      'Hard',
      Icons.local_fire_department_rounded,
      ),
    ];

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: difficulties.map(
            (item) {
          final isSelected =
              selectedDifficulty == item.$1;

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedDifficulty =
                    item.$1;
              });
            },
            child: AnimatedContainer(
              duration:
              const Duration(
                milliseconds: 180,
              ),
              padding:
              const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 14,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary
                    : AppColors.background,
                borderRadius:
                BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.border,
                ),
              ),
              child: Row(
                mainAxisSize:
                MainAxisSize.min,
                children: [
                  Icon(
                    item.$2,
                    size: 18,
                    color: isSelected
                        ? Colors.white
                        : AppColors
                        .textSecondary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    item.$1,
                    style: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : AppColors
                          .textPrimary,
                      fontWeight:
                      FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ).toList(),
    );
  }

  Widget _buildSessionSummary() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withValues(
              alpha: 0.06,
            ),
            AppColors.accent.withValues(
              alpha: 0.04,
            ),
          ],
        ),
        borderRadius:
        BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius:
              BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.timer_outlined,
              color: AppColors.primary,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                const Text(
                  'Estimated session',
                  style: AppTextStyles.caption,
                ),
                const SizedBox(height: 3),
                Text(
                  '${(questionCount.round() * 3)}–'
                      '${(questionCount.round() * 5)} minutes',
                  style:
                  AppTextStyles.bodyMedium,
                ),
              ],
            ),
          ),

          Text(
            selectedDifficulty,
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}