import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import '../../internal/z_focus_traversal.dart';
import '../../internal/z_pressable.dart';

/// 跨端通用单选框组件（1A 轻盈留白 + 2B 三端统一按压反馈）。
/// 支持禁用态、主/副文案及 ≥ 44×44 触控热区。
/// 仅引用组件层 tokens（`context.zTokens.radio`）。
class ZRadio<T> extends StatelessWidget {
  const ZRadio({
    super.key,
    required this.value,
    required this.groupValue,
    this.onChanged,
    this.disabled = false,
    this.label,
    this.description,
    this.labelWidget,
  });

  final T value;
  final T? groupValue;
  final ValueChanged<T>? onChanged;
  final bool disabled;
  final String? label;
  final String? description;
  final Widget? labelWidget;

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.radio;
    final selected = value == groupValue;
    final interactive = !disabled && onChanged != null;

    final borderColor = disabled
        ? t.disabledBorder
        : (selected ? t.selectedBorder : t.unselectedBorder);
    final bgColor = disabled ? t.disabledBg : t.unselectedBg;
    final dotColor = disabled ? t.disabledDot : t.selectedDot;
    final labelColor = disabled ? t.disabledLabelColor : t.labelColor;
    final descColor = disabled ? t.disabledLabelColor : t.descriptionColor;

    final ring = AnimatedContainer(
      duration: ZMotion.duration(context, (m) => m.fast),
      curve: ZMotion.curve(context, (m) => m.effects),
      width: t.outerSize,
      height: t.outerSize,
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: t.borderWidth),
      ),
      child: Center(
        child: AnimatedScale(
          scale: selected ? 1.0 : 0.0,
          duration: ZMotion.duration(context, (m) => m.fast),
          curve: ZMotion.curve(context, (m) => selected ? m.enter : m.exit),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
            child: SizedBox(
              width: t.innerDotSize,
              height: t.innerDotSize,
            ),
          ),
        ),
      ),
    );

    final hasText = labelWidget != null || (label != null && label!.isNotEmpty);

    final content = hasText
        ? Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ring,
              SizedBox(width: t.labelGap),
              Flexible(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    labelWidget ??
                        Text(
                          label!,
                          textHeightBehavior:
                              ZTextStyles.defaultTextHeightBehavior,
                          style: ZTextStyles.body.copyWith(color: labelColor),
                        ),
                    if (description != null && description!.isNotEmpty) ...[
                      const SizedBox(height: ZSpacing.s1 / 2),
                      Text(
                        description!,
                        textHeightBehavior:
                            ZTextStyles.defaultTextHeightBehavior,
                        style: ZTextStyles.caption.copyWith(color: descColor),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          )
        : ring;

    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: selected,
      enabled: interactive,
      label: label,
      child: ZPressable(
        disabled: !interactive,
        onTap: interactive ? () => onChanged!(value) : null,
        minWidth: t.minTouchTarget,
        minHeight: t.minTouchTarget,
        pressedOpacity: 0.78,
        semanticButton: false,
        child: Align(
          alignment: Alignment.centerLeft,
          widthFactor: 1,
          heightFactor: 1,
          child: content,
        ),
      ),
    );
  }
}

/// 单选框组选项定义。
class ZRadioOption<T> {
  const ZRadioOption({
    required this.value,
    required this.label,
    this.description,
    this.disabled = false,
  });

  final T value;
  final String label;
  final String? description;
  final bool disabled;
}

/// 单选框组：支持竖向列表或横向换行排列。
class ZRadioGroup<T> extends StatelessWidget {
  const ZRadioGroup({
    super.key,
    required this.options,
    required this.value,
    this.onChanged,
    this.direction = Axis.vertical,
    this.disabled = false,
    this.spacing = ZSpacing.s2,
  });

  final List<ZRadioOption<T>> options;
  final T? value;
  final ValueChanged<T>? onChanged;
  final Axis direction;
  final bool disabled;
  final double spacing;

  int get _preferredEnabledIndex {
    var enabledBefore = 0;
    for (final opt in options) {
      final optDisabled = disabled || opt.disabled;
      if (!optDisabled && opt.value == value) {
        return enabledBefore;
      }
      if (!optDisabled) {
        enabledBefore++;
      }
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final items = [
      for (final opt in options)
        ZRadio<T>(
          value: opt.value,
          groupValue: value,
          label: opt.label,
          description: opt.description,
          disabled: disabled || opt.disabled,
          onChanged: onChanged,
        ),
    ];

    final Widget body = direction == Axis.horizontal
        ? Wrap(
            spacing: spacing,
            runSpacing: ZSpacing.s1,
            children: items,
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) SizedBox(height: spacing / 2),
                items[i],
              ],
            ],
          );

    return ZCompositeFocusGroup(
      axis: direction,
      allowCrossAxisArrows: true,
      preferredEnabledIndex: _preferredEnabledIndex,
      child: body,
    );
  }
}
