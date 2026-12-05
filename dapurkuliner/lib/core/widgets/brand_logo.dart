import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../theme/app_colors.dart';

class BrandLogo extends StatelessWidget {
  final double size;
  final bool showGlow;

  const BrandLogo({
    super.key,
    this.size = 64,
    this.showGlow = false,
  });

  @override
  Widget build(BuildContext context) {
    Widget logo = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.borderHairline, width: 1.5),
        boxShadow: showGlow
            ? [
                BoxShadow(
                  color: AppColors.primaryContainer.withValues(alpha: 0.25),
                  blurRadius: 24,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      padding: EdgeInsets.all(size * 0.14),
      child: SvgPicture.asset(
        'assets/icons/dapur_kuliner_logo.svg',
        fit: BoxFit.contain,
        placeholderBuilder: (context) => Icon(
          Icons.restaurant,
          size: size * 0.5,
          color: AppColors.primaryContainer,
        ),
      ),
    );

    return logo;
  }
}
