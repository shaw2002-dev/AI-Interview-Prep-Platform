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
                    Get.snackbar(
                      'Invalid Name',
                      'Name must contain at least 2 characters.',
                      snackPosition:
                      SnackPosition.BOTTOM,
                    );
                    return;
                  }

                  final success =
                  await controller.updateProfile(
                    fullName: name,
                  );

                  if (success) {
                    Get.snackbar(
                      'Profile Updated',
                      'Your name has been updated successfully.',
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