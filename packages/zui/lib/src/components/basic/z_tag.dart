import 'package:flutter/material.dart';

import '../../core/l10n/z_locale_controller.dart';
import '../../core/theme/theme.dart';
import '../../internal/z_pressable.dart';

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
class ZTag extends StatefulWidget {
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
    this.visible = true,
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
  final bool visible;
  final int maxLines;
  final VoidCallback? onTap;
  final VoidCallback? onClose;
  final String? closeSemanticLabel;

  static const Key closeButtonKey = ValueKey<String>('z_tag_close_button');

  @override
  State<ZTag> createState() => _ZTagState();
}

class _ZTagState extends State<ZTag> with SingleTickerProviderStateMixin {
  AnimationController? _visibilityController;
  CurvedAnimation? _curvedAnimation;
  bool _rendered = true;

  @override
  void initState() {
    super.initState();
    _rendered = widget.visible;
  }

  AnimationController _ensureController() {
    final enterDuration = ZMotion.duration(context, (m) => m.fast);
    final exitDuration = ZMotion.duration(context, (m) => m.exitFast);
    final enterCurve = ZMotion.curve(context, (m) => m.enter);
    final exitCurve = ZMotion.curve(context, (m) => m.exit);
    final existing = _visibilityController;
    if (existing != null) {
      existing
        ..duration = enterDuration
        ..reverseDuration = exitDuration;
      _curvedAnimation
        ?..curve = enterCurve
        ..reverseCurve = exitCurve;
      return existing;
    }
    final controller = AnimationController(
      vsync: this,
      duration: enterDuration,
      reverseDuration: exitDuration,
      value: widget.visible ? 0.0 : 1.0,
    )..addStatusListener(_handleVisibilityStatus);
    _visibilityController = controller;
    _curvedAnimation = CurvedAnimation(
      parent: controller,
      curve: enterCurve,
      reverseCurve: exitCurve,
    );
    return controller;
  }

