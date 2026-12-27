import 'package:flutter/material.dart';

import '../../core/l10n/z_locale_controller.dart';
import '../../core/theme/theme.dart';
import '../../internal/z_pressable.dart';

/// 图片容器裁切外形。
enum ZImageShape { rectangle, rounded, circle }

/// 纯 Flutter 图片原语：直连冻结 [ZTokens]，内置占位、错误降级与无障碍语义，零第三方依赖。
class ZImage extends StatelessWidget {
  const ZImage({
    super.key,
    this.image,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.shape = ZImageShape.rectangle,
    this.borderRadius,
    this.placeholder,
    this.errorWidget,
    this.semanticLabel,
    this.onTap,
  });

  final ImageProvider? image;
  final double? width;
  final double? height;
  final BoxFit fit;
  final ZImageShape shape;
  final BorderRadiusGeometry? borderRadius;
  final Widget? placeholder;
  final Widget? errorWidget;
  final String? semanticLabel;
  final VoidCallback? onTap;

  BorderRadiusGeometry _resolveRadius() {
    if (borderRadius != null) return borderRadius!;
    return switch (shape) {
      ZImageShape.rectangle => BorderRadius.zero,
      ZImageShape.rounded => BorderRadius.circular(ZRadius.md),
      ZImageShape.circle => BorderRadius.circular(ZRadius.pill),
    };
  }

  Widget _buildDefaultPlaceholder(ZTokens t) {
    return ColoredBox(
      color: t.skeleton,
      child: Center(
        child: Icon(
          Icons.image_outlined,
          size: 24,
          color: t.textTertiary,
        ),
      ),
    );
  }

  Widget _buildDefaultError(ZTokens t, String label) {
    return ColoredBox(
      color: t.bgPage,
      child: Center(
        child: Icon(
          Icons.broken_image_outlined,
          size: 24,
          color: t.textTertiary,
          semanticLabel: label,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final l10n = context.zL10n;
    final radius = _resolveRadius();
    final fallbackPlaceholder = placeholder ?? _buildDefaultPlaceholder(t);
    final fallbackError =
        errorWidget ?? _buildDefaultError(t, l10n.imageLoadFailed);

    final content = image == null
        ? fallbackError
        : Image(
            image: image!,
            width: width,
            height: height,
            fit: fit,
            gaplessPlayback: true,
            frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
              if (wasSynchronouslyLoaded || ZMotion.isReduced(context)) {
                return (wasSynchronouslyLoaded || frame != null)
                    ? child
                    : fallbackPlaceholder;
              }
              return Stack(
                fit: StackFit.passthrough,
                children: [
                  if (frame == null) fallbackPlaceholder,
                  AnimatedOpacity(
                    opacity: frame == null ? 0.0 : 1.0,
                    duration: ZMotion.resolve(context, ZMotion.normal),
                    curve: ZMotion.effectsCurve,
                    child: child,
                  ),
                ],
              );
            },
            errorBuilder: (context, error, stackTrace) => fallbackError,
          );

    Widget result = SizedBox(
      width: width,
      height: height,
      child: ClipRRect(
        borderRadius: radius,
        child: content,
      ),
    );

    if (onTap != null) {
      result = ZPressable(
        onTap: onTap,
        borderRadius: radius is BorderRadius ? radius : null,
        semanticButton: false,
        pressedOpacity: 0.85,
        child: result,
      );
    }

    if (semanticLabel != null || onTap != null) {
      result = Semantics(
        image: image != null,
        button: onTap != null,
        label: semanticLabel,
        child: result,
      );
    }

    return result;
  }
}
