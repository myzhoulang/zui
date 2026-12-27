import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/l10n/z_locale_controller.dart';
import '../../core/theme/theme.dart';
import 'z_form.dart';

double _snapToStep(double value, double min, double max, double? step) {
  final clamped = value.clamp(min, max).toDouble();
  if (step == null || step <= 0) return clamped;
  final steps = ((clamped - min) / step).round();
  final snapped = min + steps * step;
  return snapped.clamp(min, max).toDouble();
}

String _defaultFormat(double v) {
  if (v == v.roundToDouble()) return v.round().toString();
  return v.toStringAsFixed(1);
}

/// 跨端通用单滑块组件（支持刻度标记、值标签、键盘步进、Semantics 与 [ZForm] 集成）。
/// 仅引用组件层 tokens（`context.zTokens.slider`）。
class ZSlider extends StatefulWidget {
  const ZSlider({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 100,
    this.step,
    this.onChanged,
    this.onChangeEnd,
    this.disabled = false,
    this.showValueLabel = false,
    this.valueFormatter,
    this.marks,
    this.semanticLabel,
    this.name,
    this.validator,
    this.onSaved,
    this.autovalidateMode,
  }) : assert(min < max, 'min must be < max');

  static const Key semanticsKey = ValueKey<String>('z_slider_semantics');

  final double value;
  final double min;
  final double max;
  final double? step;
  final ValueChanged<double>? onChanged;
  final ValueChanged<double>? onChangeEnd;
  final bool disabled;
  final bool showValueLabel;
  final String Function(double value)? valueFormatter;
  final Map<double, String>? marks;
  final String? semanticLabel;

  /// [ZForm] 集成字段。
  final String? name;
  final FormFieldValidator<double>? validator;
  final FormFieldSetter<double>? onSaved;
  final AutovalidateMode? autovalidateMode;

  @override
  State<ZSlider> createState() => _ZSliderState();
}

class _ZSliderState extends State<ZSlider> {
  final FocusNode _focusNode = FocusNode();
  bool _isDragging = false;

