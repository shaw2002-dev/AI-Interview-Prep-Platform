import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_dimensions.dart';

class DashboardSkeleton extends StatefulWidget {
  const DashboardSkeleton({
    super.key,
  });

  @override
  State<DashboardSkeleton> createState() =>
      _DashboardSkeletonState();
}

class _DashboardSkeletonState
    extends State<DashboardSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(
        milliseconds: 1200,
      ),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final opacity =
            0.45 + (_controller.value * 0.25);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              _SkeletonBox(
                height: 52,
                borderRadius: 14,
                opacity: opacity,
              ),

              const SizedBox(height: 24),

              _SkeletonBox(
                height: 230,
                borderRadius: 24,
                opacity: opacity,
              ),

              const SizedBox(height: 16),

              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: List.generate(
                  4,
                      (index) {
                    return SizedBox(
                      width: MediaQuery.of(context)
                          .size
                          .width >
                          700
                          ? (MediaQuery.of(context)
                          .size
                          .width -
                          84) /
                          4
                          : MediaQuery.of(context)
                          .size
                          .width >
                          500
                          ? (MediaQuery.of(context)
                          .size
                          .width -
                          72) /
                          2
                          : double.infinity,
                      child: _SkeletonBox(
                        height: 120,
                        borderRadius: 18,
                        opacity: opacity,
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 16),

              _SkeletonBox(
                height: 280,
                borderRadius: 20,
                opacity: opacity,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  final double height;
  final double borderRadius;
  final double opacity;

  const _SkeletonBox({
    required this.height,
    required this.borderRadius,
    required this.opacity,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.border.withValues(
          alpha: opacity,
        ),
        borderRadius: BorderRadius.circular(
          borderRadius,
        ),
      ),
    );
  }
}