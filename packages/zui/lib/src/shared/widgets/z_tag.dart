import 'package:flutter/material.dart';

import '../../core/l10n/z_locale_controller.dart';
import '../../core/theme/theme.dart';

/// 标签语义色（严格白标，全部派生自 [ZTokens]）。
enum ZTagColor { defaultColor, primary, success, warning, danger, price }

/// 标签填充变体。
enum ZTagVariant { soft, solid, outlined }

/// 标签尺寸档位。
enum ZTagSize { sm, md, lg }

/// 标签圆角形态：
/// - [rounded] 常规圆角（[ZRadius.sm]）
/// - [pill] 胶囊全圆角（[ZRadius.pill]）
/// - [mark] 左侧直角、右侧半圆角（对齐 Vant `mark` 形态）
enum ZTagShape { rounded, pill, mark }

/// 通用标签组件：仅引用组件层 tokens（`context.zTokens.tag`），
/// 严格收敛到 `ZSpacing` / `ZRadius` / `ZTextStyles`。
/// 当启用 [onTap] 或 [closable] 时，自动保证最小 44×44 触控热区，
/// 视觉胶囊尺寸保持紧凑不膨胀。
class ZTag extends StatelessWidget {
  const ZTag({
    super.key,
    required this.label,
    this.color = ZTagColor.defaultColor,
    this.variant = ZTagVariant.soft,
    this.size = ZTagSize.md,
    this.shape = ZTagShape.rounded,
    this.icon,
    this.closable = false,
    this.disabled = false,
    this.maxLines = 1,
    this.onTap,
    this.onClose,
    this.closeSemanticLabel,
  });

  final String label;
  final ZTagColor color;
  final ZTagVariant variant;
  final ZTagSize size;
  final ZTagShape shape;
  final Widget? icon;
  final bool closable;
  final bool disabled;
  final int maxLines;
  final VoidCallback? onTap;
  final VoidCallback? onClose;
  final String? closeSemanticLabel;

  static const Key closeButtonKey = ValueKey<String>('z_tag_close_button');

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.tag;
    final palette = _resolvePalette(t);
    final geometry = _resolveGeometry(t);
    final borderRadius = _resolveBorderRadius(t);
    final effectiveCloseLabel = closeSemanticLabel ?? context.zL10n.actionClose;

