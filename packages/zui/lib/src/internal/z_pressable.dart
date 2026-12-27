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
    this.pressedScale = 1.0,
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
  final double pressedScale;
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

  /// 测试辅助：返回指定 [ZPressable] 状态当前持有的懒加载 [AnimationController]（未按压前为 null）。
  @visibleForTesting
  static AnimationController? debugAnimationControllerOf(
    State<ZPressable> state,
  ) {
    return (state as _ZPressableState)._controller;
  }

  @override
  State<ZPressable> createState() => _ZPressableState();
}

class _ZPressableState extends State<ZPressable>
    with SingleTickerProviderStateMixin {
  final GlobalKey _childKey = GlobalKey();
  AnimationController? _controller;
  bool _pressed = false;
  bool _hovered = false;

  bool get _enabled => !widget.disabled && widget.onTap != null;

  bool get _hasPressColorDelta =>
      widget.pressedColor != null && widget.pressedColor != widget.normalColor;

  bool get _hasPressOpacityDelta => widget.pressedOpacity < 1.0;

  bool get _hasPressScaleDelta => widget.pressedScale != 1.0;

  bool get _hasPressDelta =>
      _enabled &&
      (_hasPressColorDelta || _hasPressOpacityDelta || _hasPressScaleDelta);

  Color? get _restBgColor {
    if (!_enabled || !_hovered) {
      return widget.normalColor;
    }
    if (widget.hoverColor != null) {
      return widget.hoverColor;
    }
    if (widget.pressedColor != null) {
      return Color.lerp(
        widget.normalColor ?? widget.pressedColor!.withValues(alpha: 0),
        widget.pressedColor,
        0.45,
      );
    }
    return widget.normalColor;
  }

  Color? _resolveAnimatedColor(double t) {
    final restColor = _restBgColor;
    if (!_hasPressColorDelta || t == 0.0) {
      return restColor;
    }
    final targetColor = widget.pressedColor;
    if (t == 1.0) {
      return targetColor;
    }
    return Color.lerp(restColor, targetColor, t);
  }

  void _setPressed(bool value) {
    if (!mounted || _pressed == value) {
      return;
    }
    final reduced = ZMotion.isReduced(context);
    if (value) {
      if (!_hasPressDelta) {
        return;
      }
      final created = _controller == null;
      final enterDuration = ZMotion.duration(context, (m) => m.fast);
      final exitDuration = ZMotion.duration(context, (m) => m.exitFast);
      final controller = _controller ??= AnimationController(
        vsync: this,
        duration: enterDuration,
        reverseDuration: exitDuration,
      );
      controller
        ..duration = enterDuration
        ..reverseDuration = exitDuration;
      _pressed = true;
      if (reduced) {
        controller.value = 1.0;
      } else {
        controller.forward();
      }
      if (created) {
        setState(() {});
      }
    } else {
      _pressed = false;
      final controller = _controller;
      if (controller == null) return;
      controller
        ..duration = ZMotion.duration(context, (m) => m.fast)
        ..reverseDuration = ZMotion.duration(context, (m) => m.exitFast);
      if (reduced) {
        controller.value = 0.0;
      } else {
        controller.reverse();
      }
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
      if (_controller != null &&
          (_controller!.value > 0.0 || _controller!.isAnimating)) {
        _controller!.reverseDuration =
            ZMotion.duration(context, (m) => m.exitFast);
        _controller!.reverse();
      }
    } else if (!_hasPressDelta) {
      if (_pressed) _pressed = false;
      if (_controller != null &&
          (_controller!.value > 0.0 || _controller!.isAnimating)) {
        _controller!.reverseDuration =
            ZMotion.duration(context, (m) => m.exitFast);
        _controller!.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Widget _buildStaticSurface(Widget child) {
    final bgColor = _restBgColor;
    if (bgColor != null || widget.borderRadius != null) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: widget.borderRadius,
        ),
        child: child,
      );
    }
    return child;
  }

  @override
  Widget build(BuildContext context) {
    final enabled = _enabled;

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

    final controller = _controller;
    if (controller != null) {
      inner = AnimatedBuilder(
        animation: controller,
        child: inner,
        builder: (context, child) {
          final t = ZMotion.curve(context, (m) => m.effects)
              .transform(controller.value);
          Widget result = child!;
          if (_hasPressOpacityDelta) {
            final opacity =
                (1.0 + (widget.pressedOpacity - 1.0) * t).clamp(0.0, 1.0);
            result = Opacity(
              opacity: opacity,
              child: result,
            );
          }
          final color = _resolveAnimatedColor(t);
          if (color != null || widget.borderRadius != null) {
            result = DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                borderRadius: widget.borderRadius,
              ),
              child: result,
            );
          }
          if (_hasPressScaleDelta && ZMotion.shouldAnimateSpatial(context)) {
            final scale = 1.0 + (widget.pressedScale - 1.0) * t;
            result = Transform.scale(
              scale: scale,
              alignment: Alignment.center,
              child: result,
            );
          }
          return result;
        },
      );
    } else {
      inner = _buildStaticSurface(inner);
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