  void _handleVisibilityStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed && !widget.visible && mounted) {
      setState(() => _rendered = false);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ZMotion.isReduced(context) &&
        _visibilityController != null &&
        _visibilityController!.isAnimating) {
      _visibilityController!
        ..stop()
        ..value = widget.visible ? 1.0 : 0.0;
      _rendered = widget.visible;
    }
  }

  @override
  void didUpdateWidget(ZTag oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.visible != widget.visible) {
      if (ZMotion.isReduced(context)) {
        _visibilityController?.stop();
        if (_visibilityController != null) {
          _visibilityController!.value = widget.visible ? 1.0 : 0.0;
        }
        _rendered = widget.visible;
        return;
      }

      final controller = _ensureController();
      if (widget.visible) {
        _rendered = true;
        controller.forward();
      } else {
        controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _curvedAnimation?.dispose();
    _curvedAnimation = null;
    _visibilityController
      ?..removeStatusListener(_handleVisibilityStatus)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_rendered) {
      return const SizedBox.shrink();
    }

    final t = context.zTokens.tag;
    final palette = _resolvePalette(t);
    final geometry = _resolveGeometry(t);
    final borderRadius = _resolveBorderRadius(t);
    final effectiveCloseLabel =
        widget.closeSemanticLabel ?? context.zL10n.actionClose;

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
              if (widget.icon != null) ...[
                IconTheme(
                  data: IconThemeData(
                    size: geometry.iconSize,
                    color: palette.fg,
                  ),
                  child: widget.icon!,
                ),
                SizedBox(width: t.iconGap),
              ],
              Flexible(
                child: Text(
                  widget.label,
                  maxLines: widget.maxLines,
                  overflow: TextOverflow.ellipsis,
                  textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                  style: geometry.textStyle.copyWith(color: palette.fg),
                ),
              ),
              if (widget.closable) ...[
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

    final Widget core;
    if (widget.onTap == null && !widget.closable) {
      core = Semantics(
        label: widget.label,
        enabled: !widget.disabled,
        excludeSemantics: true,
        child: visualPill,
      );
    } else if (widget.onTap != null && !widget.closable) {
      core = ZPressable(
        disabled: widget.disabled,
        onTap: widget.disabled ? null : widget.onTap,
        minWidth: t.minTouchTarget,
        minHeight: t.minTouchTarget,
        pressedOpacity: 0.78,
        borderRadius: borderRadius,
        semanticButton: true,
        semanticLabel: widget.label,
        excludeSemantics: true,
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: visualPill,
        ),
      );
    } else if (widget.closable && widget.onTap == null) {
      core = ZPressable(
        key: ZTag.closeButtonKey,
        disabled: widget.disabled,
        onTap: widget.disabled ? null : widget.onClose,
        minWidth: t.minTouchTarget,
        minHeight: t.minTouchTarget,
        pressedOpacity: 0.78,
        borderRadius: borderRadius,
        semanticButton: true,
        semanticLabel: effectiveCloseLabel,
        excludeSemantics: true,
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: visualPill,
        ),
      );
    } else {
      // Both onTap != null && closable: expose two distinct >= 44x44 touch targets.
      core = ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: t.minTouchTarget * 2,
          minHeight: t.minTouchTarget,
        ),
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            ExcludeSemantics(child: visualPill),
            Positioned.fill(
              right: t.minTouchTarget,
              child: ZPressable(
                disabled: widget.disabled,
                onTap: widget.disabled ? null : widget.onTap,
                pressedOpacity: 0.78,
                borderRadius: borderRadius,
                semanticButton: true,
                semanticLabel: widget.label,
                excludeSemantics: true,
                child: const SizedBox.expand(),
              ),
            ),
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              width: t.minTouchTarget,
              child: ZPressable(
                key: ZTag.closeButtonKey,
                disabled: widget.disabled,
                onTap: widget.disabled ? null : widget.onClose,
                pressedOpacity: 0.78,
                borderRadius: BorderRadius.circular(t.radiusPill),
                semanticButton: true,
                semanticLabel: effectiveCloseLabel,
                excludeSemantics: true,
                child: const SizedBox.expand(),
              ),
            ),
          ],
        ),
      );
    }

    final controller = _visibilityController;
    final curved = _curvedAnimation;
    if (controller == null ||
        curved == null ||
        ZMotion.isReduced(context) ||
        (!controller.isAnimating && widget.visible)) {
      return core;
    }

    return IgnorePointer(
      ignoring: !widget.visible,
      child: FadeTransition(
        opacity: curved,
        child: SizeTransition(
          sizeFactor: curved,
          axis: Axis.horizontal,
          child: core,
        ),
      ),
    );
  }

  static _ZTagPalette _outlinedAccentPalette(Color accent) => _ZTagPalette(
        bg: Colors.transparent,
        fg: accent,
        border: accent,
      );

  _ZTagPalette _resolvePalette(ZTagTokens t) {
    if (widget.disabled) {
      return _ZTagPalette(
        bg: widget.variant == ZTagVariant.outlined
            ? Colors.transparent
            : t.disabledBg,
        fg: t.disabledText,
        border:
            widget.variant == ZTagVariant.outlined ? t.disabledBorder : null,
      );
    }

    return switch ((widget.color, widget.variant)) {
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
      (ZTagColor.primary, ZTagVariant.outlined) =>
        _outlinedAccentPalette(t.primaryOutlinedText),
      (ZTagColor.success, ZTagVariant.solid) => _ZTagPalette(
          bg: t.successSolidBg,
          fg: t.successSolidText,
        ),
      (ZTagColor.success, ZTagVariant.soft) => _ZTagPalette(
          bg: t.successSoftBg,
          fg: t.successSoftText,
        ),
      (ZTagColor.success, ZTagVariant.outlined) =>
        _outlinedAccentPalette(t.successOutlinedText),
      (ZTagColor.warning, ZTagVariant.solid) => _ZTagPalette(
          bg: t.warningSolidBg,
          fg: t.warningSolidText,
        ),
      (ZTagColor.warning, ZTagVariant.soft) => _ZTagPalette(
          bg: t.warningSoftBg,
          fg: t.warningSoftText,
        ),
      (ZTagColor.warning, ZTagVariant.outlined) =>
        _outlinedAccentPalette(t.warningOutlinedText),
      (ZTagColor.danger, ZTagVariant.solid) => _ZTagPalette(
          bg: t.dangerSolidBg,
          fg: t.dangerSolidText,
        ),
      (ZTagColor.danger, ZTagVariant.soft) => _ZTagPalette(
          bg: t.dangerSoftBg,
          fg: t.dangerSoftText,
        ),
      (ZTagColor.danger, ZTagVariant.outlined) =>
        _outlinedAccentPalette(t.dangerOutlinedText),
      (ZTagColor.price, ZTagVariant.solid) => _ZTagPalette(
          bg: t.priceSolidBg,
          fg: t.priceSolidText,
        ),
      (ZTagColor.price, ZTagVariant.soft) => _ZTagPalette(
          bg: t.priceSoftBg,
          fg: t.priceSoftText,
        ),
      (ZTagColor.price, ZTagVariant.outlined) =>
        _outlinedAccentPalette(t.priceOutlinedText),
    };
  }

  _ZTagGeometry _resolveGeometry(ZTagTokens t) {
    return switch (widget.size) {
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
    return switch (widget.shape) {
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
