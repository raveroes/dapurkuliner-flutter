import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class DapurKulinerLogo extends StatelessWidget {
  final double size;
  final bool showGlow;

  const DapurKulinerLogo({
    super.key,
    this.size = 40,
    this.showGlow = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.background,
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.75),
          width: size >= 64 ? 2.0 : 1.5,
        ),
        boxShadow: showGlow
            ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.18),
                  blurRadius: size * 0.35,
                  spreadRadius: size * 0.04,
                ),
              ]
            : null,
      ),
      child: CustomPaint(
        painter: _DapurKulinerLogoPainter(),
      ),
    );
  }
}

class _DapurKulinerLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bowlPaint = Paint()
      ..color = AppColors.surface
      ..style = PaintingStyle.fill;

    final rimPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = (w * 0.055).clamp(1.4, 3.8)
      ..strokeCap = StrokeCap.round;

    final steamPaint = Paint()
      ..color = AppColors.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = (w * 0.05).clamp(1.2, 3.4)
      ..strokeCap = StrokeCap.round;

    final leafPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.fill;

    // Bowl body (semi-circle / rounded trapezoid)
    final bowlPath = Path()
      ..moveTo(w * 0.22, h * 0.54)
      ..lineTo(w * 0.78, h * 0.54)
      ..cubicTo(
        w * 0.77,
        h * 0.76,
        w * 0.65,
        h * 0.80,
        w * 0.50,
        h * 0.80,
      )
      ..cubicTo(
        w * 0.35,
        h * 0.80,
        w * 0.23,
        h * 0.76,
        w * 0.22,
        h * 0.54,
      )
      ..close();
    canvas.drawPath(bowlPath, bowlPaint);

    // Bowl base foot
    final footRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.82),
        width: w * 0.24,
        height: h * 0.055,
      ),
      Radius.circular(w * 0.03),
    );
    canvas.drawRRect(footRect, leafPaint);

    // Lime rim accent line
    canvas.drawLine(
      Offset(w * 0.20, h * 0.54),
      Offset(w * 0.80, h * 0.54),
      rimPaint,
    );

    // Geometric steam / aroma lines (mint green)
    final leftSteam = Path()
      ..moveTo(w * 0.37, h * 0.44)
      ..quadraticBezierTo(w * 0.33, h * 0.36, w * 0.39, h * 0.28);
    canvas.drawPath(leftSteam, steamPaint);

    final rightSteam = Path()
      ..moveTo(w * 0.63, h * 0.44)
      ..quadraticBezierTo(w * 0.67, h * 0.36, w * 0.61, h * 0.28);
    canvas.drawPath(rightSteam, steamPaint);

    // Center geometric culinary leaf / peak diamond (lime green)
    final leafPath = Path()
      ..moveTo(w * 0.50, h * 0.20)
      ..quadraticBezierTo(w * 0.60, h * 0.32, w * 0.50, h * 0.46)
      ..quadraticBezierTo(w * 0.40, h * 0.32, w * 0.50, h * 0.20)
      ..close();
    canvas.drawPath(leafPath, leafPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
