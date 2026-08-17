import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../widgets/ai_background.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  final AuthController controller = Get.find<AuthController>();

  late AnimationController _entranceController;
  late AnimationController _pulseController;
  late AnimationController _orbitController;
  late AnimationController _shimmerController;

  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _logoRotation;

  @override
  void initState() {
    super.initState();

    // Logo entrance animation
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    // Breathing / pulsing animation
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    // Orbit animation
    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat();

    // Shine animation
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();

    _fadeAnimation = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(
        0.0,
        0.65,
        curve: Curves.easeOut,
      ),
    );

    _scaleAnimation = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(
        0.0,
        0.8,
        curve: Curves.easeOutBack,
      ),
    );

    _logoRotation = Tween<double>(
      begin: -0.025,
      end: 0.025,
    ).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );

    // Start entrance animation
    _entranceController.forward();

    // Check authentication after splash animation
    _checkAuthentication();
  }

  Future<void> _checkAuthentication() async {
    // Keeps splash screen visible for 3.5 seconds
    await Future.delayed(
      const Duration(milliseconds: 3500),
    );

    if (!mounted) return;

    await controller.checkAuthentication();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _pulseController.dispose();
    _orbitController.dispose();
    _shimmerController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AiBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spacingLarge,
              ),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: _buildContent(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildAnimatedLogo(),

        const SizedBox(height: 34),

        const Text(
          'AI Interview Prep',
          textAlign: TextAlign.center,
          style: AppTextStyles.heading1,
        ),

        const SizedBox(height: 10),

        const Text(
          'Practice smarter. Interview better.',
          textAlign: TextAlign.center,
          style: AppTextStyles.body,
        ),

        const SizedBox(height: 40),

        _buildLoadingIndicator(),

        const SizedBox(height: 14),

        const Text(
          'Preparing your interview workspace...',
          textAlign: TextAlign.center,
          style: AppTextStyles.caption,
        ),
      ],
    );
  }

  Widget _buildAnimatedLogo() {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _pulseController,
        _orbitController,
        _shimmerController,
      ]),
      builder: (context, child) {
        final pulse = Curves.easeInOut.transform(
          _pulseController.value,
        );

        final orbit = _orbitController.value;

        final shimmer = Curves.easeInOut.transform(
          _shimmerController.value,
        );

        // Breathing movement
        final floatY =
            math.sin(orbit * math.pi * 2) * 5;

        // Main logo size
        final logoSize = 145 + (pulse * 6);

        // Glow intensity
        final glowIntensity = 0.12 + (pulse * 0.16);

        return SizedBox(
          height: 230,
          width: 230,
          child: Stack(
            alignment: Alignment.center,
            children: [

              // ==================================================
              // LARGE AMBIENT GLOW
              // ==================================================

              Container(
                height: 215,
                width: 215,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.primary.withValues(
                        alpha: 0.18 + pulse * 0.10,
                      ),
                      AppColors.accent.withValues(
                        alpha: 0.08 + pulse * 0.06,
                      ),
                      Colors.transparent,
                    ],
                    stops: const [
                      0.0,
                      0.45,
                      1.0,
                    ],
                  ),
                ),
              ),

              // ==================================================
              // SECOND GLOW LAYER
              // ==================================================

              Container(
                height: 190 + pulse * 15,
                width: 190 + pulse * 15,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(
                        alpha: glowIntensity,
                      ),
                      blurRadius: 70,
                      spreadRadius: 20,
                    ),
                  ],
                ),
              ),

              // ==================================================
              // INNER GLOW
              // ==================================================

              Container(
                height: 170 + pulse * 10,
                width: 170 + pulse * 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accent.withValues(
                        alpha: 0.10 + pulse * 0.10,
                      ),
                      blurRadius: 38,
                      spreadRadius: 10,
                    ),
                  ],
                ),
              ),

              // ==================================================
              // ROTATING ORBIT
              // ==================================================

              Transform.rotate(
                angle: orbit * math.pi * 2,
                child: CustomPaint(
                  size: const Size(205, 205),
                  painter: _OrbitPainter(
                    progress: orbit,
                  ),
                ),
              ),

              // ==================================================
              // FLOATING PARTICLES
              // ==================================================

              ..._buildGlowParticles(orbit),

              // ==================================================
              // MAIN ICON
              // ==================================================

              Transform.translate(
                offset: Offset(0, floatY),
                child: Transform.rotate(
                  angle: _logoRotation.value,
                  child: Container(
                    height: logoSize,
                    width: logoSize,
                    padding: const EdgeInsets.all(12),

                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(40),

                      gradient: const LinearGradient(
                        colors: [
                          AppColors.primary,
                          AppColors.accent,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),

                      boxShadow: [
                        // Main glow
                        BoxShadow(
                          color: AppColors.primary.withValues(
                            alpha: 0.22 + pulse * 0.12,
                          ),
                          blurRadius: 35 + pulse * 15,
                          spreadRadius: 4 + pulse * 3,
                        ),

                        // Secondary glow
                        BoxShadow(
                          color: AppColors.accent.withValues(
                            alpha: 0.12 + pulse * 0.08,
                          ),
                          blurRadius: 65 + pulse * 15,
                          spreadRadius: 8,
                        ),
                      ],
                    ),

                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(30),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [

                          // SVG
                          SvgPicture.asset(
                            'assets/images/ai_interview_logo.svg',
                            fit: BoxFit.contain,
                          ),

                          // ==================================================
                          // MOVING LIGHT
                          // ==================================================

                          IgnorePointer(
                            child: FractionallySizedBox(
                              widthFactor: 0.45,
                              alignment: Alignment(
                                -1.0 + (shimmer * 4.0),
                                0,
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                    colors: [
                                      Colors.white.withValues(
                                        alpha: 0.0,
                                      ),
                                      Colors.white.withValues(
                                        alpha: 0.30,
                                      ),
                                      Colors.white.withValues(
                                        alpha: 0.0,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ==========================================
  // ORBITING DOTS
  // ==========================================

  List<Widget> _buildOrbitDots(double progress) {
    const radius = 92.0;
    const dotCount = 3;

    return List.generate(
      dotCount,
          (index) {
        final angle =
            (progress * math.pi * 2) +
                ((math.pi * 2) / dotCount) * index;

        final x = math.cos(angle) * radius;
        final y = math.sin(angle) * radius;

        final size = index == 0 ? 7.0 : 4.5;

        return Transform.translate(
          offset: Offset(x, y),
          child: Container(
            height: size,
            width: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,

              color: index == 0
                  ? AppColors.accent
                  : AppColors.primary,

              boxShadow: [
                BoxShadow(
                  color: (index == 0
                      ? AppColors.accent
                      : AppColors.primary)
                      .withValues(alpha: 0.45),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ==========================================
  // LOADING INDICATOR
  // ==========================================

  Widget _buildLoadingIndicator() {
    return SizedBox(
      height: 30,
      width: 30,
      child: CircularProgressIndicator(
        strokeWidth: 2.5,
        color: AppColors.primary,
        backgroundColor: AppColors.primary.withValues(
          alpha: 0.08,
        ),
      ),
    );
  }
}

List<Widget> _buildGlowParticles(double progress) {
  const particleCount = 12;
  const radius = 95.0;

  return List.generate(
    particleCount,
        (index) {
      final baseAngle =
          (math.pi * 2 / particleCount) * index;

      final angle =
          baseAngle +
              (progress * math.pi * 2);

      // Different particle distances
      final particleRadius =
          radius + (index % 3) * 12;

      final x =
          math.cos(angle) * particleRadius;

      final y =
          math.sin(angle) * particleRadius;

      // Particle size
      final size = index % 3 == 0
          ? 5.0
          : index % 2 == 0
          ? 3.5
          : 2.5;

      // Particle opacity changes over time
      final opacity =
          0.25 +
              (math.sin(
                progress * math.pi * 2 +
                    index,
              ) +
                  1) *
                  0.20;

      return Transform.translate(
        offset: Offset(x, y),
        child: Container(
          height: size,
          width: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,

            color: index % 2 == 0
                ? AppColors.primary.withValues(
              alpha: opacity,
            )
                : AppColors.accent.withValues(
              alpha: opacity,
            ),

            boxShadow: [
              BoxShadow(
                color: index % 2 == 0
                    ? AppColors.primary.withValues(
                  alpha: opacity,
                )
                    : AppColors.accent.withValues(
                  alpha: opacity,
                ),
                blurRadius: 12,
                spreadRadius: 2,
              ),
            ],
          ),
        ),
      );
    },
  );
}

// ======================================================
// CUSTOM OUTER ORBIT PAINTER
// ======================================================

class _OrbitPainter extends CustomPainter {
  final double progress;

  const _OrbitPainter({
    required this.progress,
  });

  @override
  void paint(
      Canvas canvas,
      Size size,
      ) {
    final center = Offset(
      size.width / 2,
      size.height / 2,
    );

    final radius = size.width / 2 - 8;

    final basePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    // ==========================================
    // PRIMARY ARC
    // ==========================================

    basePaint.color = AppColors.primary.withValues(
      alpha: 0.16,
    );

    canvas.drawArc(
      Rect.fromCircle(
        center: center,
        radius: radius,
      ),
      0,
      math.pi * 0.72,
      false,
      basePaint,
    );

    // ==========================================
    // ACCENT ARC
    // ==========================================

    basePaint.color = AppColors.accent.withValues(
      alpha: 0.18,
    );

    canvas.drawArc(
      Rect.fromCircle(
        center: center,
        radius: radius - 10,
      ),
      math.pi * 1.05,
      math.pi * 0.62,
      false,
      basePaint,
    );

    // ==========================================
    // MOVING GLOWING POINT
    // ==========================================

    final highlightAngle =
        progress * math.pi * 2;

    final point = Offset(
      center.dx +
          math.cos(highlightAngle) * radius,
      center.dy +
          math.sin(highlightAngle) * radius,
    );

    final glowPaint = Paint()
      ..color = AppColors.accent.withValues(
        alpha: 0.65,
      )
      ..maskFilter = const MaskFilter.blur(
        BlurStyle.normal,
        6,
      );

    canvas.drawCircle(
      point,
      3.5,
      glowPaint,
    );
  }

  @override
  bool shouldRepaint(
      covariant _OrbitPainter oldDelegate,
      ) {
    return oldDelegate.progress != progress;
  }
}