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
      Get.snackbar(
        'Missing Information',
        'Please fill in all password fields.',
        snackPosition:
        SnackPosition.BOTTOM,
      );
      return;
    }

    if (newPassword.length < 8) {
      Get.snackbar(
        'Invalid Password',
        'New password must be at least 6 characters.',
        snackPosition:
        SnackPosition.BOTTOM,
      );
      return;
    }

    if (newPassword != confirmPassword) {
      Get.snackbar(
        'Passwords Do Not Match',
        'Please make sure both new passwords are the same.',
        snackPosition:
        SnackPosition.BOTTOM,
      );
      return;
    }

    final success =
    await controller.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );

    if (success) {
      currentPasswordController.clear();
      newPasswordController.clear();
      confirmPasswordController.clear();

      Get.snackbar(
        'Password Updated',
        'Your password has been changed successfully.',
        snackPosition:
        SnackPosition.BOTTOM,
        duration:
        const Duration(seconds: 2),
      );
    } else {
      Get.snackbar(
        'Update Failed',
        controller.errorMessage.value,
        snackPosition:
        SnackPosition.BOTTOM,
      );
    }
  }
}