  @override
  void didUpdateWidget(ZSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((widget.disabled || widget.onChanged == null) && _isDragging) {
      _isDragging = false;
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _setDragging(bool value) {
    if (_isDragging != value && mounted) {
      setState(() => _isDragging = value);
    }
  }

  double get _keyboardStep => (widget.step != null && widget.step! > 0)
      ? widget.step!
      : (widget.max - widget.min) / 20;

  void _emit(double raw, ZFormFieldState<double>? field, {bool end = false}) {
    final next = _snapToStep(raw, widget.min, widget.max, widget.step);
    widget.onChanged?.call(next);
    field?.didChange(next);
    if (end) widget.onChangeEnd?.call(next);
  }

  Widget _buildSlider(BuildContext context, ZFormFieldState<double>? field) {
    final t = context.zTokens.slider;
    final l10n = context.zL10n;
    final effectiveDisabled = widget.disabled ||
        (field?.isDisabled ?? false) ||
        widget.onChanged == null;
    if (effectiveDisabled && _isDragging) {
      _isDragging = false;
    }
    final clamped = widget.value.clamp(widget.min, widget.max).toDouble();
    final ratio = (clamped - widget.min) / (widget.max - widget.min);
    final fmt = widget.valueFormatter ?? _defaultFormat;

    final activeColor =
        effectiveDisabled ? t.disabledActiveTrackColor : t.activeTrackColor;
    final inactiveColor =
        effectiveDisabled ? t.disabledInactiveTrackColor : t.inactiveTrackColor;
    final thumbBorder =
        effectiveDisabled ? t.disabledThumbBorderColor : t.thumbBorderColor;

    final sliderWidget = LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth;
        final pad = t.thumbSize / 2;
        final usableWidth = math.max(1.0, totalWidth - pad * 2);
        final thumbX = pad + usableWidth * ratio;

        double dxToValue(double dx) {
          final r = ((dx - pad) / usableWidth).clamp(0.0, 1.0);
          return widget.min + r * (widget.max - widget.min);
        }

        final control = CallbackShortcuts(
          bindings: effectiveDisabled
              ? const {}
              : <ShortcutActivator, VoidCallback>{
                  const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
                      _emit(clamped + _keyboardStep, field, end: true),
                  const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
                      _emit(clamped + _keyboardStep, field, end: true),
                  const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
                      _emit(clamped - _keyboardStep, field, end: true),
                  const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
                      _emit(clamped - _keyboardStep, field, end: true),
                  const SingleActivator(LogicalKeyboardKey.home): () =>
                      _emit(widget.min, field, end: true),
                  const SingleActivator(LogicalKeyboardKey.end): () =>
                      _emit(widget.max, field, end: true),
                },
          child: Focus(
            focusNode: _focusNode,
            canRequestFocus: !effectiveDisabled,
            child: Semantics(
              key: ZSlider.semanticsKey,
              container: true,
              slider: true,
              enabled: !effectiveDisabled,
              label: widget.semanticLabel ?? l10n.sliderSemanticLabel,
              value: fmt(clamped),
              increasedValue: effectiveDisabled
                  ? null
                  : fmt(
                      _snapToStep(
                        clamped + _keyboardStep,
                        widget.min,
                        widget.max,
                        widget.step,
                      ),
                    ),
              decreasedValue: effectiveDisabled
                  ? null
                  : fmt(
                      _snapToStep(
                        clamped - _keyboardStep,
                        widget.min,
                        widget.max,
                        widget.step,
                      ),
                    ),
              onIncrease: effectiveDisabled
                  ? null
                  : () => _emit(clamped + _keyboardStep, field, end: true),
              onDecrease: effectiveDisabled
                  ? null
                  : () => _emit(clamped - _keyboardStep, field, end: true),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: effectiveDisabled
                    ? null
                    : (d) {
                        _setDragging(true);
                        _focusNode.requestFocus();
                        _emit(dxToValue(d.localPosition.dx), field, end: true);
                      },
                onTapUp: effectiveDisabled ? null : (_) => _setDragging(false),
                onTapCancel:
                    effectiveDisabled ? null : () => _setDragging(false),
                onHorizontalDragStart:
                    effectiveDisabled ? null : (_) => _setDragging(true),
                onHorizontalDragUpdate: effectiveDisabled
                    ? null
                    : (d) => _emit(dxToValue(d.localPosition.dx), field),
                onHorizontalDragEnd: effectiveDisabled
                    ? null
                    : (_) {
                        _setDragging(false);
                        widget.onChangeEnd?.call(clamped);
                      },
                onHorizontalDragCancel:
                    effectiveDisabled ? null : () => _setDragging(false),
                child: SizedBox(
                  height: t.minTouchTarget,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.centerLeft,
                    children: [
                      Positioned(
                        left: pad,
                        right: pad,
                        child: Container(
                          height: t.trackHeight,
                          decoration: BoxDecoration(
                            color: inactiveColor,
                            borderRadius: BorderRadius.circular(ZRadius.pill),
                          ),
                        ),
                      ),
                      Positioned(
                        left: pad,
                        width: math.max(0.0, thumbX - pad),
                        child: Container(
                          height: t.trackHeight,
                          decoration: BoxDecoration(
                            color: activeColor,
                            borderRadius: BorderRadius.circular(ZRadius.pill),
                          ),
                        ),
                      ),
                      if (widget.showValueLabel)
                        Positioned(
                          left: (thumbX - 24)
                              .clamp(0.0, math.max(0.0, totalWidth - 48)),
                          top: -12,
                          child: AnimatedScale(
                            scale: (!effectiveDisabled &&
                                    _isDragging &&
                                    ZMotion.shouldAnimateSpatial(context))
                                ? 1.06
                                : 1.0,
                            duration: ZMotion.resolve(context, ZMotion.fast),
                            curve: ZMotion.enterCurve,
                            child: Container(
                              constraints: const BoxConstraints(minWidth: 28),
                              padding: const EdgeInsets.symmetric(
                                horizontal: ZSpacing.s1,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: t.valueLabelBg,
                                borderRadius: BorderRadius.circular(ZRadius.sm),
                              ),
                              child: Text(
                                fmt(clamped),
                                textAlign: TextAlign.center,
                                textHeightBehavior:
                                    ZTextStyles.defaultTextHeightBehavior,
                                style: ZTextStyles.tag.copyWith(
                                  color: t.valueLabelText,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      Positioned(
                        left: thumbX - t.thumbSize / 2,
                        child: AnimatedScale(
                          scale: (!effectiveDisabled &&
                                  _isDragging &&
                                  ZMotion.shouldAnimateSpatial(context))
                              ? 1.16
                              : 1.0,
                          duration: ZMotion.resolve(context, ZMotion.fast),
                          curve: ZMotion.enterCurve,
                          child: Container(
                            width: t.thumbSize,
                            height: t.thumbSize,
                            decoration: BoxDecoration(
                              color: t.thumbColor,
                              shape: BoxShape.circle,
                              border: Border.all(color: thumbBorder, width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      ZTokens.pureDark.withValues(alpha: 0.12),
                                  blurRadius: 4,
                                  offset: const Offset(0, 1),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );

        final marks = widget.marks;
        if (marks == null || marks.isEmpty) {
          return control;
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            control,
            SizedBox(
              height: 20,
              child: Stack(
                children: [
                  for (final entry in marks.entries)
                    Positioned(
                      left: (pad +
                              usableWidth *
                                  ((entry.key - widget.min) /
                                          (widget.max - widget.min))
                                      .clamp(0.0, 1.0) -
                              20)
                          .clamp(0.0, math.max(0.0, totalWidth - 40)),
                      child: SizedBox(
                        width: 40,
                        child: Text(
                          entry.value,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textHeightBehavior:
                              ZTextStyles.defaultTextHeightBehavior,
                          style: ZTextStyles.tag.copyWith(
                            color: t.markTextColor,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );

    if (field == null || !field.hasError || field.errorText == null) {
      return sliderWidget;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sliderWidget,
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
    final attachForm = widget.name != null ||
        widget.validator != null ||
        widget.onSaved != null;
    if (!attachForm) return _buildSlider(context, null);

    return ZFormField<double>(
      name: widget.name,
      initialValue: widget.value,
      controlledValue: widget.value,
      syncControlledValue: true,
      validator: widget.validator,
      onSaved: widget.onSaved,
      autovalidateMode: widget.autovalidateMode,
      enabled: !widget.disabled,
      builder: (field) => _buildSlider(context, field),
    );
  }
}

/// 跨端通用双滑块区间选择组件。
/// 基于原型实测定案：当两滑块重合时，按首帧拖拽方向决定激活滑块（向右移动上限、向左移动下限）；
/// 支持最小间隔 [minGap]、键盘步进、双节点 Semantics 与 [ZForm] 集成。
class ZRangeSlider extends StatefulWidget {
  const ZRangeSlider({
    super.key,
    required this.values,
    this.min = 0,
    this.max = 100,
    this.step,
    this.minGap = 0,
    this.onChanged,
    this.onChangeEnd,
    this.disabled = false,
    this.showValueLabel = false,
    this.valueFormatter,
    this.marks,
    this.startSemanticLabel,
    this.endSemanticLabel,
    this.name,
    this.validator,
    this.onSaved,
    this.autovalidateMode,
  })  : assert(min < max, 'min must be < max'),
        assert(minGap >= 0, 'minGap must be >= 0');

  static const Key startSemanticsKey = ValueKey<String>('z_range_start_sem');
  static const Key endSemanticsKey = ValueKey<String>('z_range_end_sem');

  final RangeValues values;
  final double min;
  final double max;
  final double? step;
  final double minGap;
  final ValueChanged<RangeValues>? onChanged;
  final ValueChanged<RangeValues>? onChangeEnd;
  final bool disabled;
  final bool showValueLabel;
  final String Function(double value)? valueFormatter;
  final Map<double, String>? marks;
  final String? startSemanticLabel;
  final String? endSemanticLabel;

  /// [ZForm] 集成字段。
  final String? name;
  final FormFieldValidator<RangeValues>? validator;
  final FormFieldSetter<RangeValues>? onSaved;
  final AutovalidateMode? autovalidateMode;

  @override
  State<ZRangeSlider> createState() => _ZRangeSliderState();
}

class _ZRangeSliderState extends State<ZRangeSlider> {
  final FocusNode _startFocusNode = FocusNode();
  final FocusNode _endFocusNode = FocusNode();
  int? _activeThumb; // 0 = start, 1 = end
  bool _pendingOverlap = false;
  double _overlapOriginX = 0;

  @override
  void didUpdateWidget(ZRangeSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((widget.disabled || widget.onChanged == null) &&
        (_activeThumb != null || _pendingOverlap)) {
      _activeThumb = null;
      _pendingOverlap = false;
    }
  }

  @override
  void dispose() {
    _startFocusNode.dispose();
    _endFocusNode.dispose();
    super.dispose();
  }

  double get _keyboardStep => (widget.step != null && widget.step! > 0)
      ? widget.step!
      : (widget.max - widget.min) / 20;

  void _emit(
    RangeValues next,
    ZFormFieldState<RangeValues>? field, {
    bool end = false,
  }) {
    widget.onChanged?.call(next);
    field?.didChange(next);
    if (end) widget.onChangeEnd?.call(next);
  }

  void _updateStart(
    double raw,
    RangeValues current,
    ZFormFieldState<RangeValues>? field, {
    bool end = false,
  }) {
    final maxStart = math.max(widget.min, current.end - widget.minGap);
    final nextStart = _snapToStep(raw, widget.min, maxStart, widget.step);
    _emit(RangeValues(nextStart, current.end), field, end: end);
  }

  void _updateEnd(
    double raw,
    RangeValues current,
    ZFormFieldState<RangeValues>? field, {
    bool end = false,
  }) {
    final minEnd = math.min(widget.max, current.start + widget.minGap);
    final nextEnd = _snapToStep(raw, minEnd, widget.max, widget.step);
    _emit(RangeValues(current.start, nextEnd), field, end: end);
  }

  Widget _buildThumb({
    required BuildContext context,
    required double centerX,
    required double totalWidth,
    required double value,
    required String label,
    required Key semanticsKey,
    required FocusNode focusNode,
    required bool enabled,
    required bool isActive,
    required String? increasedValue,
    required String? decreasedValue,
    required VoidCallback onIncrease,
    required VoidCallback onDecrease,
    required String Function(double) fmt,
  }) {
    final t = context.zTokens.slider;
    final thumbBorder =
        enabled ? t.thumbBorderColor : t.disabledThumbBorderColor;

    return Positioned(
      left: centerX - t.minTouchTarget / 2,
      width: t.minTouchTarget,
      height: t.minTouchTarget,
      child: CallbackShortcuts(
        bindings: enabled
            ? <ShortcutActivator, VoidCallback>{
                const SingleActivator(LogicalKeyboardKey.arrowRight):
                    onIncrease,
                const SingleActivator(LogicalKeyboardKey.arrowUp): onIncrease,
                const SingleActivator(LogicalKeyboardKey.arrowLeft): onDecrease,
                const SingleActivator(LogicalKeyboardKey.arrowDown): onDecrease,
              }
            : const {},
        child: Focus(
          focusNode: focusNode,
          canRequestFocus: enabled,
          child: Semantics(
            key: semanticsKey,
            container: true,
            slider: true,
            enabled: enabled,
            label: label,
            value: fmt(value),
            increasedValue: enabled ? increasedValue : null,
            decreasedValue: enabled ? decreasedValue : null,
            onIncrease: enabled ? onIncrease : null,
            onDecrease: enabled ? onDecrease : null,
            child: Center(
              child: AnimatedScale(
                scale: (isActive && ZMotion.shouldAnimateSpatial(context))
                    ? 1.16
                    : 1.0,
                duration: ZMotion.resolve(context, ZMotion.fast),
                curve: ZMotion.enterCurve,
                child: Container(
                  width: t.thumbSize,
                  height: t.thumbSize,
                  decoration: BoxDecoration(
                    color: t.thumbColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: thumbBorder, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: ZTokens.pureDark.withValues(alpha: 0.12),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, ZFormFieldState<RangeValues>? field) {
    final t = context.zTokens.slider;
    final l10n = context.zL10n;
    final effectiveDisabled = widget.disabled ||
        (field?.isDisabled ?? false) ||
        widget.onChanged == null;
    if (effectiveDisabled && (_activeThumb != null || _pendingOverlap)) {
      _activeThumb = null;
      _pendingOverlap = false;
    }
    final fmt = widget.valueFormatter ?? _defaultFormat;

    final startVal =
        widget.values.start.clamp(widget.min, widget.max).toDouble();
    final endVal = widget.values.end.clamp(startVal, widget.max).toDouble();
    final current = RangeValues(startVal, endVal);

    final activeColor =
        effectiveDisabled ? t.disabledActiveTrackColor : t.activeTrackColor;
    final inactiveColor =
        effectiveDisabled ? t.disabledInactiveTrackColor : t.inactiveTrackColor;

    final sliderWidget = LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth;
        final pad = t.thumbSize / 2;
        final usableWidth = math.max(1.0, totalWidth - pad * 2);
        final span = widget.max - widget.min;
        final startX = pad + usableWidth * ((startVal - widget.min) / span);
        final endX = pad + usableWidth * ((endVal - widget.min) / span);

        double dxToValue(double dx) {
          final r = ((dx - pad) / usableWidth).clamp(0.0, 1.0);
          return widget.min + r * span;
        }

        void pickThumb(double dx) {
          int? next;
          if ((startX - endX).abs() < 1) {
            if (startVal <= widget.min) {
              next = 1;
              _pendingOverlap = false;
            } else if (endVal >= widget.max) {
              next = 0;
              _pendingOverlap = false;
            } else {
              next = null;
              _pendingOverlap = true;
              _overlapOriginX = dx;
            }
          } else {
            _pendingOverlap = false;
            next = (dx - startX).abs() <= (dx - endX).abs() ? 0 : 1;
          }
          if (_activeThumb != next && mounted) {
            setState(() => _activeThumb = next);
          }
        }

        void handleDragUpdate(double dx) {
          if (_pendingOverlap) {
            final delta = dx - _overlapOriginX;
            if (delta.abs() < 1) return;
            final next = delta > 0 ? 1 : 0;
            _pendingOverlap = false;
            if (_activeThumb != next && mounted) {
              setState(() => _activeThumb = next);
            }
          }
          if (_activeThumb == 0) {
            _updateStart(dxToValue(dx), current, field);
          } else if (_activeThumb == 1) {
            _updateEnd(dxToValue(dx), current, field);
          }
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragStart: effectiveDisabled
                  ? null
                  : (d) => pickThumb(d.localPosition.dx),
              onHorizontalDragUpdate: effectiveDisabled
                  ? null
                  : (d) => handleDragUpdate(d.localPosition.dx),
              onHorizontalDragEnd: effectiveDisabled
                  ? null
                  : (_) {
                      if (_activeThumb != null && mounted) {
                        setState(() => _activeThumb = null);
                      }
                      _pendingOverlap = false;
                      widget.onChangeEnd?.call(current);
                    },
              onHorizontalDragCancel: effectiveDisabled
                  ? null
                  : () {
                      if (_activeThumb != null && mounted) {
                        setState(() => _activeThumb = null);
                      }
                      _pendingOverlap = false;
                    },
              child: SizedBox(
                height: t.minTouchTarget,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.centerLeft,
                  children: [
                    Positioned(
                      left: pad,
                      right: pad,
                      child: Container(
                        height: t.trackHeight,
                        decoration: BoxDecoration(
                          color: inactiveColor,
                          borderRadius: BorderRadius.circular(ZRadius.pill),
                        ),
                      ),
                    ),
                    Positioned(
                      left: startX,
                      width: math.max(0.0, endX - startX),
                      child: Container(
                        height: t.trackHeight,
                        decoration: BoxDecoration(
                          color: activeColor,
                          borderRadius: BorderRadius.circular(ZRadius.pill),
                        ),
                      ),
                    ),
                    _buildThumb(
                      context: context,
                      centerX: startX,
                      totalWidth: totalWidth,
                      value: startVal,
                      label: widget.startSemanticLabel ?? l10n.sliderStartLabel,
                      semanticsKey: ZRangeSlider.startSemanticsKey,
                      focusNode: _startFocusNode,
                      enabled: !effectiveDisabled,
                      isActive: !effectiveDisabled && _activeThumb == 0,
                      increasedValue: fmt(
                        _snapToStep(
                          startVal + _keyboardStep,
                          widget.min,
                          math.max(widget.min, endVal - widget.minGap),
                          widget.step,
                        ),
                      ),
                      decreasedValue: fmt(
                        _snapToStep(
                          startVal - _keyboardStep,
                          widget.min,
                          math.max(widget.min, endVal - widget.minGap),
                          widget.step,
                        ),
                      ),
                      onIncrease: () => _updateStart(
                        startVal + _keyboardStep,
                        current,
                        field,
                        end: true,
                      ),
                      onDecrease: () => _updateStart(
                        startVal - _keyboardStep,
                        current,
                        field,
                        end: true,
                      ),
                      fmt: fmt,
                    ),
                    _buildThumb(
                      context: context,
                      centerX: endX,
                      totalWidth: totalWidth,
                      value: endVal,
                      label: widget.endSemanticLabel ?? l10n.sliderEndLabel,
                      semanticsKey: ZRangeSlider.endSemanticsKey,
                      focusNode: _endFocusNode,
                      enabled: !effectiveDisabled,
                      isActive: !effectiveDisabled && _activeThumb == 1,
                      increasedValue: fmt(
                        _snapToStep(
                          endVal + _keyboardStep,
                          math.min(widget.max, startVal + widget.minGap),
                          widget.max,
                          widget.step,
                        ),
                      ),
                      decreasedValue: fmt(
                        _snapToStep(
                          endVal - _keyboardStep,
                          math.min(widget.max, startVal + widget.minGap),
                          widget.max,
                          widget.step,
                        ),
                      ),
                      onIncrease: () => _updateEnd(
                        endVal + _keyboardStep,
                        current,
                        field,
                        end: true,
                      ),
                      onDecrease: () => _updateEnd(
                        endVal - _keyboardStep,
                        current,
                        field,
                        end: true,
                      ),
                      fmt: fmt,
                    ),
                  ],
                ),
              ),
            ),
            if (widget.showValueLabel)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  '${fmt(startVal)} - ${fmt(endVal)}',
                  textAlign: TextAlign.center,
                  textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                  style: ZTextStyles.caption.copyWith(
                    color: context.zTokens.textSecondary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
          ],
        );
      },
    );

    if (field == null || !field.hasError || field.errorText == null) {
      return sliderWidget;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sliderWidget,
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
    final attachForm = widget.name != null ||
        widget.validator != null ||
        widget.onSaved != null;
    if (!attachForm) return _buildBody(context, null);

    return ZFormField<RangeValues>(
      name: widget.name,
      initialValue: widget.values,
      controlledValue: widget.values,
      syncControlledValue: true,
      validator: widget.validator,
      onSaved: widget.onSaved,
      autovalidateMode: widget.autovalidateMode,
      enabled: !widget.disabled,
      builder: (field) => _buildBody(context, field),
    );
  }
}
