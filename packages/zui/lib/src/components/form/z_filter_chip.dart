import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import '../../internal/z_focus_traversal.dart';
import '../../internal/z_pressable.dart';
import 'z_form.dart';

/// 筛选 chip：选中态主色底白字 + 右下角浅色角标勾（角标底为派生色）。
/// 支持可选前置 [icon]、禁用态 [disabled]。
/// 只引用组件层 tokens（`context.zTokens.filterChip`）。
class ZFilterChip extends StatelessWidget {
  const ZFilterChip({
    super.key,
    required this.label,
    required this.selected,
    this.onTap,
    this.disabled = false,
    this.icon,
    this.iconColor,
    this.focusNode,
    this.autofocus = false,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final bool disabled;
  final Widget? icon;
  final Color? iconColor;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.filterChip;
    final interactive = !disabled && onTap != null;
    final bgColor =
        disabled ? t.disabledBg : (selected ? t.selectedBg : t.unselectedBg);
    final fgColor = disabled
        ? t.disabledText
        : (selected ? t.selectedText : t.unselectedText);
    final effectiveIconColor = disabled
        ? t.disabledText
        : (iconColor ?? (selected ? t.iconColor : t.unselectedText));

    final textWidget = Text(
      label,
      textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
      style: ZTextStyles.caption.copyWith(color: fgColor),
    );
    return Semantics(
      button: true,
      enabled: interactive,
      selected: selected,
      label: label,
      child: ZPressable(
        disabled: !interactive,
        onTap: interactive ? onTap : null,
        borderRadius: BorderRadius.circular(t.radius),
        semanticButton: false,
        focusNode: focusNode,
        autofocus: autofocus,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(t.radius),
          clipBehavior: selected && !disabled
              ? Clip.antiAliasWithSaveLayer
              : Clip.antiAlias,
          child: Container(
            height: t.height,
            color: bgColor,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: ZSpacing.s3),
                  child: icon == null
                      ? textWidget
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconTheme(
                              data: IconThemeData(
                                size: t.iconSize,
                                color: effectiveIconColor,
                              ),
                              child: icon!,
                            ),
                            SizedBox(width: t.iconGap),
                            textWidget,
                          ],
                        ),
                ),
                if (selected && !disabled)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: CustomPaint(
                      size: const Size(9, 10),
                      painter: _ZCornerCheckBadgePainter(
                        bgColor: t.badgeBg,
                        checkColor: t.badgeCheck,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 筛选标签组选项定义。
class ZFilterChipOption<T> {
  const ZFilterChipOption({
    required this.value,
    required this.label,
    this.icon,
    this.iconColor,
    this.disabled = false,
  });

  final T value;
  final String label;
  final Widget? icon;
  final Color? iconColor;
  final bool disabled;
}

/// 筛选标签组：支持单选/多选、可取消单选、最多可选数量 [max]、横向滚动及 [ZForm] 集成。
class ZFilterChipGroup<T> extends StatelessWidget {
  const ZFilterChipGroup({
    super.key,
    required this.options,
    required this.values,
    this.onChanged,
    this.multiSelect = true,
    this.allowDeselect = true,
    this.max,
    this.onExceedMax,
    this.disabled = false,
    this.scrollable = false,
    this.spacing = ZSpacing.s2,
    this.runSpacing = ZSpacing.s2,
    this.name,
    this.validator,
    this.onSaved,
    this.autovalidateMode,
  });

  final List<ZFilterChipOption<T>> options;
  final Set<T> values;
  final ValueChanged<Set<T>>? onChanged;
  final bool multiSelect;
  final bool allowDeselect;
  final int? max;
  final VoidCallback? onExceedMax;
  final bool disabled;
  final bool scrollable;
  final double spacing;
  final double runSpacing;

  /// [ZForm] 集成字段。
  final String? name;
  final FormFieldValidator<Set<T>>? validator;
  final FormFieldSetter<Set<T>>? onSaved;
  final AutovalidateMode? autovalidateMode;

  void _handleTap(
    ZFilterChipOption<T> opt,
    ZFormFieldState<Set<T>>? field,
  ) {
    if (onChanged == null) return;
    final alreadySelected = values.contains(opt.value);
    if (!multiSelect) {
      if (alreadySelected) {
        if (!allowDeselect) return;
        final next = <T>{};
        onChanged!(next);
        field?.didChange(next);
        return;
      }
      final next = <T>{opt.value};
      onChanged!(next);
      field?.didChange(next);
      return;
    }

    final next = Set<T>.from(values);
    if (alreadySelected) {
      if (!allowDeselect && next.length == 1) return;
      next.remove(opt.value);
    } else {
      if (max != null && next.length >= max!) {
        onExceedMax?.call();
        return;
      }
      next.add(opt.value);
    }
    onChanged!(next);
    field?.didChange(next);
  }

  Widget _buildContent(
    BuildContext context,
    ZFormFieldState<Set<T>>? field,
  ) {
    final effectiveDisabled = disabled ||
        (field?.isDisabled ?? false) ||
        (field?.isReadOnly ?? false);
    final atMax = multiSelect && max != null && values.length >= max!;

    final chips = <Widget>[
      for (final opt in options)
        Builder(
          builder: (_) {
            final isSelected = values.contains(opt.value);
            final blockedByMax = atMax && !isSelected && onExceedMax == null;
            final chipDisabled =
                effectiveDisabled || opt.disabled || blockedByMax;
            return ZFilterChip(
              label: opt.label,
              selected: isSelected,
              icon: opt.icon,
              iconColor: opt.iconColor,
              disabled: chipDisabled,
              onTap: onChanged == null || chipDisabled
                  ? null
                  : () => _handleTap(opt, field),
            );
          },
        ),
    ];

    final Widget layout = scrollable
        ? SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < chips.length; i++) ...[
                  if (i > 0) SizedBox(width: spacing),
                  chips[i],
                ],
              ],
            ),
          )
        : Wrap(
            spacing: spacing,
            runSpacing: runSpacing,
            children: chips,
          );

    final group = ZCompositeFocusGroup(
      axis: Axis.horizontal,
      allowCrossAxisArrows: true,
      child: layout,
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

class _ZCornerCheckBadgePainter extends CustomPainter {
  const _ZCornerCheckBadgePainter({
    required this.bgColor,
    required this.checkColor,
  });

  final Color bgColor;
  final Color checkColor;

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()
      ..color = bgColor
      ..isAntiAlias = true;
    canvas.drawCircle(
      Offset(size.width - 1, size.height - 2),
      8,
      bgPaint,
    );

    final checkPaint = Paint()
      ..color = checkColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;
    final path = Path()
      ..moveTo(3.1, 5.9)
      ..lineTo(4.7, 7.5)
      ..lineTo(7.9, 4.3);
    canvas.drawPath(path, checkPaint);
  }

  @override
  bool shouldRepaint(_ZCornerCheckBadgePainter oldDelegate) {
    return oldDelegate.bgColor != bgColor ||
        oldDelegate.checkColor != checkColor;
  }
}
