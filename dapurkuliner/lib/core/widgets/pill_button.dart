import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

enum PillButtonVariant {
  primary,
  secondary,
  outline,
}

class PillButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final PillButtonVariant variant;
  final double height;
  final bool fullWidth;
  final bool isLoading;

  const PillButton({
    super.key,
    required this.text,
    this.onPressed,
    this.leadingIcon,
    this.trailingIcon,
    this.variant = PillButtonVariant.primary,
    this.height = 48,
    this.fullWidth = true,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color fgColor;
    BorderSide borderSide = BorderSide.none;
    List<BoxShadow>? shadows;

    switch (variant) {
      case PillButtonVariant.primary:
        bgColor = AppColors.primaryContainer;
        fgColor = AppColors.actionLight;
        shadows = [
          BoxShadow(
            color: AppColors.primaryContainer.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ];
        break;
      case PillButtonVariant.secondary:
        bgColor = AppColors.surfaceElevated;
        fgColor = AppColors.textOnSurface;
        borderSide = const BorderSide(color: AppColors.borderOnSurface, width: 1);
        break;
      case PillButtonVariant.outline:
        bgColor = Colors.transparent;
        fgColor = AppColors.textPrimary;
        borderSide = const BorderSide(color: AppColors.borderHairline, width: 1);
        break;
    }

    Widget content = Row(
      mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading)
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: fgColor,
            ),
          )
        else ...[
          if (leadingIcon != null) ...[
            Icon(leadingIcon, size: 20, color: fgColor),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              text,
              style: AppTypography.labelLg.copyWith(color: fgColor),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (trailingIcon != null) ...[
            const SizedBox(width: 8),
            Icon(trailingIcon, size: 20, color: fgColor),
          ],
        ],
      ],
    );

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: height,
      width: fullWidth ? double.infinity : null,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(9999),
        border: borderSide != BorderSide.none ? Border.fromBorderSide(borderSide) : null,
        boxShadow: shadows,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(9999),
          onTap: isLoading ? null : onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: content,
          ),
        ),
      ),
    );
  }
}
