import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/user_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../widgets/ai_background.dart';

class SecurityScreen extends StatefulWidget {
  const SecurityScreen({
    super.key,
  });

  @override
  State<SecurityScreen> createState() =>
      _SecurityScreenState();
}

class _SecurityScreenState
    extends State<SecurityScreen> {
  final UserController controller =
  Get.find<UserController>();

  final currentPasswordController =
  TextEditingController();

  final newPasswordController =
  TextEditingController();

  final confirmPasswordController =
  TextEditingController();

  bool obscureCurrent = true;
  bool obscureNew = true;
  bool obscureConfirm = true;

  @override
  void dispose() {
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }


  void _showSecuritySnackbar({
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
        child: Icon(icon, color: accentColor, size: 28),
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

                        _buildSecurityCard(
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
                'Security',
                style: AppTextStyles.heading1,
              ),
              SizedBox(height: 5),
              Text(
                'Keep your account secure.',
                style: AppTextStyles.body,
              ),
            ],
          ),
        ),

        const Icon(
          Icons.security_rounded,
          color: AppColors.primary,
        ),
      ],
    );
  }

  Widget _buildSecurityCard(
      bool isMobile,
      ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(
        isMobile ? 20 : 28,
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
            'Change Password',
            style: AppTextStyles.heading3,
          ),

          const SizedBox(height: 6),

          const Text(
            'Update your password to keep your account protected.',
            style: AppTextStyles.caption,
          ),

          const SizedBox(height: 24),

          _buildPasswordField(
            controller:
            currentPasswordController,
            label: 'Current Password',
            obscure: obscureCurrent,
            onToggle: () {
              setState(() {
                obscureCurrent =
                !obscureCurrent;
              });
            },
          ),

          const SizedBox(height: 18),

          _buildPasswordField(
            controller:
            newPasswordController,
            label: 'New Password',
            obscure: obscureNew,
            onToggle: () {
              setState(() {
                obscureNew = !obscureNew;
              });
            },
          ),

          const SizedBox(height: 18),

          _buildPasswordField(
            controller:
            confirmPasswordController,
            label: 'Confirm New Password',
            obscure: obscureConfirm,
            onToggle: () {
              setState(() {
                obscureConfirm =
                !obscureConfirm;
              });
            },
          ),

          const SizedBox(height: 28),

          Obx(
                () => SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed:
                controller.isLoading.value
                    ? null
                    : _changePassword,
                child:
                controller.isLoading.value
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child:
                  CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Text(
                  'Change Password',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
    required bool obscure,
    required VoidCallback onToggle,
  }) {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.bodyMedium,
        ),

        const SizedBox(height: 8),

        TextField(
          controller: controller,
          obscureText: obscure,
          decoration: InputDecoration(
            hintText: 'Enter $label',
            prefixIcon: const Icon(
              Icons.lock_outline_rounded,
            ),
            suffixIcon: IconButton(
              onPressed: onToggle,
              icon: Icon(
                obscure
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _changePassword() async {
    final currentPassword =
    currentPasswordController.text.trim();

    final newPassword =
    newPasswordController.text.trim();

    final confirmPassword =
    confirmPasswordController.text.trim();

    if (currentPassword.isEmpty ||
        newPassword.isEmpty ||
        confirmPassword.isEmpty) {
      _showSecuritySnackbar(
        title: 'Missing Information',
        message: 'Please fill in all password fields.',
        icon: Icons.info_outline_rounded,
        accentColor: const Color(0xFFFFC857),
        backgroundColor: const Color(0xFF3D321F),
      );
      return;
    }

    if (newPassword.length < 8) {
      _showSecuritySnackbar(
        title: 'Invalid Password',
        message: 'Password must be at least 8 characters long.',
        icon: Icons.lock_outline_rounded,
        accentColor: const Color(0xFFFFC857),
        backgroundColor: const Color(0xFF3D321F),
      );
      return;
    }

    if (newPassword != confirmPassword) {
      _showSecuritySnackbar(
        title: 'Passwords Do Not Match',
        message: 'New password and confirm password must match.',
        icon: Icons.warning_rounded,
        accentColor: const Color(0xFFFFA66B),
        backgroundColor: const Color(0xFF423025),
      );
      return;
    }

    final success =
    await controller.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );


    if (success) {
      // Clear password fields.
      currentPasswordController.clear();
      newPasswordController.clear();
      confirmPasswordController.clear();

      // Navigate back to the Profile screen.
      Get.back();

      // Wait for the navigation transition.
      await Future.delayed(
        const Duration(milliseconds: 350),
      );

      // Show success message on the Profile screen.
      Get.snackbar(
        '',
        '',
        titleText: const Text(
          'Password Updated',
          style: TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        messageText: const Text(
          'Your password has been changed successfully.',
          style: TextStyle(
            color: Color(0xFFE2E8F0),
            fontSize: 13,
            height: 1.4,
          ),
        ),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF1F3B32),
        colorText: Colors.white,
        margin: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
        borderRadius: 18,
        duration: const Duration(seconds: 3),
        icon: const Padding(
          padding: EdgeInsets.only(right: 8),
          child: Icon(
            Icons.check_circle_rounded,
            color: Color(0xFF65D6A0),
            size: 28,
          ),
        ),
      );
    } else {
      _showSecuritySnackbar(
        title: 'Update Failed',
        message: controller.errorMessage.value,
        icon: Icons.error_rounded,
        accentColor: const Color(0xFFFF7373),
        backgroundColor: const Color(0xFF402529),
        duration: const Duration(seconds: 7),
      );
    }
  }
}