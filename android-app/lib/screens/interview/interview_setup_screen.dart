import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/interview_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/interview_timer.dart';
import '../../models/resume_model.dart';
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

  final InterviewTimer timer = Get.find<InterviewTimer>();

  final TextEditingController jobRoleController =
  TextEditingController();

  String selectedDifficulty = 'Medium';

  double questionCount = 10;

  bool isTargeted = false;
  String? targetTopic;

  bool isResumeBased = false;
  ResumeData? resumeData;

  @override
  void initState() {
    super.initState();

    final arguments = Get.arguments;

    if (arguments is Map) {
      isTargeted =
          arguments['isTargeted'] == true;

      targetTopic =
          arguments['targetTopic']?.toString();

      isResumeBased =
          arguments['isResumeBased'] == true;

      final data = arguments['resumeData'];

      if (data is ResumeData) {
        resumeData = data;
      }
    }
  }

  @override
  void dispose() {
    jobRoleController.dispose();
    super.dispose();
  }

  Future<void> _startInterview() async {
    FocusScope.of(context).unfocus();

    final jobRole =
    jobRoleController.text.trim();

    final arguments = Get.arguments;

    final bool isTargeted =
        arguments?['isTargeted'] == true;

    final String? targetTopic =
    arguments?['targetTopic'];

    if (!isResumeBased && !isTargeted && jobRole.length < 2) {
      _showSetupSnackbar(
        title: 'Job role required',
        message: 'Enter the role you want to practice for.',
        icon: Icons.work_outline_rounded,
        accentColor: const Color(0xFFFFC857),
        backgroundColor: const Color(0xFF3D321F),
      );
      return;
    }

    // Reset any previous interview's remaining time.
    timer.reset();

    final success = await controller.createInterview(
      jobRole: (isResumeBased || isTargeted) ? null : jobRole,
      difficulty: selectedDifficulty,
      totalQuestions: questionCount.round(),
      isTargeted: isTargeted,
      targetTopic: null,
      isResumeBased: isResumeBased,
    );

    if (!success) {
      _showSetupSnackbar(
        title: 'Unable to create interview',
        message: controller.errorMessage.value,
        icon: Icons.error_rounded,
        accentColor: const Color(0xFFFF7373),
        backgroundColor: const Color(0xFF402529),
        duration: const Duration(seconds: 7),
      );
      return;
    }

    final questionsGenerated =
    await controller.generateQuestions();

    if (!questionsGenerated) {
      final message = controller.errorMessage.value;

      _showSetupSnackbar(
        title: 'Question Generation Failed',
        message: message.isNotEmpty
            ? message
            : 'Unable to generate questions. Please try again.',
        icon: Icons.psychology_alt_rounded,
        accentColor: const Color(0xFFFFA66B),
        backgroundColor: const Color(0xFF423025),
        duration: const Duration(seconds: 7),
      );

      return;
    }

    Get.toNamed('/interview');
  }


  void _showSetupSnackbar({
    required String title,
    required String message,
    required IconData icon,
    required Color accentColor,
    required Color backgroundColor,
    Duration duration = const Duration(seconds: 5),
  }) {
    if (message.isEmpty) return;

    Get.closeCurrentSnackbar();

    Get.snackbar(
      '',
      '',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: backgroundColor,
      colorText: Colors.white,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 16,
      ),
      borderRadius: 18,
      duration: duration,
      animationDuration: const Duration(milliseconds: 350),
      forwardAnimationCurve: Curves.easeOutCubic,
      reverseAnimationCurve: Curves.easeInCubic,
      isDismissible: true,
      dismissDirection: DismissDirection.horizontal,
      icon: Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Icon(
          icon,
          color: accentColor,
          size: 28,
        ),
      ),
      titleText: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.w800,
        ),
      ),
      messageText: Text(
        message,
        style: const TextStyle(
          color: Color(0xFFE2E8F0),
          fontSize: 13,
          height: 1.4,
        ),
      ),
      boxShadows: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.18),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
      ],
    );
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
      onPressed: () => Get.offAllNamed('/home'),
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

          if (isTargeted) ...[
            const SizedBox(height: 14),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.15),
                ),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.track_changes_rounded,
                    color: AppColors.primary,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Weak Topic Practice',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Questions will cover multiple topics where '
                              'you need improvement, based on your previous interviews.',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],

          if (isResumeBased && resumeData != null) ...[
            const SizedBox(height: 14),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(
                  alpha: 0.06,
                ),
                borderRadius:
                BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.primary.withValues(
                    alpha: 0.15,
                  ),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.description_rounded,
                    color: AppColors.primary,
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Resume-Based Interview',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          resumeData!.name.isEmpty
                              ? 'Resume analyzed'
                              : resumeData!.name,
                          maxLines: 1,
                          overflow:
                          TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),

                        const SizedBox(height: 4),

                        const Text(
                          'Questions will be based on your resume.',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 24),

          if (!isResumeBased && !isTargeted) ...[
            const Text(
              'Job role',
              style: AppTextStyles.bodyMedium,
            ),

            const SizedBox(height: 8),

            TextField(
              controller: jobRoleController,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                hintText: 'e.g. Android Developer',
                prefixIcon: Icon(Icons.work_outline_rounded),
              ),
            ),

            const SizedBox(height: 28),
          ],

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

  int _getEstimatedTimeInMinutes() {
    int minutesPerQuestion;

    switch (selectedDifficulty.toLowerCase()) {
      case 'easy':
        minutesPerQuestion = 4;
        break;

      case 'medium':
        minutesPerQuestion = 6;
        break;

      case 'hard':
        minutesPerQuestion = 8;
        break;

      default:
        minutesPerQuestion = 6;
    }

    return questionCount.round() * minutesPerQuestion;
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
                  '${_getEstimatedTimeInMinutes()} minutes',
                  style: AppTextStyles.bodyMedium,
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