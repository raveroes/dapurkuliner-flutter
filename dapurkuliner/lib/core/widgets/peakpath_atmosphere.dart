import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class PeakPathAtmosphereBackground extends StatefulWidget {
  const PeakPathAtmosphereBackground({super.key});

  @override
  State<PeakPathAtmosphereBackground> createState() =>
      _PeakPathAtmosphereBackgroundState();
}

class _PeakPathAtmosphereBackgroundState
    extends State<PeakPathAtmosphereBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return CustomPaint(
              painter: _PeakPathAtmospherePainter(_controller.value),
              size: Size.infinite,
            );
          },
        ),
      ),
    );
  }
}

class _PeakPathAtmospherePainter extends CustomPainter {
  final double progress;

  _PeakPathAtmospherePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = AppColors.background);

    final angle = progress * math.pi;
    final limeCenter = Offset(
      size.width * (0.2 + 0.14 * math.sin(angle)),
      size.height * (0.14 + 0.08 * math.cos(angle)),
    );
    final limeRadius = size.shortestSide * 0.72;
    final limePaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.primary.withValues(alpha: 0.09 + 0.03 * progress),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: limeCenter, radius: limeRadius));
    canvas.drawCircle(limeCenter, limeRadius, limePaint);

    final mintCenter = Offset(
      size.width * (0.82 - 0.12 * math.cos(angle)),
      size.height * (0.72 - 0.10 * math.sin(angle)),
    );
    final mintRadius = size.shortestSide * 0.65;
    final mintPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.accent.withValues(alpha: 0.06),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: mintCenter, radius: mintRadius));
    canvas.drawCircle(mintCenter, mintRadius, mintPaint);

    // Subtle dither dot-grid
    const spacing = 24.0;
    final dotPaint = Paint()
      ..color = AppColors.textPrimary.withValues(alpha: 0.06);
    for (double y = 12; y < size.height; y += spacing) {
      for (double x = 12; x < size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), 0.9, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PeakPathAtmospherePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
