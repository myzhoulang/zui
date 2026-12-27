import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import '../../internal/z_pressable.dart';

/// 跨端通用开关组件（1A 轻盈尺寸 + 2B 三端统一按压反馈）。
/// 自动保证 ≥ 44×44 触控热区，支持禁用与异步加载态。
/// 仅引用组件层 tokens（`context.zTokens.switchControl`）。
class ZSwitch extends StatelessWidget {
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

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.switchControl;
    final interactive = !disabled && !loading && onChanged != null;

    final trackColor = disabled
        ? (value ? t.disabledActiveTrackColor : t.disabledInactiveTrackColor)
        : (value ? t.activeTrackColor : t.inactiveTrackColor);
    final thumbColor = disabled ? t.disabledThumbColor : t.thumbColor;

    final track = AnimatedContainer(
      duration: ZMotion.resolve(context, ZMotion.fast),
      curve: ZMotion.effectsCurve,
      width: t.trackWidth,
      height: t.trackHeight,
      padding: EdgeInsets.all(t.thumbPadding),
      decoration: BoxDecoration(
        color: trackColor,
        borderRadius: BorderRadius.circular(ZRadius.pill),
      ),
      child: AnimatedAlign(
        duration: ZMotion.resolve(context, ZMotion.fast),
        curve: ZMotion.standardCurve,
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: thumbColor,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: t.shadowColor,
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: SizedBox(
            width: t.thumbSize,
            height: t.thumbSize,
            child: AnimatedSwitcher(
              duration: ZMotion.resolve(context, ZMotion.fast),
              child: loading
                  ? Padding(
                      key: const ValueKey<String>('loading'),
                      padding: const EdgeInsets.all(ZSpacing.s1),
                      child: CircularProgressIndicator(
                        strokeWidth: 1.8,
                        color: value
                            ? t.loadingIndicatorColor
                            : t.inactiveTrackColor,
                      ),
                    )
                  : const SizedBox.shrink(key: ValueKey<String>('idle')),
            ),
          ),
        ),
      ),
    );

    return Semantics(
      toggled: value,
      enabled: interactive,
      label: semanticLabel,
      excludeSemantics: true,
      child: ZPressable(
        disabled: !interactive,
        onTap: interactive ? () => onChanged!(!value) : null,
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
    );
  }
}
