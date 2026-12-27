import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import '../../internal/z_pressable.dart';
import 'z_divider.dart';

/// 卡片表面形态变体。
enum ZCardVariant { elevated, outlined, filled }

/// 通用 Slot 化卡片原语：直连冻结 [ZTokens]，避免堆砌扁平样式开关。
///
/// 无 [onTap] 时使用纯静态 [DecoratedBox]（零额外状态与控制器）；
/// 传入 [onTap] 时自动切换为 [ZPressable] 并支持按压反馈。
class ZCard extends StatelessWidget {
  const ZCard({
    super.key,
    this.header,
    this.title,
    this.subtitle,
    this.extra,
    this.body,
    this.footer,
    this.variant = ZCardVariant.elevated,
    this.padding,
    this.radius,
    this.showHeaderDivider = false,
    this.showFooterDivider = false,
    this.onTap,
  });

  final Widget? header;
  final String? title;
  final String? subtitle;
  final Widget? extra;
  final Widget? body;
  final Widget? footer;
  final ZCardVariant variant;
  final EdgeInsetsGeometry? padding;
  final double? radius;
  final bool showHeaderDivider;
  final bool showFooterDivider;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final isDark = t.brightness == Brightness.dark;
    final effectiveRadius = radius ?? ZRadius.lg;
    final borderRadius = BorderRadius.circular(effectiveRadius);
    final effectivePadding = padding ?? const EdgeInsets.all(ZSpacing.s4);

    final Color bg = switch (variant) {
      ZCardVariant.elevated => t.surface,
      ZCardVariant.outlined => t.surface,
      ZCardVariant.filled => t.bgPage,
    };

    final Border? border = variant == ZCardVariant.outlined
        ? Border.all(color: t.border, width: 1)
        : null;

    final List<BoxShadow>? shadows = variant == ZCardVariant.elevated
        ? [
            BoxShadow(
              color: t.textPrimary.withValues(alpha: isDark ? 0.22 : 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ]
        : null;

    final hasBuiltInHeader = header == null &&
        ((title != null && title!.isNotEmpty) ||
            (subtitle != null && subtitle!.isNotEmpty) ||
            extra != null);
    final hasHeader = header != null || hasBuiltInHeader;

    final children = <Widget>[];
    if (hasHeader) {
      final headerWidget = header ??
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title != null && title!.isNotEmpty)
                      Text(
                        title!,
                        textHeightBehavior:
                            ZTextStyles.defaultTextHeightBehavior,
                        style: ZTextStyles.section.copyWith(
                          color: t.textPrimary,
                        ),
                      ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      if (title != null && title!.isNotEmpty)
                        const SizedBox(height: ZSpacing.s1),
                      Text(
                        subtitle!,
                        textHeightBehavior:
                            ZTextStyles.defaultTextHeightBehavior,
                        style: ZTextStyles.caption.copyWith(
                          color: t.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (extra != null) ...[
                const SizedBox(width: ZSpacing.s3),
                extra!,
              ],
            ],
          );

      children.add(
        Padding(
          padding: effectivePadding,
          child: headerWidget,
        ),
      );
      if (showHeaderDivider && (body != null || footer != null)) {
        children.add(const ZDivider());
      }
    }

    if (body != null) {
      final topPadding = hasHeader && !showHeaderDivider ? 0.0 : null;
      final resolvedBodyPadding = topPadding == null
          ? effectivePadding
          : effectivePadding
              .resolve(Directionality.of(context))
              .copyWith(top: 0);
      children.add(
        Padding(
          padding: resolvedBodyPadding,
          child: body!,
        ),
      );
    }

    if (footer != null) {
      if (showFooterDivider && (hasHeader || body != null)) {
        children.add(const ZDivider());
      }
      final resolvedFooterPadding =
          !showFooterDivider && (hasHeader || body != null)
              ? effectivePadding
                  .resolve(Directionality.of(context))
                  .copyWith(top: 0)
              : effectivePadding;
      children.add(
        Padding(
          padding: resolvedFooterPadding,
          child: footer!,
        ),
      );
    }

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );

    if (onTap == null) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: borderRadius,
          border: border,
          boxShadow: shadows,
        ),
        child: ClipRRect(
          borderRadius: borderRadius,
          child: content,
        ),
      );
    }

    final pressedColor = Color.lerp(bg, t.textPrimary, 0.04)!;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        border: border,
        boxShadow: shadows,
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: ZPressable(
          onTap: onTap,
          normalColor: bg,
          pressedColor: pressedColor,
          pressedScale: 0.985,
          borderRadius: borderRadius,
          child: content,
        ),
      ),
    );
  }
}
