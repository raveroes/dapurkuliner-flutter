import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class CustomImage extends StatelessWidget {
  final String? imageUrl;
  final String? assetPath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final Widget? fallback;

  const CustomImage({
    super.key,
    this.imageUrl,
    this.assetPath,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.fallback,
  });

  static Uint8List? decodeBase64Image(String? source) {
    if (source == null || !source.startsWith('data:image/')) return null;
    final commaIndex = source.indexOf(',');
    if (commaIndex == -1) return null;
    try {
      return base64Decode(source.substring(commaIndex + 1));
    } catch (_) {
      return null;
    }
  }

  static ImageProvider? resolveImageProvider(String? source) {
    if (source == null || source.isEmpty) return null;
    if (source.startsWith('data:image/')) {
      final bytes = decodeBase64Image(source);
      if (bytes != null) return MemoryImage(bytes);
      return null;
    }
    if (source.startsWith('http://') || source.startsWith('https://')) {
      return NetworkImage(source);
    }
    return AssetImage(source);
  }

  @override
  Widget build(BuildContext context) {
    Widget imageWidget;
    final src = imageUrl;

    if (src != null && src.isNotEmpty) {
      if (src.startsWith('data:image/')) {
        final bytes = decodeBase64Image(src);
        imageWidget = bytes != null
            ? Image.memory(
                bytes,
                width: width,
                height: height,
                fit: fit,
                errorBuilder: (_, __, ___) => _buildFallback(),
              )
            : _buildFallback();
      } else if (src.startsWith('http://') || src.startsWith('https://')) {
        imageWidget = Image.network(
          src,
          width: width,
          height: height,
          fit: fit,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              width: width,
              height: height,
              color: AppColors.surfaceElevated,
              child: Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  value: loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded /
                          loadingProgress.expectedTotalBytes!
                      : null,
                  color: AppColors.primaryContainer,
                ),
              ),
            );
          },
          errorBuilder: (_, __, ___) => _buildFallback(),
        );
      } else {
        imageWidget = Image.asset(
          src,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (_, __, ___) => _buildFallback(),
        );
      }
    } else if (assetPath != null && assetPath!.isNotEmpty) {
      imageWidget = Image.asset(
        assetPath!,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => _buildFallback(),
      );
    } else {
      imageWidget = _buildFallback();
    }

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: imageWidget,
      );
    }
    return imageWidget;
  }

  Widget _buildFallback() {
    if (fallback != null) return fallback!;
    return Container(
      width: width,
      height: height,
      color: AppColors.surfaceElevated,
      child: const Center(
        child: Icon(
          Icons.restaurant,
          color: AppColors.textSecondary,
          size: 28,
        ),
      ),
    );
  }
}