    final visualPill = ConstrainedBox(
      constraints: BoxConstraints(minHeight: geometry.minHeight),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.bg,
          borderRadius: borderRadius,
          border: palette.border == null
              ? null
              : Border.all(
                  color: palette.border!,
                  width: t.borderWidth,
                ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: geometry.paddingH,
            vertical: geometry.paddingV,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (icon != null) ...[
                IconTheme(
                  data: IconThemeData(
                    size: geometry.iconSize,
                    color: palette.fg,
                  ),
                  child: icon!,
                ),
                SizedBox(width: t.iconGap),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: maxLines,
                  overflow: TextOverflow.ellipsis,
                  textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                  style: geometry.textStyle.copyWith(color: palette.fg),
                ),
              ),
              if (closable) ...[
                SizedBox(width: t.iconGap),
                Icon(
                  Icons.close,
                  size: geometry.iconSize,
                  color: palette.fg,
                ),
              ],
            ],
          ),
        ),
      ),
    );

    if (onTap == null && !closable) {
      return Semantics(
        label: label,
        enabled: !disabled,
        excludeSemantics: true,
        child: visualPill,
      );
    }

    if (onTap != null && !closable) {
      return Semantics(
        button: true,
        enabled: !disabled,
        label: label,
        excludeSemantics: true,
        child: MouseRegion(
          cursor: disabled
              ? SystemMouseCursors.forbidden
              : SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: disabled ? null : onTap,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: t.minTouchTarget,
                minHeight: t.minTouchTarget,
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: visualPill,
              ),
            ),
          ),
        ),
      );
    }

    if (closable && onTap == null) {
      return Semantics(
        button: true,
        enabled: !disabled,
        label: effectiveCloseLabel,
        excludeSemantics: true,
        child: MouseRegion(
          cursor: disabled
              ? SystemMouseCursors.forbidden
              : SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: disabled ? null : onClose,
            child: ConstrainedBox(
              key: closeButtonKey,
              constraints: BoxConstraints(
                minWidth: t.minTouchTarget,
                minHeight: t.minTouchTarget,
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: visualPill,
              ),
            ),
          ),
        ),
      );
    }

    // Both onTap != null && closable: expose two distinct >= 44x44 touch targets.
    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: t.minTouchTarget * 2,
        minHeight: t.minTouchTarget,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          ExcludeSemantics(child: visualPill),
          Positioned.fill(
            right: t.minTouchTarget,
            child: Semantics(
              button: true,
              enabled: !disabled,
              label: label,
              excludeSemantics: true,
              child: MouseRegion(
                cursor: disabled
                    ? SystemMouseCursors.forbidden
                    : SystemMouseCursors.click,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: disabled ? null : onTap,
                ),
              ),
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            width: t.minTouchTarget,
            child: Semantics(
              button: true,
              enabled: !disabled,
              label: effectiveCloseLabel,
              excludeSemantics: true,
              child: MouseRegion(
                cursor: disabled
                    ? SystemMouseCursors.forbidden
                    : SystemMouseCursors.click,
                child: GestureDetector(
                  key: closeButtonKey,
                  behavior: HitTestBehavior.opaque,
                  onTap: disabled ? null : onClose,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  _ZTagPalette _resolvePalette(ZTagTokens t) {
    if (disabled) {
      return _ZTagPalette(
        bg: variant == ZTagVariant.outlined ? Colors.transparent : t.disabledBg,
        fg: t.disabledText,
        border: variant == ZTagVariant.outlined ? t.disabledBorder : null,
      );
    }

    return switch ((color, variant)) {
      (ZTagColor.defaultColor, ZTagVariant.solid) => _ZTagPalette(
          bg: t.defaultSolidBg,
          fg: t.defaultSolidText,
        ),
      (ZTagColor.defaultColor, ZTagVariant.soft) => _ZTagPalette(
          bg: t.defaultSoftBg,
          fg: t.defaultSoftText,
        ),
      (ZTagColor.defaultColor, ZTagVariant.outlined) => _ZTagPalette(
          bg: Colors.transparent,
          fg: t.defaultOutlinedText,
          border: t.defaultOutlinedBorder,
        ),
      (ZTagColor.primary, ZTagVariant.solid) => _ZTagPalette(
          bg: t.primarySolidBg,
          fg: t.primarySolidText,
        ),
      (ZTagColor.primary, ZTagVariant.soft) => _ZTagPalette(
          bg: t.primarySoftBg,
          fg: t.primarySoftText,
        ),
      (ZTagColor.primary, ZTagVariant.outlined) => _ZTagPalette(
          bg: Colors.transparent,
          fg: t.primaryOutlinedText,
          border: t.primaryOutlinedBorder,
        ),
      (ZTagColor.success, ZTagVariant.solid) => _ZTagPalette(
          bg: t.successSolidBg,
          fg: t.successSolidText,
        ),
      (ZTagColor.success, ZTagVariant.soft) => _ZTagPalette(
          bg: t.successSoftBg,
          fg: t.successSoftText,
        ),
      (ZTagColor.success, ZTagVariant.outlined) => _ZTagPalette(
          bg: Colors.transparent,
          fg: t.successOutlinedText,
          border: t.successOutlinedBorder,
        ),
      (ZTagColor.warning, ZTagVariant.solid) => _ZTagPalette(
          bg: t.warningSolidBg,
          fg: t.warningSolidText,
        ),
      (ZTagColor.warning, ZTagVariant.soft) => _ZTagPalette(
          bg: t.warningSoftBg,
          fg: t.warningSoftText,
        ),
      (ZTagColor.warning, ZTagVariant.outlined) => _ZTagPalette(
          bg: Colors.transparent,
          fg: t.warningOutlinedText,
          border: t.warningOutlinedBorder,
        ),
      (ZTagColor.danger, ZTagVariant.solid) => _ZTagPalette(
          bg: t.dangerSolidBg,
          fg: t.dangerSolidText,
        ),
      (ZTagColor.danger, ZTagVariant.soft) => _ZTagPalette(
          bg: t.dangerSoftBg,
          fg: t.dangerSoftText,
        ),
      (ZTagColor.danger, ZTagVariant.outlined) => _ZTagPalette(
          bg: Colors.transparent,
          fg: t.dangerOutlinedText,
          border: t.dangerOutlinedBorder,
        ),
      (ZTagColor.price, ZTagVariant.solid) => _ZTagPalette(
          bg: t.priceSolidBg,
          fg: t.priceSolidText,
        ),
      (ZTagColor.price, ZTagVariant.soft) => _ZTagPalette(
          bg: t.priceSoftBg,
          fg: t.priceSoftText,
        ),
      (ZTagColor.price, ZTagVariant.outlined) => _ZTagPalette(
          bg: Colors.transparent,
          fg: t.priceOutlinedText,
          border: t.priceOutlinedBorder,
        ),
    };
  }

  _ZTagGeometry _resolveGeometry(ZTagTokens t) {
    return switch (size) {
      ZTagSize.sm => _ZTagGeometry(
          minHeight: t.minHeightSm,
          paddingH: t.paddingHSm,
          paddingV: t.paddingVSm,
          iconSize: t.iconSizeSm,
          textStyle: ZTextStyles.tag,
        ),
      ZTagSize.md => _ZTagGeometry(
          minHeight: t.minHeightMd,
          paddingH: t.paddingHMd,
          paddingV: t.paddingVMd,
          iconSize: t.iconSizeMd,
          textStyle: ZTextStyles.caption,
        ),
      ZTagSize.lg => _ZTagGeometry(
          minHeight: t.minHeightLg,
          paddingH: t.paddingHLg,
          paddingV: t.paddingVLg,
          iconSize: t.iconSizeLg,
          textStyle: ZTextStyles.body,
        ),
    };
  }

  BorderRadius _resolveBorderRadius(ZTagTokens t) {
    return switch (shape) {
      ZTagShape.rounded => BorderRadius.circular(t.radius),
      ZTagShape.pill => BorderRadius.circular(t.radiusPill),
      ZTagShape.mark => BorderRadius.horizontal(
          right: Radius.circular(t.radiusPill),
        ),
    };
  }
}

class _ZTagPalette {
  const _ZTagPalette({
    required this.bg,
    required this.fg,
    this.border,
  });

  final Color bg;
  final Color fg;
  final Color? border;
}

class _ZTagGeometry {
  const _ZTagGeometry({
    required this.minHeight,
    required this.paddingH,
    required this.paddingV,
    required this.iconSize,
    required this.textStyle,
  });

  final double minHeight;
  final double paddingH;
  final double paddingV;
  final double iconSize;
  final TextStyle textStyle;
}
