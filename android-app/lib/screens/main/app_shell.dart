import 'package:flutter/material.dart';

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
        final isMobile =
            constraints.maxWidth < 700;

        if (isMobile) {
          return Scaffold(
            body: child,
            bottomNavigationBar:
            AppNavigation(
              selectedIndex:
              selectedIndex,
            ),
          );
        }

        return Scaffold(
          body: Row(
            children: [
              AppNavigation(
                selectedIndex:
                selectedIndex,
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