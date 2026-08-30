import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../core/theme/app_colors.dart';

class AppNavigation extends StatelessWidget {
  final int selectedIndex;

  const AppNavigation({
    super.key,
    required this.selectedIndex,
  });

  void _navigate(
      int index,
      ) {
    switch (index) {
      case 0:
        Get.toNamed('/home');
        break;

      case 1:
        Get.toNamed('/interview-history');
        break;

      case 2:
        Get.toNamed('/progress');
        break;

      case 3:
        Get.toNamed('/profile');
        break;
    }
  }

  @override
  Widget build(
      BuildContext context,
      ) {
    return LayoutBuilder(
      builder: (
          context,
          constraints,
          ) {
        final isMobile =
            constraints.maxWidth < 700;

        if (isMobile) {
          return _buildMobileNavigation();
        }

        return _buildDesktopNavigation();
      },
    );
  }

  Widget _buildMobileNavigation() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: AppColors.border,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected:
          _navigate,
          backgroundColor: Colors.white,
          indicatorColor:
          AppColors.primary.withValues(
            alpha: 0.10,
          ),
          destinations: const [
            NavigationDestination(
              icon: Icon(
                Icons.home_outlined,
              ),
              selectedIcon: Icon(
                Icons.home_rounded,
              ),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(
                Icons.history_outlined,
              ),
              selectedIcon: Icon(
                Icons.history_rounded,
              ),
              label: 'History',
            ),
            NavigationDestination(
              icon: Icon(
                Icons.insights_outlined,
              ),
              selectedIcon: Icon(
                Icons.insights_rounded,
              ),
              label: 'Progress',
            ),
            NavigationDestination(
              icon: Icon(
                Icons.person_outline_rounded,
              ),
              selectedIcon: Icon(
                Icons.person_rounded,
              ),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopNavigation() {
    return Container(
      width: 245,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          right: BorderSide(
            color: AppColors.border,
          ),
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            _buildLogo(),

            const SizedBox(height: 30),

            Expanded(
              child: Column(
                children: [
                  _NavigationItem(
                    icon:
                    Icons.home_outlined,
                    selectedIcon:
                    Icons.home_rounded,
                    label: 'Dashboard',
                    selected:
                    selectedIndex == 0,
                    onTap: () =>
                        _navigate(0),
                  ),

                  _NavigationItem(
                    icon:
                    Icons.history_outlined,
                    selectedIcon:
                    Icons.history_rounded,
                    label: 'Interview History',
                    selected:
                    selectedIndex == 1,
                    onTap: () =>
                        _navigate(1),
                  ),

                  _NavigationItem(
                    icon:
                    Icons.insights_outlined,
                    selectedIcon:
                    Icons.insights_rounded,
                    label: 'Progress',
                    selected:
                    selectedIndex == 2,
                    onTap: () =>
                        _navigate(2),
                  ),

                  _NavigationItem(
                    icon:
                    Icons.person_outline_rounded,
                    selectedIcon:
                    Icons.person_rounded,
                    label: 'Profile',
                    selected:
                    selectedIndex == 3,
                    onTap: () =>
                        _navigate(3),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        20,
        24,
        20,
        10,
      ),
      child: Row(
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              gradient:
              const LinearGradient(
                colors: [
                  AppColors.primary,
                  AppColors.accent,
                ],
              ),
              borderRadius:
              BorderRadius.circular(13),
              boxShadow: [
                BoxShadow(
                  color:
                  AppColors.primary
                      .withValues(
                    alpha: 0.20,
                  ),
                  blurRadius: 14,
                  offset:
                  const Offset(0, 6),
                ),
              ],
            ),
            child: Image.asset(
              'assets/images/app_logo.png',
              width: 21,
              height: 21,
              fit: BoxFit.contain,
            ),
          ),

          const SizedBox(width: 11),

          const Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Prep',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight:
                    FontWeight.w800,
                    color:
                    AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Interview smarter',
                  style: TextStyle(
                    fontSize: 10,
                    color:
                    AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NavigationItem
    extends StatelessWidget {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavigationItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(
      BuildContext context,
      ) {
    return Padding(
      padding:
      const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 3,
      ),
      child: Material(
        color: selected
            ? AppColors.primary
            .withValues(
          alpha: 0.08,
        )
            : Colors.transparent,
        borderRadius:
        BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius:
          BorderRadius.circular(14),
          child: Padding(
            padding:
            const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            child: Row(
              children: [
                Icon(
                  selected
                      ? selectedIcon
                      : icon,
                  size: 21,
                  color: selected
                      ? AppColors.primary
                      : AppColors
                      .textSecondary,
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: selected
                          ? AppColors.primary
                          : AppColors
                          .textSecondary,
                      fontWeight: selected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}