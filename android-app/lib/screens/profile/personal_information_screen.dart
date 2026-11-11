import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/user_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../widgets/ai_background.dart';

class PersonalInformationScreen extends StatefulWidget {
  const PersonalInformationScreen({
    super.key,
  });

  @override
  State<PersonalInformationScreen> createState() =>
      _PersonalInformationScreenState();
}

class _PersonalInformationScreenState
    extends State<PersonalInformationScreen> {
  final UserController controller =
  Get.find<UserController>();

  late final TextEditingController nameController;
  late final TextEditingController emailController;

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(
      text: controller.displayName,
    );

    emailController = TextEditingController(
      text: controller.email,
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    super.dispose();
  }


  void _showProfileSnackbar({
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
            builder: (context, constraints) {
              final isMobile =
                  constraints.maxWidth < 600;

              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 18 : 40,
                  vertical: 24,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 700,
                    ),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        _buildHeader(),

                        const SizedBox(height: 28),

                        _buildForm(isMobile),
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
                'Personal Information',
                style: AppTextStyles.heading1,
              ),
              SizedBox(height: 5),
              Text(
                'Manage your personal account information.',
                style: AppTextStyles.body,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildForm(bool isMobile) {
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
            'Account Details',
            style: AppTextStyles.heading3,
          ),

          const SizedBox(height: 22),

          const Text(
            'Full Name',
            style: AppTextStyles.bodyMedium,
          ),

          const SizedBox(height: 8),

          TextField(
            controller: nameController,
            decoration: const InputDecoration(
              hintText: 'Enter your name',
              prefixIcon: Icon(
                Icons.person_outline_rounded,
              ),
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Email Address',
            style: AppTextStyles.bodyMedium,
          ),

          const SizedBox(height: 8),

          TextField(
            controller: emailController,
            readOnly: true,
            decoration: const InputDecoration(
              hintText: 'Your email address',
              prefixIcon: Icon(
                Icons.email_outlined,
              ),
            ),
          ),

          const SizedBox(height: 28),

          Obx(
                () => SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: controller.isLoading.value
                    ? null
                    : () async {
                  final name =
                  nameController.text.trim();

                  if (name.length < 2) {
                    _showProfileSnackbar(
                      title: 'Invalid Name',
                      message: 'Name must contain at least 2 characters.',
                      icon: Icons.person_off_rounded,
                      accentColor: const Color(0xFFFFC857),
                      backgroundColor: const Color(0xFF3D321F),
                    );
                    return;
                  }

                  final success =
                  await controller.updateProfile(
                    fullName: name,
                  );


                  if (success) {
                    // Navigate back to the Profile screen.
                    Get.back();

                    // Wait briefly for the navigation transition.
                    await Future.delayed(
                      const Duration(milliseconds: 350),
                    );

                    // Display success message on the previous screen.
                    _showProfileSnackbar(
                      title: 'Profile Updated',
                      message: 'Your name has been updated successfully.',
                      icon: Icons.check_circle_rounded,
                      accentColor: const Color(0xFF65D6A0),
                      backgroundColor: const Color(0xFF1F3B32),
                      duration: const Duration(seconds: 3),
                    );
                  } else {
                    _showProfileSnackbar(
                      title: 'Update Failed',
                      message: controller.errorMessage.value.isNotEmpty
                          ? controller.errorMessage.value
                          : 'Unable to update your profile. Please try again.',
                      icon: Icons.error_rounded,
                      accentColor: const Color(0xFFFF7373),
                      backgroundColor: const Color(0xFF402529),
                      duration: const Duration(seconds: 7),
                    );
                  }
                },
                child: controller.isLoading.value
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Text(
                  'Save Changes',
                ),
              ),
            ),
          ), 
        ],
      ),
    );
  }
}