import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

class AiBackground extends StatelessWidget {
  final Widget child;

  const AiBackground({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF8F7FF),
            Color(0xFFF4FBFF),
            Color(0xFFF7F7FC),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -120,
            right: -100,
            child: _GlowCircle(
              size: 280,
              color: AppColors.primary,
            ),
          ),

          Positioned(
            bottom: -140,
            left: -100,
            child: _GlowCircle(
              size: 300,
              color: AppColors.accent,
            ),
          ),

          child,
        ],
      ),
    );
  }
}

class _GlowCircle extends StatelessWidget {
  final double size;
  final Color color;

  const _GlowCircle({
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.10),
              blurRadius: 100,
              spreadRadius: 30,
            ),
          ],
        ),
      ),
    );
  }
}