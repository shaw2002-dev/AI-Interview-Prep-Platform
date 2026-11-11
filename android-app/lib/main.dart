import 'package:android_app/controllers/controller_binding.dart';
import 'package:android_app/controllers/user_controller.dart';
import 'package:android_app/core/constants/app_constants.dart';
import 'package:android_app/core/theme/app_theme.dart';
import 'package:android_app/screens/auth/login_screen.dart';
import 'package:android_app/screens/auth/register_screen.dart';
import 'package:android_app/screens/auth/splash_screen.dart';
import 'package:android_app/screens/dashboard_screen.dart';
import 'package:android_app/screens/interview/interview_history_screen.dart';
import 'package:android_app/screens/interview/interview_report_screen.dart';
import 'package:android_app/screens/interview/interview_result_screen.dart';
import 'package:android_app/screens/interview/interview_screen.dart';
import 'package:android_app/screens/interview/interview_setup_screen.dart';
import 'package:android_app/screens/interview/previous_interview_screen.dart';
import 'package:android_app/screens/profile/notifications_screen.dart';
import 'package:android_app/screens/profile/personal_information_screen.dart';
import 'package:android_app/screens/profile/profile_screen.dart';
import 'package:android_app/screens/profile/security_screen.dart';
import 'package:android_app/screens/progress/progress_screen.dart';
import 'package:android_app/screens/resume/resume_prep_screen.dart';
import 'package:android_app/screens/targeted/targeted_interview_screen.dart';
import 'package:android_app/services/interview_service.dart';
import 'package:android_app/services/recommendation_service.dart';
import 'package:android_app/services/user_service.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'controllers/auth_controller.dart';
import 'controllers/dashboard_controller.dart';
import 'controllers/interview_controller.dart';
import 'controllers/recommendation_controller.dart';
import 'core/network/api_service.dart';

void main() {
  runApp(const AIInterviewPrepApp());
}

class AIInterviewPrepApp extends StatefulWidget {
  const AIInterviewPrepApp({super.key});

  @override
  State<AIInterviewPrepApp> createState() =>
      _AIInterviewPrepAppState();
}

class _AIInterviewPrepAppState extends State<AIInterviewPrepApp>
    with WidgetsBindingObserver {

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (Get.isRegistered<AuthController>()) {
        Get.find<AuthController>().handleAppResumed();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialBinding: ControllerBinding(),
      initialRoute: '/splash',

      getPages: [

        GetPage(name: '/splash',
            page: () => const SplashScreen()
        ),

        GetPage(name: '/login',
            page: () => const LoginScreen()
        ),

        GetPage(name: '/register',
            page: () => const RegisterScreen()
        ),

        GetPage(
          name: '/home',
          page: () => DashboardScreen(),
          binding: BindingsBuilder(() {
            Get.lazyPut<DashboardController>(
                  () => DashboardController(),
            );

            Get.lazyPut<RecommendationService>(
                  () => RecommendationService(
                Get.find<ApiService>(),
              ),
            );

            Get.lazyPut<RecommendationController>(
                  () => RecommendationController(
                Get.find<RecommendationService>(),
              ),
            );
          }),
        ),

        GetPage(
          name: '/interview-setup',
          page: () => const InterviewSetupScreen(),
          binding: BindingsBuilder(() {
            Get.lazyPut<InterviewController>(
                  () => InterviewController(),
            );
          }),
        ),

        GetPage(name: '/interview',
            page: () => const InterviewScreen()
        ),

        GetPage(name: '/interview-result',
            page: () => const InterviewResultScreen()
        ),

        GetPage(
          name: '/interview-report',
          page: () =>
          const InterviewReportScreen(),
        ),

        GetPage(
          name: '/interview-history',
          page: () => const InterviewHistoryScreen(),
          binding: BindingsBuilder(() {
            Get.lazyPut<InterviewController>(
                  () => InterviewController()
            );
          }),
        ),

        GetPage(name: '/previous-interview',
            page: () => const PreviousInterviewScreen()
        ),

        GetPage(
          name: '/progress',
          page: () => const ProgressScreen(),
          binding: BindingsBuilder(() {
            Get.lazyPut<InterviewController>(
                  () => InterviewController(),
            );
          }),
        ),

        GetPage(
          name: '/resume-prep',
          page: () => ResumePrepScreen(),
        ),

        GetPage(
          name: '/targeted-interview',
          page: () => const TargetedInterviewScreen(),
        ),

        GetPage(
          name: '/personal-information',
          page: () =>
          const PersonalInformationScreen(),
        ),

        GetPage(
          name: '/security',
          page: () => const SecurityScreen(),
        ),

        GetPage(
          name: '/notifications',
          page: () => const NotificationsScreen(),
        ),

        GetPage(
          name: '/profile',
          page: () => const ProfileScreen(),
          binding: BindingsBuilder(() {
            Get.lazyPut<UserService>(
                  () => UserService(
                apiService: Get.find<ApiService>(),
              ),
            );

            Get.lazyPut<UserController>(
                  () => UserController(
                userService: Get.find<UserService>(),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class PlaceholderScreen extends StatelessWidget {
  final String title;

  const PlaceholderScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context){
    final isHome = title == 'Home Screen';

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            if (isHome) ...[
              const SizedBox(height: 24),

              ElevatedButton.icon(
                onPressed: () {
                  Get.find<AuthController>().logout();
                },
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
