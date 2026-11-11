import 'package:android_app/screens/main/app_shell.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/user_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../widgets/ai_background.dart';

class ProfileScreen
    extends StatefulWidget {
  const ProfileScreen({
    super.key,
  });

  @override
  State<ProfileScreen> createState() =>
      _ProfileScreenState();
}

class _ProfileScreenState
    extends State<ProfileScreen> {
  final UserController controller =
  Get.find<UserController>();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadCurrentUser();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      selectedIndex: 3,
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
                      maxWidth: 900,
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
    if (controller.isLoading.value) {
      return _buildLoading();
    }

    if (controller.errorMessage.value
        .isNotEmpty) {
      return _buildError();
    }

    final user =
        controller.currentUser.value;

    if (user == null) {
      return _buildError();
    }

    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        _buildHeader(),

        const SizedBox(height: 28),

        _buildProfileCard(
          user.fullName,
          user.email,
          isMobile,
        ),

        const SizedBox(height: 18),

        _buildAccountSection(
          isMobile,
        ),

        const SizedBox(height: 18),

        _buildLogoutCard(),
      ],
    );
  }

  Widget _buildLogoutCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFFFD6D6),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _handleLogout,
          borderRadius:
          BorderRadius.circular(22),
          child: const Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 18,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.logout_rounded,
                  color: Color(0xFFD14343),
                ),

                SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Logout',
                        style: TextStyle(
                          color: Color(0xFFD14343),
                          fontSize: 15,
                          fontWeight:
                          FontWeight.w700,
                        ),
                      ),

                      SizedBox(height: 3),

                      Text(
                        'Sign out of your account',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 15,
                  color: Color(0xFFD14343),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }


  Future<void> _handleLogout() async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        title: const Text('Logout?'),
        content: const Text(
          'Are you sure you want to sign out of your account?',
        ),
        actionsPadding: const EdgeInsets.fromLTRB(
          24, 12, 24, 24,
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: OutlinedButton(
                    onPressed: () {
                      Get.back(result: false);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(
                        color: AppColors.primary,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      Get.back(result: true);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Logout'),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      barrierDismissible: false,
    );

    if (confirmed != true) {
      return;
    }

    final authController = Get.find<AuthController>();
    await authController.logout();
  }



  Widget _buildHeader() {
    return const Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'My Profile',
                style: AppTextStyles.heading1,
              ),
              SizedBox(height: 5),
              Text(
                'Manage your account information.',
                style: AppTextStyles.body,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProfileCard(
      String name,
      String email,
      bool isMobile,
      ) {
    return Container(
      width: double.infinity,
      padding:
      EdgeInsets.all(
        isMobile ? 22 : 30,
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
              alpha: 0.16,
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
          _buildAvatar(name),
          const SizedBox(
            height: 18,
          ),
          _buildUserInfo(
            name,
            email,
          ),
        ],
      )
          : Row(
        children: [
          _buildAvatar(name),
          const SizedBox(
            width: 18,
          ),
          Expanded(
            child:
            _buildUserInfo(
              name,
              email,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(
      String name,
      ) {
    return Container(
      height: 72,
      width: 72,
      decoration: BoxDecoration(
        color:
        Colors.white.withValues(
          alpha: 0.18,
        ),
        shape: BoxShape.circle,
        border: Border.all(
          color:
          Colors.white.withValues(
            alpha: 0.35,
          ),
          width: 2,
        ),
      ),
      child: Center(
        child: Text(
          _initials(name),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 25,
            fontWeight:
            FontWeight.w800,
          ),
        ),
      ),
    );
  }

  Widget _buildUserInfo(
      String name,
      String email,
      ) {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        const Text(
          'PROFILE',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 10,
            fontWeight:
            FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),

        const SizedBox(height: 5),

        Text(
          name,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 25,
            fontWeight:
            FontWeight.w800,
          ),
        ),

        const SizedBox(height: 5),

        Text(
          email,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _buildAccountSection(
      bool isMobile,
      ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(
        isMobile ? 20 : 26,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Account',
            style: AppTextStyles.heading3,
          ),

          const SizedBox(height: 6),

          const Text(
            'Manage your account preferences and settings.',
            style: AppTextStyles.caption,
          ),

          const SizedBox(height: 20),

          _AccountTile(
            icon: Icons.person_outline_rounded,
            title: 'Personal Information',
            subtitle: 'Your name and email address',
            onTap: () {
              Get.toNamed('/personal-information');
            },
          ),

          const SizedBox(height: 12),

          _AccountTile(
            icon: Icons.lock_outline_rounded,
            title: 'Security',
            subtitle: 'Authentication and password settings',
            onTap: () {
              Get.toNamed('/security');
            },
          ),

          const SizedBox(height: 12),

          _AccountTile(
            icon: Icons.notifications_none_rounded,
            title: 'Notifications',
            subtitle: 'Manage notification preferences',
            onTap: () {
              Get.toNamed('/notifications');
            },
          ),
        ],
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

  Widget _buildError() {
    return Center(
      child: Padding(
        padding:
        const EdgeInsets.all(24),
        child: Column(
          mainAxisSize:
          MainAxisSize.min,
          children: [
            const Icon(
              Icons.person_off_outlined,
              size: 48,
              color:
              Color(0xFFD14343),
            ),

            const SizedBox(height: 14),

            const Text(
              'Unable to load profile',
              style:
              AppTextStyles.heading3,
            ),

            const SizedBox(height: 8),

            Text(
              controller.errorMessage.value
                  .isEmpty
                  ? 'Please try again.'
                  : controller
                  .errorMessage
                  .value,
              textAlign:
              TextAlign.center,
              style:
              AppTextStyles.body,
            ),

            const SizedBox(height: 18),

            OutlinedButton.icon(
              onPressed: () {
                controller
                    .loadCurrentUser();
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

  String _initials(String name) {
    final parts =
    name.trim().split(
      RegExp(r'\s+'),
    );

    if (parts.length == 1) {
      return parts.first
          .substring(
        0,
        parts.first.length >= 2
            ? 2
            : 1,
      )
          .toUpperCase();
    }

    return '${parts.first[0]}${parts.last[0]}'
        .toUpperCase();
  }
}

class _AccountTile
    extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _AccountTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 14,
          ),
          child: Row(
            children: [
              Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  color:
                  AppColors.primary.withValues(
                    alpha: 0.08,
                  ),
                  borderRadius:
                  BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: AppColors.primary,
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
                      style: const TextStyle(
                        fontWeight:
                        FontWeight.w700,
                        color:
                        AppColors.textPrimary,
                      ),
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

              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 15,
                color:
                AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}