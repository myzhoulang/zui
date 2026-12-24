import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import '../../internal/z_focus_traversal.dart';
import '../../internal/z_pressable.dart';

/// 复选框形状。
enum ZCheckboxShape { rounded, circle }

/// 跨端通用复选框组件（1A 轻盈留白 + 2B 三端统一按压反馈）。
/// 支持半选态（[indeterminate]）、禁用态、主/副文案及 ≥ 44×44 触控热区。
/// 仅引用组件层 tokens（`context.zTokens.checkbox`）。
class ZCheckbox extends StatelessWidget {
  const ZCheckbox({
    super.key,
    required this.value,
    this.onChanged,
    this.indeterminate = false,
    this.disabled = false,
    this.shape = ZCheckboxShape.rounded,
    this.label,
    this.description,
    this.labelWidget,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool indeterminate;
  final bool disabled;
  final ZCheckboxShape shape;
  final String? label;
  final String? description;
  final Widget? labelWidget;

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.checkbox;
    final interactive = !disabled && onChanged != null;
    final isFilled = value || indeterminate;

    final bgColor = disabled
        ? (isFilled ? t.disabledBorder : t.disabledBg)
        : (isFilled ? t.checkedBg : t.uncheckedBg);
    final borderColor = disabled
        ? t.disabledBorder
        : (isFilled ? t.checkedBorder : t.uncheckedBorder);
    final iconColor = disabled ? t.disabledIconColor : t.checkedIconColor;
    final labelColor = disabled ? t.disabledLabelColor : t.labelColor;
    final descColor = disabled ? t.disabledLabelColor : t.descriptionColor;

    final box = AnimatedContainer(
      duration: ZMotion.fast,
      curve: Curves.easeOutCubic,
      width: t.boxSize,
      height: t.boxSize,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: shape == ZCheckboxShape.circle
            ? null
            : BorderRadius.circular(t.radius),
        shape: shape == ZCheckboxShape.circle
            ? BoxShape.circle
            : BoxShape.rectangle,
        border: Border.all(color: borderColor, width: t.borderWidth),
      ),
      child: isFilled
          ? Center(
              child: Icon(
                indeterminate ? Icons.remove : Icons.check,
                size: t.iconSize,
                color: iconColor,
              ),
            )
          : null,
    );

    final hasText = labelWidget != null || (label != null && label!.isNotEmpty);

    final content = hasText
        ? Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              box,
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
        : box;

    return Semantics(
      checked: value,
      enabled: interactive,
      label: label,
      child: ZPressable(
        disabled: !interactive,
        onTap: interactive ? () => onChanged!(!value) : null,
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

/// 复选框组选项定义。
class ZCheckboxOption<T> {
  const ZCheckboxOption({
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

/// 复选框组：支持竖向列表或横向换行排列。
class ZCheckboxGroup<T> extends StatelessWidget {
  const ZCheckboxGroup({
    super.key,
    required this.options,
    required this.values,
    this.onChanged,
    this.direction = Axis.vertical,
    this.disabled = false,
    this.shape = ZCheckboxShape.rounded,
    this.spacing = ZSpacing.s2,
  });

  final List<ZCheckboxOption<T>> options;
  final Set<T> values;
  final ValueChanged<Set<T>>? onChanged;
  final Axis direction;
  final bool disabled;
  final ZCheckboxShape shape;
  final double spacing;

  void _toggle(T value, bool next) {
    if (onChanged == null) return;
    final updated = Set<T>.from(values);
    if (next) {
      updated.add(value);
    } else {
      updated.remove(value);
    }
    onChanged!(updated);
  }

  @override
  Widget build(BuildContext context) {
    final items = [
      for (final opt in options)
        ZCheckbox(
          value: values.contains(opt.value),
          label: opt.label,
          description: opt.description,
          disabled: disabled || opt.disabled,
          shape: shape,
          onChanged: onChanged == null ? null : (v) => _toggle(opt.value, v),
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
      child: body,
    );
  }
}
