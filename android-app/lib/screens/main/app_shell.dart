
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../widgets/app_navigation.dart';

class AppShell extends StatelessWidget {
  final Widget child;
  final int selectedIndex;

  const AppShell({
    super.key,
    required this.child,
    required this.selectedIndex,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (
          context,
          constraints,
          ) {
        final isMobile = constraints.maxWidth < 700;

        if (isMobile) {
          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, result) {
              if (didPop) return;

              if (selectedIndex != 0) {
                // Return directly to Dashboard.
                Get.offAllNamed('/home');
              } else {
                // Exit the Android application.
                SystemNavigator.pop();
              }
            },
            child: Scaffold(
              body: child,
              bottomNavigationBar: AppNavigation(
                selectedIndex: selectedIndex,
              ),
            ),
          );
        }

        return Scaffold(
          body: Row(
            children: [
              AppNavigation(
                selectedIndex: selectedIndex,
              ),
              Expanded(
                child: child,
              ),
            ],
          ),
        );
      },
    );
  }
}
