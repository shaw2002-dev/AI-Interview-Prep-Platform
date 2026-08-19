import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../models/dashboard_model.dart';

class PerformanceChart extends StatelessWidget {
  final List<PerformancePoint> points;

  const PerformanceChart({
    super.key,
    required this.points,
  });

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return SizedBox(
        height: 220,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(
                    alpha: 0.08,
                  ),
                  borderRadius:
                  BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.insights_outlined,
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                'Your performance journey starts here.',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),

              const SizedBox(height: 5),

              const Text(
                'Complete an interview to see your progress.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SizedBox(
      height: 240,
      width: double.infinity,
      child: CustomPaint(
        painter: _PerformanceChartPainter(
          points: points,
        ),
      ),
    );
  }
}

class _PerformanceChartPainter extends CustomPainter {
  final List<PerformancePoint> points;

  _PerformanceChartPainter({
    required this.points,
  });

  @override
  void paint(
      Canvas canvas,
      Size size,
      ) {
    const leftPadding = 38.0;
    const rightPadding = 12.0;
    const topPadding = 20.0;
    const bottomPadding = 32.0;

    final chartWidth =
        size.width -
            leftPadding -
            rightPadding;

    final chartHeight =
        size.height -
            topPadding -
            bottomPadding;

    final chartLeft = leftPadding;
    final chartTop = topPadding;

    final chartBottom =
        chartTop + chartHeight;

    final chartRight =
        chartLeft + chartWidth;

    _drawGrid(
      canvas,
      size,
      chartLeft,
      chartTop,
      chartRight,
      chartBottom,
    );

    final pointsToDraw = _calculatePoints(
      chartLeft,
      chartTop,
      chartWidth,
      chartHeight,
    );

    _drawArea(
      canvas,
      pointsToDraw,
      chartBottom,
    );

    _drawLine(
      canvas,
      pointsToDraw,
    );

    _drawPoints(
      canvas,
      pointsToDraw,
    );

    _drawLabels(
      canvas,
      size,
      chartLeft,
      chartRight,
      chartBottom,
    );
  }

  List<Offset> _calculatePoints(
      double chartLeft,
      double chartTop,
      double chartWidth,
      double chartHeight,
      ) {
    final result = <Offset>[];

    for (var i = 0; i < points.length; i++) {
      final point = points[i];

      final x = points.length == 1
          ? chartLeft + chartWidth / 2
          : chartLeft +
          (i / (points.length - 1)) *
              chartWidth;

      final normalizedScore =
          point.score.clamp(0, 100) / 100;

      final y =
          chartTop +
              chartHeight -
              (normalizedScore * chartHeight);

      result.add(
        Offset(x, y),
      );
    }

    return result;
  }

  void _drawGrid(
      Canvas canvas,
      Size size,
      double left,
      double top,
      double right,
      double bottom,
      ) {
    final gridPaint = Paint()
      ..color = AppColors.border.withValues(
        alpha: 0.65,
      )
      ..strokeWidth = 1;

    const divisions = 4;

    for (var i = 0; i <= divisions; i++) {
      final y =
          top +
              (i / divisions) *
                  (bottom - top);

      canvas.drawLine(
        Offset(left, y),
        Offset(right, y),
        gridPaint,
      );
    }
  }

  void _drawArea(
      Canvas canvas,
      List<Offset> points,
      double bottom,
      ) {
    if (points.isEmpty) {
      return;
    }

    final path = Path();

    path.moveTo(
      points.first.dx,
      bottom,
    );

    path.lineTo(
      points.first.dx,
      points.first.dy,
    );

    for (var i = 1; i < points.length; i++) {
      final previous = points[i - 1];
      final current = points[i];

      final controlPoint1 = Offset(
        previous.dx +
            (current.dx - previous.dx) / 2,
        previous.dy,
      );

      final controlPoint2 = Offset(
        current.dx -
            (current.dx - previous.dx) / 2,
        current.dy,
      );

      path.cubicTo(
        controlPoint1.dx,
        controlPoint1.dy,
        controlPoint2.dx,
        controlPoint2.dy,
        current.dx,
        current.dy,
      );
    }

    path.lineTo(
      points.last.dx,
      bottom,
    );

    path.close();

    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0x336C63FF),
          Color(0x0500D4FF),
        ],
      ).createShader(
        Rect.fromLTWH(
          0,
          0,
          0,
          bottom,
        ),
      );

    canvas.drawPath(
      path,
      paint,
    );
  }

  void _drawLine(
      Canvas canvas,
      List<Offset> points,
      ) {
    if (points.length < 2) {
      return;
    }

    final path = Path();

    path.moveTo(
      points.first.dx,
      points.first.dy,
    );

    for (var i = 1; i < points.length; i++) {
      final previous = points[i - 1];
      final current = points[i];

      final controlPoint1 = Offset(
        previous.dx +
            (current.dx - previous.dx) / 2,
        previous.dy,
      );

      final controlPoint2 = Offset(
        current.dx -
            (current.dx - previous.dx) / 2,
        current.dy,
      );

      path.cubicTo(
        controlPoint1.dx,
        controlPoint1.dy,
        controlPoint2.dx,
        controlPoint2.dy,
        current.dx,
        current.dy,
      );
    }

    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [
          AppColors.primary,
          AppColors.accent,
        ],
      ).createShader(
        Rect.fromLTWH(
          0,
          0,
          300,
          0,
        ),
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(
      path,
      paint,
    );
  }

  void _drawPoints(
      Canvas canvas,
      List<Offset> points,
      ) {
    final outerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final innerPaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          AppColors.primary,
          AppColors.accent,
        ],
      ).createShader(
        const Rect.fromLTWH(
          0,
          0,
          20,
          20,
        ),
      )
      ..style = PaintingStyle.fill;

    for (final point in points) {
      canvas.drawCircle(
        point,
        6,
        outerPaint,
      );

      canvas.drawCircle(
        point,
        4,
        innerPaint,
      );
    }
  }

  void _drawLabels(
      Canvas canvas,
      Size size,
      double left,
      double right,
      double bottom,
      ) {
    final textStyle = const TextStyle(
      fontSize: 10,
      color: AppColors.textMuted,
      fontWeight: FontWeight.w500,
    );

    final labelPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    final scoreLabels = [
      '100',
      '75',
      '50',
      '25',
      '0',
    ];

    for (var i = 0;
    i < scoreLabels.length;
    i++) {
      final y =
          20 +
              (i / 4) *
                  (bottom - 20);

      labelPainter.text = TextSpan(
        text: scoreLabels[i],
        style: textStyle,
      );

      labelPainter.layout();

      labelPainter.paint(
        canvas,
        Offset(
          0,
          y - labelPainter.height / 2,
        ),
      );
    }

    if (points.isEmpty) {
      return;
    }

    for (var i = 0; i < points.length; i++) {
      final x = points.length == 1
          ? left + (right - left) / 2
          : left +
          (i / (points.length - 1)) *
              (right - left);

      labelPainter.text = TextSpan(
        text: '${i + 1}',
        style: textStyle,
      );

      labelPainter.layout();

      labelPainter.paint(
        canvas,
        Offset(
          x - labelPainter.width / 2,
          bottom + 8,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(
      covariant _PerformanceChartPainter oldDelegate,
      ) {
    return oldDelegate.points != points;
  }
}