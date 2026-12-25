import 'package:flutter/material.dart';

import '../core/theme/theme.dart';
import 'z_focus_surface.dart';

/// 2B 三端统一自定义按压反馈组件（内部复用，不直接对外导出）。
/// 底层基于透明 [Material] 与 [InkWell]（[ZFocusSurface]），
/// 规避 Android 水波纹 / iOS 高亮 / HarmonyOS 系统按压态差异，
/// 统一使用 [ZMotion.fast] 时长的背景色过渡、悬停态、焦点环与轻微透明度反馈。
class ZPressable extends StatefulWidget {
  const ZPressable({
    super.key,
    required this.child,
    this.onTap,
    this.disabled = false,
    this.normalColor,
    this.pressedColor,
    this.hoverColor,
    this.pressedOpacity = 1.0,
    this.borderRadius,
    this.shapeBorder,
    this.minWidth,
    this.minHeight,
    this.semanticLabel,
    this.semanticButton = true,
    this.excludeSemantics = false,
    this.hitTestBehavior = HitTestBehavior.opaque,
    this.focusNode,
    this.autofocus = false,
    this.canRequestFocus = true,
    this.onHover,
    this.onFocusChange,
    this.showFocusRing = true,
    this.mouseCursor,
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool disabled;
  final Color? normalColor;
  final Color? pressedColor;
  final Color? hoverColor;
  final double pressedOpacity;
  final BorderRadius? borderRadius;
  final ShapeBorder? shapeBorder;
  final double? minWidth;
  final double? minHeight;
  final String? semanticLabel;
  final bool semanticButton;
  final bool excludeSemantics;
  final HitTestBehavior hitTestBehavior;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool canRequestFocus;
  final ValueChanged<bool>? onHover;
  final ValueChanged<bool>? onFocusChange;
  final bool showFocusRing;
  final MouseCursor? mouseCursor;

  @override
  State<ZPressable> createState() => _ZPressableState();
}

class _ZPressableState extends State<ZPressable> {
  final GlobalKey _childKey = GlobalKey();
  bool _pressed = false;
  bool _hovered = false;

  bool get _enabled => !widget.disabled && widget.onTap != null;

  void _setPressed(bool value) {
    if (_pressed != value && mounted) {
      setState(() => _pressed = value);
    }
  }

  void _setHovered(bool value) {
    if (_hovered != value && mounted) {
      setState(() => _hovered = value);
    }
    widget.onHover?.call(value);
  }

  @override
  void didUpdateWidget(ZPressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_enabled) {
      if (_pressed) _pressed = false;
      if (_hovered) _hovered = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = _enabled;
    final Color? bgColor;
    if (!enabled) {
      bgColor = widget.normalColor;
    } else if (_pressed) {
      bgColor = widget.pressedColor ?? widget.normalColor;
    } else if (_hovered) {
      bgColor = widget.hoverColor ??
          (widget.pressedColor != null
              ? Color.lerp(
                  widget.normalColor ??
                      widget.pressedColor!.withValues(alpha: 0),
                  widget.pressedColor,
                  0.45,
                )
              : widget.normalColor);
    } else {
      bgColor = widget.normalColor;
    }

    final hasOpacityTransition = enabled && widget.pressedOpacity < 1.0;
    final hasColorTransition = enabled &&
        ((widget.pressedColor != null &&
                widget.pressedColor != widget.normalColor) ||
            (widget.hoverColor != null &&
                widget.hoverColor != widget.normalColor));
    final hasBoxDecoration = bgColor != null || widget.borderRadius != null;

    Widget inner = KeyedSubtree(
      key: _childKey,
      child: widget.child,
    );
    if (widget.minWidth != null || widget.minHeight != null) {
      inner = ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: widget.minWidth ?? 0,
          minHeight: widget.minHeight ?? 0,
        ),
        child: inner,
      );
    }

    if (hasOpacityTransition) {
      inner = AnimatedOpacity(
        opacity: _pressed ? widget.pressedOpacity : 1.0,
        duration: ZMotion.fast,
        curve: Curves.easeOutCubic,
        child: inner,
      );
    }

    if (hasColorTransition) {
      inner = AnimatedContainer(
        duration: ZMotion.fast,
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: widget.borderRadius,
        ),
        child: inner,
      );
    } else if (hasBoxDecoration) {
      inner = DecoratedBox(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: widget.borderRadius,
        ),
        child: inner,
      );
    }

    final effectiveShape = widget.shapeBorder ??
        (widget.borderRadius != null
            ? RoundedRectangleBorder(borderRadius: widget.borderRadius!)
            : null);

    return Semantics(
      button: widget.semanticButton,
      enabled: enabled,
      label: widget.semanticLabel,
      excludeSemantics: widget.excludeSemantics,
      child: ZFocusSurface(
        disabled: widget.disabled,
        onTap: enabled ? widget.onTap : null,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        canRequestFocus: widget.canRequestFocus,
        shapeBorder: effectiveShape,
        onHover: _setHovered,
        onHighlightChanged: _setPressed,
        onFocusChange: widget.onFocusChange,
        showFocusRing: widget.showFocusRing,
        mouseCursor: widget.mouseCursor,
        child: inner,
      ),
    );
  }
}
