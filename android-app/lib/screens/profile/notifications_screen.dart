import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../widgets/ai_background.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    super.key,
  });

  @override
  State<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState
    extends State<NotificationsScreen> {
  bool interviewReminders = true;
  bool progressUpdates = true;
  bool aiRecommendations = true;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs =
    await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      interviewReminders =
          prefs.getBool('interview_reminders') ?? true;

      progressUpdates =
          prefs.getBool('progress_updates') ?? true;

      aiRecommendations =
          prefs.getBool('ai_recommendations') ?? true;
    });
  }

  Future<void> _savePreference(
      String key,
      bool value,
      ) async {
    final prefs =
    await SharedPreferences.getInstance();

    await prefs.setBool(key, value);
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
                  isMobile ? 18 : 40,
                  vertical: 24,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints:
                    const BoxConstraints(
                      maxWidth: 700,
                    ),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        _buildHeader(),

                        const SizedBox(height: 28),

                        _buildNotificationCard(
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
                'Notifications',
                style: AppTextStyles.heading1,
              ),

              SizedBox(height: 5),

              Text(
                'Manage your notification preferences.',
                style: AppTextStyles.body,
              ),
            ],
          ),
        ),

        const Icon(
          Icons.notifications_active_outlined,
          color: AppColors.primary,
        ),
      ],
    );
  }

  Widget _buildNotificationCard(
      bool isMobile,
      ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(
        isMobile ? 20 : 26,
      ),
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
            'Notification Preferences',
            style: AppTextStyles.heading3,
          ),

          const SizedBox(height: 6),

          const Text(
            'Choose which updates you want to receive.',
            style: AppTextStyles.caption,
          ),

          const SizedBox(height: 20),

          _buildNotificationTile(
            icon: Icons.alarm_rounded,
            title: 'Interview Reminders',
            subtitle:
            'Get reminders to practice interviews.',
            value: interviewReminders,
            onChanged: (value) {
              setState(() {
                interviewReminders = value;
              });

              _savePreference(
                'interview_reminders',
                value,
              );
            },
          ),

          const SizedBox(height: 12),

          _buildNotificationTile(
            icon: Icons.insights_rounded,
            title: 'Progress Updates',
            subtitle:
            'Stay updated about your interview progress.',
            value: progressUpdates,
            onChanged: (value) {
              setState(() {
                progressUpdates = value;
              });

              _savePreference(
                'progress_updates',
                value,
              );
            },
          ),

          const SizedBox(height: 12),

          _buildNotificationTile(
            icon: Icons.auto_awesome_rounded,
            title: 'AI Recommendations',
            subtitle:
            'Receive personalized practice suggestions.',
            value: aiRecommendations,
            onChanged: (value) {
              setState(() {
                aiRecommendations = value;
              });

              _savePreference(
                'ai_recommendations',
                value,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: AppColors.primary
                  .withValues(alpha: 0.08),
              borderRadius:
              BorderRadius.circular(13),
            ),
            child: Icon(
              icon,
              color: AppColors.primary,
              size: 21,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style:
                  AppTextStyles.bodyMedium,
                ),

                const SizedBox(height: 3),

                Text(
                  subtitle,
                  style:
                  AppTextStyles.caption,
                ),
              ],
            ),
          ),

          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor:
            AppColors.primary,
          ),
        ],
      ),
    );
  }
}