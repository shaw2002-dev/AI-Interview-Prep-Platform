import 'package:android_app/widgets/ai_background.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final AuthController controller = Get.find<AuthController>();

  final _formKey = GlobalKey<FormState>();

  bool obscurePassword = true;


  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      controller.clearSignupForm();
      controller.clearError();
    });
  }


  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final success = await controller.signup();

    if (!mounted) {
      return;
    }

    if (success) {
      Get.snackbar(
        'Account Created',
        'Your account has been created successfully.',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );

      Get.offNamed('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AiBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final screenWidth = constraints.maxWidth;

              final horizontalPadding = screenWidth < 600
                  ? 24.0
                  : screenWidth < 1000
                  ? 60.0
                  : 120.0;

              final formWidth = screenWidth > 600
                  ? AppDimensions.maxFormWidth
                  : double.infinity;

              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: 32,
                ),
                child: Center(
                  child: SizedBox(
                    width: formWidth,
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.stretch,
                        children: [
                          _buildHeader(context),

                          const SizedBox(height: 36),

                          _buildFullNameField(),

                          const SizedBox(height: 16),

                          _buildEmailField(),

                          const SizedBox(height: 16),

                          _buildPasswordField(),

                          const SizedBox(height: 12),

                          Obx(
                                () {
                              if (controller
                                  .errorMessage
                                  .value
                                  .isEmpty) {
                                return const SizedBox.shrink();
                              }

                              return _buildErrorMessage(
                                controller.errorMessage.value,
                              );
                            },
                          ),

                          const SizedBox(height: 24),

                          Obx(
                                () {
                              return _buildRegisterButton(
                                isLoading:
                                controller.isLoading.value,
                              );
                            },
                          ),

                          const SizedBox(height: 20),

                          _buildLoginLink(),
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

  Widget _buildHeader(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 82,
          width: 82,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                AppColors.primary,
                AppColors.accent,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(
              AppDimensions.radiusExtraLarge,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(
                  alpha: 0.20,
                ),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Image.asset(
            'assets/images/app_logo.png',
            width: 42,
            height: 42,
            fit: BoxFit.contain,
          ),
        ),

        const SizedBox(height: 24),

        const Text(
          'Create your account',
          textAlign: TextAlign.center,
          style: AppTextStyles.heading1,
        ),

        const SizedBox(height: 10),

        const Text(
          'Build your interview skills with your personal AI coach.',
          textAlign: TextAlign.center,
          style: AppTextStyles.body,
        ),
      ],
    );
  }

  Widget _buildFullNameField() {
    return TextFormField(
      controller: controller.fullNameController,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.next,

      decoration: const InputDecoration(
        labelText: 'Full Name',
        hintText: 'Enter your full name',
        prefixIcon: Icon(Icons.person_outline),
      ),

      validator: (value) {
        final name = value?.trim() ?? '';

        if (name.isEmpty) {
          return 'Please enter your full name.';
        }

        if (name.length < 2) {
          return 'Name must contain at least 2 characters.';
        }

        if (name.length > 50) {
          return 'Name cannot exceed 50 characters.';
        }

        return null;
      },
    );
  }

  Widget _buildEmailField() {
    return TextFormField(
      controller: controller.registerEmailController,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      autocorrect: false,

      decoration: const InputDecoration(
        labelText: 'Email',
        hintText: 'Enter your email',
        prefixIcon: Icon(Icons.email_outlined),
      ),

      validator: (value) {
        final email = value?.trim() ?? '';

        if (email.isEmpty) {
          return 'Please enter your email.';
        }

        if (!GetUtils.isEmail(email)) {
          return 'Please enter a valid email.';
        }

        return null;
      },
    );
  }

  Widget _buildPasswordField() {
    return TextFormField(
      controller: controller.registerPasswordController,
      obscureText: obscurePassword,
      textInputAction: TextInputAction.done,

      onFieldSubmitted: (_) {
        _handleRegister();
      },

      decoration: InputDecoration(
        labelText: 'Password',
        hintText: 'At least 8 characters',
        prefixIcon: const Icon(Icons.lock_outline),

        suffixIcon: IconButton(
          onPressed: () {
            setState(() {
              obscurePassword = !obscurePassword;
            });
          },
          icon: Icon(
            obscurePassword
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
          ),
        ),
      ),

      validator: (value) {
        final password = value ?? '';

        if (password.isEmpty) {
          return 'Please enter a password.';
        }

        if (password.length < 8) {
          return 'Password must be at least 8 characters.';
        }

        return null;
      },
    );
  }

  Widget _buildErrorMessage(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(
          alpha: 0.08,
        ),
        borderRadius: BorderRadius.circular(
          AppDimensions.radiusMedium,
        ),
        border: Border.all(
          color: AppColors.error.withValues(
            alpha: 0.20,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 20,
            color: AppColors.error,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.error,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRegisterButton({
    required bool isLoading,
  }) {
    return SizedBox(
      height: 52,
      child: ElevatedButton(
        onPressed: isLoading ? null : _handleRegister,
        child: isLoading
            ? const SizedBox(
          height: 22,
          width: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
          ),
        )
            : const Text(
          'Create Account',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildLoginLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Already have an account? ',
        ),

        TextButton(
          onPressed: () {
            controller.clearError();
            Get.offNamed('/login');
          },
          child: const Text('Login'),
        ),
      ],
    );
  }
}