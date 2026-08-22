import 'package:android_app/screens/main/app_shell.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/interview_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/interview_history_model.dart';
import '../../widgets/ai_background.dart';

class InterviewHistoryScreen
    extends StatefulWidget {
  const InterviewHistoryScreen({
    super.key,
  });

  @override
  State<InterviewHistoryScreen> createState() =>
      _InterviewHistoryScreenState();
}

class _InterviewHistoryScreenState
    extends State<InterviewHistoryScreen> {
  final InterviewController controller =
  Get.find<InterviewController>();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadInterviewHistory();
    });
  }

  Future<void> _refresh() async {
    await controller.loadInterviewHistory();
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      selectedIndex: 1,
      child: AiBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (
                context,
                constraints,
                ) {
              final isMobile =
                  constraints.maxWidth < 600;

              return RefreshIndicator(
                onRefresh: _refresh,
                color: AppColors.primary,
                child: SingleChildScrollView(
                  physics:
                  const AlwaysScrollableScrollPhysics(),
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
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          _buildHeader(
                            isMobile,
                          ),

                          const SizedBox(
                            height: 28,
                          ),

                          Obx(
                                () =>
                                _buildContent(
                                  isMobile,
                                ),
                          ),
                        ],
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
                'Interview History',
                style: TextStyle(
                  fontSize:
                  isMobile ? 26 : 34,
                  fontWeight:
                  FontWeight.w800,
                  color:
                  AppColors.textPrimary,
                ),
              ),

              const SizedBox(height: 5),

              const Text(
                'Review your previous practice sessions and track your progress.',
                style:
                AppTextStyles.body,
              ),
            ],
          ),
        ),

        if (!isMobile)
          IconButton(
            onPressed: _refresh,
            icon: const Icon(
              Icons.refresh_rounded,
            ),
            style:
            IconButton.styleFrom(
              backgroundColor:
              Colors.white,
              foregroundColor:
              AppColors.primary,
            ),
          ),
      ],
    );
  }

  Widget _buildContent(
      bool isMobile,
      ) {
    if (controller.isHistoryLoading.value) {
      return _buildLoadingState();
    }

    if (controller.historyError.value
        .isNotEmpty) {
      return _buildErrorState();
    }

    if (controller.interviewHistory.isEmpty) {
      return _buildEmptyState();
    }

    return _buildHistoryList(
      isMobile,
    );
  }

  Widget _buildLoadingState() {
    return Column(
      children: List.generate(
        4,
            (index) {
          return Container(
            height: 150,
            width: double.infinity,
            margin:
            const EdgeInsets.only(
              bottom: 14,
            ),
            decoration: BoxDecoration(
              color: Colors.white
                  .withValues(
                alpha: 0.75,
              ),
              borderRadius:
              BorderRadius.circular(20),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHistoryList(
      bool isMobile,
      ) {
    return Column(
      children: controller
          .interviewHistory
          .map(
            (item) => Padding(
          padding:
          const EdgeInsets.only(
            bottom: 14,
          ),
          child: _buildHistoryCard(
            item,
            isMobile,
          ),
        ),
      )
          .toList(),
    );
  }

  Widget _buildHistoryCard(
      InterviewHistoryItem item,
      bool isMobile,
      ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(
        isMobile ? 18 : 22,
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
        boxShadow: [
          BoxShadow(
            color:
            Colors.black.withValues(
              alpha: 0.025,
            ),
            blurRadius: 20,
            offset:
            const Offset(0, 8),
          ),
        ],
      ),
      child: isMobile
          ? _buildMobileCard(item)
          : _buildDesktopCard(item),
    );
  }

  Widget _buildMobileCard(
      InterviewHistoryItem item,
      ) {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _buildRoleIcon(),

            const SizedBox(width: 12),

            Expanded(
              child: Text(
                item.jobRole,
                style:
                AppTextStyles.heading3,
              ),
            ),

            _buildStatusBadge(
              item.status,
            ),
          ],
        ),

        const SizedBox(height: 16),

        _buildMetadata(item),

        const SizedBox(height: 16),

        _buildViewButton(item),
      ],
    );
  }

  Widget _buildDesktopCard(
      InterviewHistoryItem item,
      ) {
    return Row(
      children: [
        _buildRoleIcon(),

        const SizedBox(width: 16),

        Expanded(
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Text(
                item.jobRole,
                style:
                AppTextStyles.heading3,
              ),

              const SizedBox(height: 7),

              _buildMetadata(item),
            ],
          ),
        ),

        _buildStatusBadge(
          item.status,
        ),

        const SizedBox(width: 20),

        _buildViewButton(item),
      ],
    );
  }

  Widget _buildRoleIcon() {
    return Container(
      height: 48,
      width: 48,
      decoration: BoxDecoration(
        gradient:
        const LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.accent,
          ],
        ),
        borderRadius:
        BorderRadius.circular(14),
      ),
      child: const Icon(
        Icons.psychology_rounded,
        color: Colors.white,
      ),
    );
  }

  Widget _buildMetadata(
      InterviewHistoryItem item,
      ) {
    return Wrap(
      spacing: 14,
      runSpacing: 7,
      children: [
        _MetadataItem(
          icon: Icons.speed_rounded,
          text: item.difficulty,
        ),
        _MetadataItem(
          icon: Icons.quiz_outlined,
          text:
          '${item.totalQuestions} questions',
        ),
        _MetadataItem(
          icon:
          Icons.calendar_today_outlined,
          text: _formatDate(
            item.createdAt,
          ),
        ),
      ],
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
        horizontal: 10,
        vertical: 6,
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

  Widget _buildViewButton(
      InterviewHistoryItem item,
      ) {
    return OutlinedButton.icon(
      onPressed: () {
        _openInterview(item);
      },
      icon: const Icon(
        Icons.arrow_forward_rounded,
        size: 17,
      ),
      label: const Text(
        'View',
      ),
    );
  }

  Future<void> _openInterview(
      InterviewHistoryItem item,
      ) async {
    final success =
    await controller.loadInterviewDetails(
      item.id,
    );

    if (!success) {
      Get.snackbar(
        'Unable to open interview',
        controller.detailError.value,
        snackPosition:
        SnackPosition.BOTTOM,
        margin:
        const EdgeInsets.all(16),
      );

      return;
    }

    Get.toNamed(
      '/previous-interview',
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
        BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Column(
        children: [
          Container(
            height: 70,
            width: 70,
            decoration: BoxDecoration(
              color:
              AppColors.primary
                  .withValues(
                alpha: 0.08,
              ),
              borderRadius:
              BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.history_rounded,
              size: 34,
              color:
              AppColors.primary,
            ),
          ),

          const SizedBox(height: 18),

          const Text(
            'No interviews yet',
            style:
            AppTextStyles.heading3,
          ),

          const SizedBox(height: 7),

          const Text(
            'Complete your first AI interview and your practice history will appear here.',
            textAlign:
            TextAlign.center,
            style:
            AppTextStyles.body,
          ),

          const SizedBox(height: 22),

          ElevatedButton.icon(
            onPressed: () {
              Get.toNamed(
                '/interview-setup',
              );
            },
            icon: const Icon(
              Icons.auto_awesome_rounded,
            ),
            label: const Text(
              'Start Your First Interview',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Container(
      width: double.infinity,
      padding:
      const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
        BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            size: 45,
            color:
            Color(0xFFD14343),
          ),

          const SizedBox(height: 14),

          const Text(
            'Unable to load history',
            style:
            AppTextStyles.heading3,
          ),

          const SizedBox(height: 7),

          Text(
            controller.historyError.value,
            textAlign:
            TextAlign.center,
            style:
            AppTextStyles.body,
          ),

          const SizedBox(height: 18),

          OutlinedButton.icon(
            onPressed: _refresh,
            icon: const Icon(
              Icons.refresh_rounded,
            ),
            label: const Text(
              'Try Again',
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(
      DateTime date,
      ) {
    return '${_month(date.month)} '
        '${date.day}, '
        '${date.year}';
  }

  String _month(int month) {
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

    return months[month - 1];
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

class _MetadataItem
    extends StatelessWidget {
  final IconData icon;
  final String text;

  const _MetadataItem({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize:
      MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 15,
          color:
          AppColors.textMuted,
        ),
        const SizedBox(width: 5),
        Text(
          text,
          style:
          const TextStyle(
            fontSize: 12,
            color:
            AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}