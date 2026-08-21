import 'package:android_app/controllers/controller_binding.dart';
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
import 'package:android_app/screens/progress/progress_screen.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'controllers/auth_controller.dart';

void main() {
  runApp(const AIInterviewPrepApp());
}

class AIInterviewPrepApp extends StatelessWidget {
  const AIInterviewPrepApp({super.key});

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

        GetPage(name: '/home',
            page: () => DashboardScreen()
        ),

        GetPage(name: '/interview-setup',
            page: () => const InterviewSetupScreen()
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

        GetPage(name: '/interview-history',
            page: () => const InterviewHistoryScreen()
        ),

        GetPage(name: '/previous-interview',
            page: () => const PreviousInterviewScreen()
        ),

        GetPage(name: '/progress',
            page: () => const ProgressScreen()
        )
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
