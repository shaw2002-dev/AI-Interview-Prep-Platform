import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

class AiBackground extends StatelessWidget {
  final Widget child;
  final bool showDecorations;

  const AiBackground({
    super.key,
    required this.child,
    this.showDecorations = true,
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
            Color(0xFFF7FBFF),
            Color(0xFFF7F7FC),
          ],
        ),
      ),
      child: Stack(
        children: [
          if (showDecorations) ...[
            const Positioned(
              top: -140,
              right: -120,
              child: _GlowOrb(
                size: 320,
                color: AppColors.primary,
              ),
            ),

            const Positioned(
              bottom: -160,
              left: -130,
              child: _GlowOrb(
                size: 350,
                color: AppColors.accent,
              ),
            ),

            Positioned(
              top: 110,
              right: 45,
              child: _DecorativeRing(
                size: 80,
                color: AppColors.primary,
              ),
            ),

            Positioned(
              bottom: 140,
              left: 35,
              child: _DecorativeRing(
                size: 65,
                color: AppColors.accent,
              ),
            ),
          ],

          child,
        ],
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  final double size;
  final Color color;

  const _GlowOrb({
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
              color: color.withValues(alpha: 0.09),
              blurRadius: 120,
              spreadRadius: 35,
            ),
          ],
        ),
      ),
    );
  }
}

class _DecorativeRing extends StatelessWidget {
  final double size;
  final Color color;

  const _DecorativeRing({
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
          border: Border.all(
            color: color.withValues(alpha: 0.10),
            width: 1.5,
          ),
        ),
      ),
    );
  }
}