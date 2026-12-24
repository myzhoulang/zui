import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

/// 2B 三端统一自定义按压反馈组件（内部复用，不直接对外导出）。
/// 规避 Android 水波纹 / iOS 高亮 / HarmonyOS 系统按压态差异，
/// 统一使用 [ZMotion.fast] 时长的背景色过渡与轻微透明度反馈。
class ZPressable extends StatefulWidget {
  const ZPressable({
    super.key,
    required this.child,
    this.onTap,
    this.disabled = false,
    this.normalColor,
    this.pressedColor,
    this.pressedOpacity = 1.0,
    this.borderRadius,
    this.minWidth,
    this.minHeight,
    this.semanticLabel,
    this.semanticButton = true,
    this.excludeSemantics = false,
    this.hitTestBehavior = HitTestBehavior.opaque,
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool disabled;
  final Color? normalColor;
  final Color? pressedColor;
  final double pressedOpacity;
  final BorderRadius? borderRadius;
  final double? minWidth;
  final double? minHeight;
  final String? semanticLabel;
  final bool semanticButton;
  final bool excludeSemantics;
  final HitTestBehavior hitTestBehavior;

  @override
  State<ZPressable> createState() => _ZPressableState();
}

class _ZPressableState extends State<ZPressable> {
  bool _pressed = false;

  bool get _enabled => !widget.disabled && widget.onTap != null;

  void _setPressed(bool value) {
    if (_pressed != value && mounted) {
      setState(() => _pressed = value);
    }
  }

  @override
  void didUpdateWidget(ZPressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_enabled && _pressed) {
      _pressed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = _pressed && _enabled
        ? (widget.pressedColor ?? widget.normalColor)
        : widget.normalColor;
    final hasBoxDecoration = bgColor != null || widget.borderRadius != null;

    Widget inner = widget.child;
    if (widget.minWidth != null || widget.minHeight != null) {
      inner = ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: widget.minWidth ?? 0,
          minHeight: widget.minHeight ?? 0,
        ),
        child: inner,
      );
    }

    if (widget.pressedOpacity < 1.0) {
      inner = AnimatedOpacity(
        opacity: _pressed && _enabled ? widget.pressedOpacity : 1.0,
        duration: ZMotion.fast,
        curve: Curves.easeOutCubic,
        child: inner,
      );
    }

    if (hasBoxDecoration) {
      inner = AnimatedContainer(
        duration: ZMotion.fast,
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: widget.borderRadius,
        ),
        child: inner,
      );
    }

    return Semantics(
      button: widget.semanticButton,
      enabled: _enabled,
      label: widget.semanticLabel,
      excludeSemantics: widget.excludeSemantics,
      child: MouseRegion(
        cursor: widget.disabled
            ? SystemMouseCursors.forbidden
            : (_enabled ? SystemMouseCursors.click : SystemMouseCursors.basic),
        child: GestureDetector(
          behavior: widget.hitTestBehavior,
          onTapDown: _enabled ? (_) => _setPressed(true) : null,
          onTapUp: _enabled ? (_) => _setPressed(false) : null,
          onTapCancel: _enabled ? () => _setPressed(false) : null,
          onTap: _enabled ? widget.onTap : null,
          child: inner,
        ),
      ),
    );
  }
}
