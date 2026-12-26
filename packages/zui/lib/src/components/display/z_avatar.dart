import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import '../../internal/z_pressable.dart';

/// 头像尺寸预设（像素）。
enum ZAvatarSize {
  xs(24),
  sm(32),
  md(40),
  lg(48),
  xl(64);

  const ZAvatarSize(this.dimension);
  final double dimension;
}

/// 头像外形。
enum ZAvatarShape { circle, rounded }

Color _readablePrimaryForeground(ZTokens t) {
  final isDark = t.brightness == Brightness.dark;
  final luminance = t.primary.computeLuminance();
  if (!isDark && luminance > 0.45) {
    return Color.lerp(t.primary, t.textPrimary, 0.55)!;
  }
  if (isDark && luminance < 0.12) {
    return Color.lerp(t.primary, t.textPrimary, 0.55)!;
  }
  return t.primary;
}

/// 通用头像原语：直连冻结 [ZTokens]，按 `image -> child -> text -> icon` 优雅降级。
class ZAvatar extends StatelessWidget {
  const ZAvatar({
    super.key,
    this.image,
    this.text,
    this.icon,
    this.child,
    this.size = ZAvatarSize.md,
    this.customSize,
    this.shape = ZAvatarShape.circle,
    this.backgroundColor,
    this.foregroundColor,
    this.showBorder = false,
    this.semanticLabel,
    this.onTap,
  });

  final ImageProvider? image;
  final String? text;
  final IconData? icon;
  final Widget? child;
  final ZAvatarSize size;
  final double? customSize;
  final ZAvatarShape shape;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final bool showBorder;
  final String? semanticLabel;
  final VoidCallback? onTap;

  String? _extractInitial(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    return trimmed.characters.first.toUpperCase();
  }

  Widget _buildFallback(double dim, Color fg) {
    if (child != null) return child!;
    final initial = _extractInitial(text);
    if (initial != null) {
      return Center(
        child: Text(
          initial,
          maxLines: 1,
          textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
          style: ZTextStyles.body.copyWith(
            color: fg,
            fontSize: (dim * 0.42).clamp(11.0, 26.0),
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }
    return Center(
      child: Icon(
        icon ?? Icons.person_rounded,
        size: (dim * 0.54).clamp(14.0, 34.0),
        color: fg,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final dim = customSize ?? size.dimension;
    final bg = backgroundColor ?? t.primarySoft;
    final fg = foregroundColor ?? _readablePrimaryForeground(t);
    final radius = shape == ZAvatarShape.circle
        ? BorderRadius.circular(ZRadius.pill)
        : BorderRadius.circular(ZRadius.md);

    final fallback = _buildFallback(dim, fg);
    final inner = image != null
        ? Image(
            image: image!,
            width: dim,
            height: dim,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            frameBuilder: (context, imgChild, frame, wasSynchronouslyLoaded) {
              if (wasSynchronouslyLoaded || frame != null) return imgChild;
              return fallback;
            },
            errorBuilder: (context, error, stackTrace) => fallback,
          )
        : fallback;

    Widget avatar = Container(
      width: dim,
      height: dim,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: radius,
        border: showBorder ? Border.all(color: t.surface, width: 2) : null,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: inner,
      ),
    );

    if (onTap != null) {
      avatar = ZPressable(
        onTap: onTap,
        borderRadius: radius,
        semanticButton: false,
        pressedOpacity: 0.80,
        child: avatar,
      );
    }

    if (semanticLabel != null || onTap != null) {
      avatar = Semantics(
        image: image != null,
        button: onTap != null,
        label: semanticLabel ?? text,
        child: avatar,
      );
    }

    return avatar;
  }
}

/// 叠放头像组：超过 [maxCount] 时自动渲染 `+N` 溢出计数头像。
class ZAvatarGroup extends StatelessWidget {
  const ZAvatarGroup({
    super.key,
    required this.items,
    this.maxCount = 4,
    this.overlap = 8,
    this.size = ZAvatarSize.md,
    this.overflowBuilder,
  }) : assert(maxCount >= 1, 'maxCount must be at least 1');

  final List<ZAvatar> items;
  final int maxCount;
  final double overlap;
  final ZAvatarSize size;
  final Widget Function(BuildContext context, int overflowCount)?
      overflowBuilder;

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final visibleCount = items.length > maxCount ? maxCount : items.length;
    final overflowCount = items.length - visibleCount;
    final dim = size.dimension;
    final step = (dim - overlap).clamp(4.0, dim);
    final totalSlots = visibleCount + (overflowCount > 0 ? 1 : 0);

    if (totalSlots == 0) {
      return const SizedBox.shrink();
    }

    final totalWidth = dim + (totalSlots - 1) * step;

    return SizedBox(
      width: totalWidth,
      height: dim,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var i = 0; i < visibleCount; i++)
            Positioned(
              left: i * step,
              top: 0,
              child: ZAvatar(
                image: items[i].image,
                text: items[i].text,
                icon: items[i].icon,
                size: size,
                shape: items[i].shape,
                backgroundColor: items[i].backgroundColor,
                foregroundColor: items[i].foregroundColor,
                showBorder: true,
                semanticLabel: items[i].semanticLabel,
                onTap: items[i].onTap,
                child: items[i].child,
              ),
            ),
          if (overflowCount > 0)
            Positioned(
              left: visibleCount * step,
              top: 0,
              child: overflowBuilder != null
                  ? overflowBuilder!(context, overflowCount)
                  : ZAvatar(
                      size: size,
                      backgroundColor: t.bgPage,
                      foregroundColor: t.textSecondary,
                      showBorder: true,
                      semanticLabel: '+$overflowCount',
                      child: Center(
                        child: Text(
                          '+$overflowCount',
                          maxLines: 1,
                          textHeightBehavior:
                              ZTextStyles.defaultTextHeightBehavior,
                          style: ZTextStyles.caption.copyWith(
                            color: t.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
            ),
        ],
      ),
    );
  }
}
