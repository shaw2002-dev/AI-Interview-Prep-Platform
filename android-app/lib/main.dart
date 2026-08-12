import 'package:android_app/core/constants/app_constants.dart';
import 'package:android_app/core/theme/app_theme.dart';

import 'package:flutter/material.dart';

void main() {
  runApp(const AIInterviewPrepApp());
}

class AIInterviewPrepApp extends StatelessWidget {
  const AIInterviewPrepApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const HomePlaceholderscreen(),
    );
  }
}

class HomePlaceholderscreen extends StatelessWidget {
  const HomePlaceholderscreen({super.key});

  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
      ),
      body: const Center(
        child: Text(
          'AI Interview Prep Platform',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold
          ),
        )
      ),
    );
  }
}
