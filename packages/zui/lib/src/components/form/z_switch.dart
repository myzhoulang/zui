import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import '../../internal/z_motion_primitives.dart';
import '../../internal/z_pressable.dart';

/// 跨端通用开关组件（1A 轻盈尺寸 + 2B 三端统一按压反馈）。
/// 自动保证 ≥ 44×44 触控热区，支持禁用与异步加载态。
/// 仅引用组件层 tokens（`context.zTokens.switchControl`）。
class ZSwitch extends StatefulWidget {
  const ZSwitch({
    super.key,
    required this.value,
    this.onChanged,
    this.disabled = false,
    this.loading = false,
    this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool disabled;
  final bool loading;
  final String? semanticLabel;

  /// 测试辅助：返回滑块拉伸懒加载 [AnimationController]。
  @visibleForTesting
  static AnimationController? debugStretchControllerOf(State<ZSwitch> state) {
    return (state as _ZSwitchState)._stretchController;
  }

  @override
  State<ZSwitch> createState() => _ZSwitchState();
}

class _ZSwitchState extends State<ZSwitch> with SingleTickerProviderStateMixin {
  static const double _maxStretch = 4.0;

  AnimationController? _stretchController;
  bool _pointerDown = false;

  bool get _interactive =>
      !widget.disabled && !widget.loading && widget.onChanged != null;

  void _setPressed(bool pressed) {
    if (_pointerDown == pressed) return;
    _pointerDown = pressed;
    if (!mounted) return;
    if (pressed) {
      if (!_interactive || ZMotion.isReduced(context)) return;
      final micro = ZMotion.duration(context, (m) => m.micro);
      if (micro <= Duration.zero) return;
      final created = _stretchController == null;
      final controller = _stretchController ??= AnimationController(
        vsync: this,
        duration: micro,
        reverseDuration: micro,
      );
      controller
        ..duration = micro
        ..reverseDuration = micro
        ..forward();
      if (created) {
        setState(() {});
      }
    } else {
      _resetStretch(immediate: ZMotion.isReduced(context));
    }
  }

  void _resetStretch({required bool immediate}) {
    final controller = _stretchController;
    if (controller == null) return;
    if (immediate) {
      if (controller.isAnimating) {
        controller.stop();
      }
      controller.value = 0.0;
    } else if (controller.value > 0.0 || controller.isAnimating) {
      controller
        ..reverseDuration = ZMotion.duration(context, (m) => m.micro)
        ..reverse();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ZMotion.isReduced(context)) {
      _resetStretch(immediate: true);
    }
  }

  @override
  void didUpdateWidget(ZSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_interactive || oldWidget.value != widget.value) {
      _pointerDown = false;
      _resetStretch(immediate: ZMotion.isReduced(context));
    }
  }

  @override
  void dispose() {
    _stretchController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.switchControl;
    final interactive = _interactive;

    final trackColor = widget.disabled
        ? (widget.value
            ? t.disabledActiveTrackColor
            : t.disabledInactiveTrackColor)
        : (widget.value ? t.activeTrackColor : t.inactiveTrackColor);
    final thumbColor = widget.disabled ? t.disabledThumbColor : t.thumbColor;

    final Widget thumbContent = AnimatedSwitcher(
      duration: ZMotion.duration(context, (m) => m.fast),
      child: widget.loading
          ? Padding(
              key: const ValueKey<String>('loading'),
              padding: const EdgeInsets.all(ZSpacing.s1),
              child: CircularProgressIndicator(
                strokeWidth: 1.8,
                color: widget.value
                    ? t.loadingIndicatorColor
                    : t.inactiveTrackColor,
              ),
            )
          : const SizedBox.shrink(key: ValueKey<String>('idle')),
    );

    final thumbBoxDecoration = BoxDecoration(
      color: thumbColor,
      borderRadius: BorderRadius.circular(ZRadius.pill),
      boxShadow: [
        BoxShadow(
          color: t.shadowColor,
          blurRadius: 4,
          offset: const Offset(0, 1),
        ),
      ],
    );

    final stretchController = _stretchController;
    final Widget thumb = (stretchController != null && interactive)
        ? AnimatedBuilder(
            animation: stretchController,
            child: thumbContent,
            builder: (context, child) {
              final curved = ZMotion.shouldAnimateSpatial(context)
                  ? ZMotion.curve(context, (m) => m.effects)
                      .transform(stretchController.value)
                  : 0.0;
              return DecoratedBox(
                decoration: thumbBoxDecoration,
                child: SizedBox(
                  width: t.thumbSize + _maxStretch * curved,
                  height: t.thumbSize,
                  child: child,
                ),
              );
            },
          )
        : DecoratedBox(
            decoration: thumbBoxDecoration,
            child: SizedBox(
              width: t.thumbSize,
              height: t.thumbSize,
              child: thumbContent,
            ),
          );

    final track = AnimatedContainer(
      duration: ZMotion.duration(context, (m) => m.fast),
      curve: ZMotion.curve(context, (m) => m.effects),
      width: t.trackWidth,
      height: t.trackHeight,
      padding: EdgeInsets.all(t.thumbPadding),
      decoration: BoxDecoration(
        color: trackColor,
        borderRadius: BorderRadius.circular(ZRadius.pill),
      ),
      child: AnimatedAlign(
        duration: ZMotion.duration(context, (m) => m.fast),
        curve: ZMotion.curve(context, (m) => m.standardCurve),
        alignment: widget.value ? Alignment.centerRight : Alignment.centerLeft,
        child: thumb,
      ),
    );

    return Listener(
      onPointerDown: interactive ? (_) => _setPressed(true) : null,
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: Semantics(
        toggled: widget.value,
        enabled: interactive,
        label: widget.semanticLabel,
        excludeSemantics: true,
        child: ZPressable(
          disabled: !interactive,
          onTap: interactive
              ? () {
                  ZHaptics.selectionClick(context);
                  widget.onChanged!(!widget.value);
                }
              : null,
          minWidth: t.minTouchTarget,
          minHeight: t.minTouchTarget,
          pressedOpacity: 0.85,
          pressedScale: 0.96,
          semanticButton: false,
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: track,
          ),
        ),
      ),
    );
  }
}
