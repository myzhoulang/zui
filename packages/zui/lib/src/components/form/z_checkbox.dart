import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import '../../internal/z_focus_traversal.dart';
import '../../internal/z_pressable.dart';
import 'z_form.dart';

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
      duration: ZMotion.resolve(context, ZMotion.fast),
      curve: ZMotion.effectsCurve,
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
      child: AnimatedSwitcher(
        duration: ZMotion.resolve(context, ZMotion.fast),
        switchInCurve: ZMotion.enterCurve,
        switchOutCurve: ZMotion.exitCurve,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: ZMotion.shouldAnimateSpatial(context)
              ? ScaleTransition(
                  scale: animation.drive(Tween<double>(begin: 0.5, end: 1.0)),
                  child: child,
                )
              : child,
        ),
        child: isFilled
            ? Center(
                key: ValueKey<String>(
                  indeterminate ? 'indeterminate' : 'checked',
                ),
                child: Icon(
                  indeterminate ? Icons.remove : Icons.check,
                  size: t.iconSize,
                  color: iconColor,
                ),
              )
            : const SizedBox.shrink(key: ValueKey<String>('empty')),
      ),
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

/// 复选框组：支持竖向列表或横向换行排列、最大可选数量 [max] 限制及 [ZForm] 集成。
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
    this.max,
    this.onExceedMax,
    this.name,
    this.validator,
    this.onSaved,
    this.autovalidateMode,
  });

  final List<ZCheckboxOption<T>> options;
  final Set<T> values;
  final ValueChanged<Set<T>>? onChanged;
  final Axis direction;
  final bool disabled;
  final ZCheckboxShape shape;
  final double spacing;
  final int? max;
  final VoidCallback? onExceedMax;

  /// [ZForm] 集成字段。
  final String? name;
  final FormFieldValidator<Set<T>>? validator;
  final FormFieldSetter<Set<T>>? onSaved;
  final AutovalidateMode? autovalidateMode;

  void _toggle(T value, bool next, ZFormFieldState<Set<T>>? field) {
    if (onChanged == null) return;
    final updated = Set<T>.from(values);
    if (next) {
      if (max != null && updated.length >= max! && !updated.contains(value)) {
        onExceedMax?.call();
        return;
      }
      updated.add(value);
    } else {
      updated.remove(value);
    }
    onChanged!(updated);
    field?.didChange(updated);
  }

  Widget _buildContent(
    BuildContext context,
    ZFormFieldState<Set<T>>? field,
  ) {
    final effectiveDisabled = disabled ||
        (field?.isDisabled ?? false) ||
        (field?.isReadOnly ?? false);
    final atMax = max != null && values.length >= max!;

    final items = [
      for (final opt in options)
        Builder(
          builder: (_) {
            final isSelected = values.contains(opt.value);
            final blockedByMax = atMax && !isSelected && onExceedMax == null;
            return ZCheckbox(
              value: isSelected,
              label: opt.label,
              description: opt.description,
              disabled: effectiveDisabled || opt.disabled || blockedByMax,
              shape: shape,
              onChanged: onChanged == null
                  ? null
                  : (v) => _toggle(opt.value, v, field),
            );
          },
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

    final group = ZCompositeFocusGroup(
      axis: direction,
      allowCrossAxisArrows: true,
      child: body,
    );

    if (field == null || !field.hasError || field.errorText == null) {
      return group;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        group,
        const SizedBox(height: ZSpacing.s1),
        Text(
          field.errorText!,
          textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
          style: ZTextStyles.caption.copyWith(color: context.zTokens.danger),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final attachForm = name != null || validator != null || onSaved != null;
    if (!attachForm) {
      return _buildContent(context, null);
    }

    return ZFormField<Set<T>>(
      name: name,
      initialValue: Set<T>.from(values),
      controlledValue: values,
      syncControlledValue: true,
      validator: validator,
      onSaved: onSaved,
      autovalidateMode: autovalidateMode,
      enabled: !disabled,
      builder: (field) => _buildContent(context, field),
    );
  }
}
