import 'package:android_app/controllers/auth_controller.dart';
import 'package:android_app/widgets/ai_background.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthController controller = Get.find<AuthController>();

  final _formKey = GlobalKey<FormState>();

  bool obscurePassword = true;


  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      controller.clearLoginForm();
      controller.clearError();
    });
  }


  Future<void> _handleLogin() async {
    if(!_formKey.currentState!.validate()) {
      return;
    }

    final success = await controller.login();

    if(!mounted) {
      return;
    }

    if(success) {
      Get.offAllNamed('/home');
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
                  ? 24.0 : screenWidth < 1000 ? 60.0 : 120.0;

                  final formWidth = screenWidth > 600 ? AppDimensions.maxFormWidth
                      : double.infinity;

                  return SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                      vertical: 32
                    ),
                    child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight - 64
                        ),
                    child: Center(
                      child: SizedBox(
                        width: formWidth,
                        child: Form(
                          key: _formKey,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _buildHeader(context),

                                const SizedBox(height: AppDimensions.spacingExtraLarge),

                                _buildEmailField(),

                                const SizedBox(height: AppDimensions.spacingMedium),

                                _buildPasswordField(),

                                const SizedBox(height: AppDimensions.spacingMedium),

                                Obx(() {
                                  if(controller.errorMessage.value.isEmpty) {
                                    return const SizedBox.shrink();
                                  }

                                  return _buildErrorMessage(
                                    controller.errorMessage.value
                                  );
                                }),

                                const SizedBox(height: AppDimensions.spacingLarge),

                                Obx(() {
                                  return _buildLoginButton(
                                    isLoading: controller.isLoading.value
                                  );
                                }),

                                const SizedBox(height: AppDimensions.spacingLarge),

                                _buildRegisterLink()
                              ],
                            )),
                      ),
                    ),
                    ),
                  );
                })),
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
          'Welcome back',
          textAlign: TextAlign.center,
          style: AppTextStyles.display,
        ),

        const SizedBox(height: 10),

        const Text(
          'Your AI interview coach is ready.',
          textAlign: TextAlign.center,
          style: AppTextStyles.body,
        ),
      ],
    );
  }

  Widget _buildEmailField() {
    return TextFormField(
      controller: controller.emailController,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      autocorrect: false,

      decoration: const InputDecoration(
        labelText: 'Email',
        hintText: 'Enter your email',
        prefixIcon: Icon(Icons.email_outlined)
      ),

      validator: (value) {
        final email = value?.trim() ?? '';

        if(email.isEmpty) {
          return 'Please enter your email.';
        }

        if(!GetUtils.isEmail(email)) {
          return 'Please enter a valid email.';
        }

        return null;
      },
    );
  }

  Widget _buildPasswordField() {
    return TextFormField(
      controller: controller.passwordController,
      obscureText: obscurePassword,
      textInputAction: TextInputAction.done,
      autocorrect: false,

      onFieldSubmitted: (_) {
        _handleLogin();
      },

      decoration: InputDecoration(
        labelText: 'Password',
        hintText: 'Enter your password',
        prefixIcon: const Icon(Icons.lock_outline),

        suffixIcon: IconButton(onPressed: () {
          setState(() {
            obscurePassword = !obscurePassword;
          });
        }, icon: Icon(
          obscurePassword ? Icons.visibility_outlined
            : Icons.visibility_off_outlined
          )
      ),
      ),

      validator: (value) {
        if(value == null || value.isEmpty) {
          return 'Please enter your password.';
        }

        return null;
      },
    );
  }

  Widget _buildErrorMessage(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(10)
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.error_outline,
            color: Colors.red.shade700,
          ),

          const SizedBox(width: AppDimensions.spacingSmall),

          Expanded(child:
          Text(
            message,
            style: TextStyle(color: Colors.red.shade700),
          ))
        ],
      ),
    );
  }

  Widget _buildLoginButton({required bool isLoading}) {
    return SizedBox(
      height: 52,
      child: ElevatedButton(
          onPressed: isLoading ? null : _handleLogin,
          child: isLoading ? const SizedBox(
            height: 22,
            width: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
            ),
          ) : const Text('Login',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),)
      ),
    );
  }

  Widget _buildRegisterLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          "Don't have an account? ",
        ),

        TextButton(onPressed: () {
          controller.clearError();
          Get.toNamed('/register');
        },
            child: const Text('Create account'))
      ],
    );
  }
}