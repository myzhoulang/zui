import 'package:flutter/material.dart';

import '../core/theme/theme.dart';

/// 跨端统一交互与焦点表面（内部复用，不直接对外导出）。
///
/// 统一封装透明 [Material] 边界、[InkWell]（透明 splash/highlight/hover/focus）
/// 与基于 [ZButtonTokens.focusRingColor] 的键盘焦点环（[BoxShadow]），
/// 保证在无 [Scaffold] 的裸 [WidgetsApp] 或 Overlay 子树中也能安全渲染并响应键盘交互。
class ZFocusSurface extends StatefulWidget {
  const ZFocusSurface({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.disabled = false,
    this.focusNode,
    this.autofocus = false,
    this.canRequestFocus = true,
    this.onHover,
    this.onHighlightChanged,
    this.onFocusChange,
    this.shapeBorder,
    this.focusRingShape,
    this.mouseCursor,
    this.materialColor,
    this.gradient,
    this.clipBehavior = Clip.none,
    this.width,
    this.height,
    this.constraints,
    this.showFocusRing = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool disabled;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool canRequestFocus;
  final ValueChanged<bool>? onHover;
  final ValueChanged<bool>? onHighlightChanged;
  final ValueChanged<bool>? onFocusChange;
  final ShapeBorder? shapeBorder;
  final ShapeBorder? focusRingShape;
  final MouseCursor? mouseCursor;
  final Color? materialColor;
  final Gradient? gradient;
  final Clip clipBehavior;
  final double? width;
  final double? height;
  final BoxConstraints? constraints;
  final bool showFocusRing;

  @override
  State<ZFocusSurface> createState() => _ZFocusSurfaceState();
}

class _ZFocusSurfaceState extends State<ZFocusSurface> {
  bool _focused = false;

  bool get _enabled =>
      !widget.disabled && (widget.onTap != null || widget.onLongPress != null);

  @override
  void didUpdateWidget(ZFocusSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_enabled && _focused) {
      _focused = false;
    }
  }

  ShapeBorder _resolveFocusRingShape() {
    if (widget.focusRingShape != null) {
      return widget.focusRingShape!;
    }
    final shape = widget.shapeBorder;
    if (shape is OutlinedBorder) {
      return shape.copyWith(side: BorderSide.none);
    }
    return shape ?? const RoundedRectangleBorder();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = _enabled;
    final focusRingColor = context.zTokens.button.focusRingColor;
    final effectiveCursor = widget.mouseCursor ??
        (widget.disabled
            ? SystemMouseCursors.forbidden
            : (enabled ? SystemMouseCursors.click : SystemMouseCursors.basic));

    final inkWell = InkWell(
      customBorder: widget.shapeBorder,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      canRequestFocus: widget.canRequestFocus && enabled,
      mouseCursor: effectiveCursor,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      focusColor: Colors.transparent,
      onTap: enabled ? widget.onTap : null,
      onLongPress: enabled ? widget.onLongPress : null,
      onHover: enabled ? widget.onHover : null,
      onHighlightChanged: enabled ? widget.onHighlightChanged : null,
      onFocusChange: (focused) {
        final next = focused && enabled;
        if (_focused != next && mounted) {
          setState(() => _focused = next);
        }
        widget.onFocusChange?.call(next);
      },
      child: widget.child,
    );

    final Widget materialChild = widget.gradient != null
        ? Ink(
            decoration: BoxDecoration(gradient: widget.gradient),
            child: inkWell,
          )
        : inkWell;

    final Widget material = widget.materialColor != null
        ? Material(
            color: widget.materialColor,
            shape: widget.shapeBorder,
            clipBehavior: widget.clipBehavior,
            child: materialChild,
          )
        : Material(
            type: MaterialType.transparency,
            shape: widget.shapeBorder,
            clipBehavior: widget.clipBehavior,
            child: materialChild,
          );

    final focusDecoration = ShapeDecoration(
      shape: _resolveFocusRingShape(),
      shadows: _focused && enabled && widget.showFocusRing
          ? [
              BoxShadow(
                color: focusRingColor,
                spreadRadius: 2,
              ),
            ]
          : null,
    );

    if (widget.width != null ||
        widget.height != null ||
        widget.constraints != null ||
        widget.materialColor != null) {
      return AnimatedContainer(
        duration: ZMotion.resolve(context, ZMotion.fast),
        width: widget.width,
        height: widget.height,
        constraints: widget.constraints,
        decoration: focusDecoration,
        child: material,
      );
    }

    return DecoratedBox(
      decoration: focusDecoration,
      child: material,
    );
  }
}
