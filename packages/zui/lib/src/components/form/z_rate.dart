import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/l10n/z_locale_controller.dart';
import '../../core/theme/theme.dart';
import '../../internal/z_motion_primitives.dart';
import 'z_form.dart';

/// 跨端通用评分组件（支持全星/半星、滑动评分、再次点击清零、键盘步进与 [ZForm] 集成）。
/// 仅引用组件层 tokens（`context.zTokens.rate`）。
class ZRate extends StatefulWidget {
  const ZRate({
    super.key,
    required this.value,
    this.count = 5,
    this.allowHalf = false,
    this.allowClear = false,
    this.readonly = false,
    this.disabled = false,
    this.icon = Icons.star_rounded,
    this.voidIcon = Icons.star_outline_rounded,
    this.halfIcon = Icons.star_half_rounded,
    this.size,
    this.gutter,
    this.onChanged,
    this.semanticLabel,
    this.name,
    this.validator,
    this.onSaved,
    this.autovalidateMode,
  }) : assert(count >= 1, 'count must be >= 1');

  static const Key semanticsKey = ValueKey<String>('z_rate_semantics');

  final double value;
  final int count;
  final bool allowHalf;
  final bool allowClear;
  final bool readonly;
  final bool disabled;
  final IconData icon;
  final IconData voidIcon;
  final IconData halfIcon;
  final double? size;
  final double? gutter;
  final ValueChanged<double>? onChanged;
  final String? semanticLabel;

  /// [ZForm] 集成字段。
  final String? name;
  final FormFieldValidator<double>? validator;
  final FormFieldSetter<double>? onSaved;
  final AutovalidateMode? autovalidateMode;

  @override
  State<ZRate> createState() => _ZRateState();
}

class _ZRateState extends State<ZRate> with SingleTickerProviderStateMixin {
  static const int _staggerMs = 30;
  static const double _popPeakDelta = 0.18;

  final FocusNode _focusNode = FocusNode();
  int? _pressedStarIndex;
  int? _lastDragStarIndex;
  AnimationController? _popController;
  int _popStartIndex = 0;
  int _popEndIndex = -1;
  int _singlePopMs = 150;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ZMotion.isReduced(context) &&
        _popController != null &&
        _popController!.isAnimating) {
      _popController!
        ..stop()
        ..value = 1.0;
    }
  }

  @override
  void didUpdateWidget(ZRate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.disabled || widget.readonly || widget.onChanged == null) {
      if (_pressedStarIndex != null) {
        _pressedStarIndex = null;
      }
      _lastDragStarIndex = null;
      if (_popController != null && _popController!.isAnimating) {
        _popController!
          ..stop()
          ..value = 1.0;
      }
    }
  }

  @override
  void dispose() {
    _popController?.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _triggerPopRange(int start, int end) {
    if (!mounted || end < start || ZMotion.isReduced(context)) return;
    final fastDur = ZMotion.duration(context, (m) => m.fast);
    if (fastDur <= Duration.zero) return;
    final singleMs = math.max(1, fastDur.inMilliseconds);
    final totalMs = (end - start) * _staggerMs + singleMs;
    _popStartIndex = start;
    _popEndIndex = end;
    _singlePopMs = singleMs;
    final created = _popController == null;
    final controller = _popController ??= AnimationController(
      vsync: this,
      duration: Duration(milliseconds: totalMs),
    );
    controller
      ..duration = Duration(milliseconds: totalMs)
      ..forward(from: 0.0);
    if (created) {
      setState(() {});
    }
  }

  double _popScaleForStar(int index) {
    final controller = _popController;
    if (controller == null ||
        !controller.isAnimating ||
        index < _popStartIndex ||
        index > _popEndIndex) {
      return 1.0;
    }
    final totalMs = controller.duration?.inMilliseconds ?? _singlePopMs;
    final elapsedMs = controller.value * totalMs;
    final starOffsetMs = (index - _popStartIndex) * _staggerMs;
    final localT = ((elapsedMs - starOffsetMs) / _singlePopMs).clamp(0.0, 1.0);
    if (localT <= 0.0 || localT >= 1.0) return 1.0;
    return 1.0 + _popPeakDelta * math.sin(math.pi * localT);
  }

  double get _step => widget.allowHalf ? 0.5 : 1.0;

  int _starIndexFromLocalX(double dx, double starSize, double gutter) {
    final unit = starSize + gutter;
    if (unit <= 0) return 0;
    return (dx / unit).floor().clamp(0, widget.count - 1);
  }

  void _setPressedStar(int? index) {
    if (_pressedStarIndex != index && mounted) {
      setState(() => _pressedStarIndex = index);
    }
  }

  double _valueFromLocalX(double dx, double starSize, double gutter) {
    final unit = starSize + gutter;
    final raw = (dx / unit).clamp(0.0, widget.count.toDouble());
    final index = raw.floor();
    final fraction = raw - index;
    if (index >= widget.count) return widget.count.toDouble();
    if (widget.allowHalf && fraction <= 0.5 && fraction > 0) {
      return (index + 0.5).clamp(0.0, widget.count.toDouble());
    }
    if (raw == 0) return widget.allowHalf ? 0.5 : 1.0;
    return (index + 1).toDouble().clamp(0.0, widget.count.toDouble());
  }

  void _emit(
    double next,
    ZFormFieldState<double>? field, {
    bool isTap = false,
  }) {
    final clamped = next.clamp(0.0, widget.count.toDouble()).toDouble();
    final finalVal =
        (isTap && widget.allowClear && clamped == widget.value) ? 0.0 : clamped;
    widget.onChanged?.call(finalVal);
    field?.didChange(finalVal);
  }

  Widget _buildBody(BuildContext context, ZFormFieldState<double>? field) {
    final t = context.zTokens.rate;
    final l10n = context.zL10n;
    final effectiveDisabled = widget.disabled || (field?.isDisabled ?? false);
    final interactive = !effectiveDisabled &&
        !widget.readonly &&
        !(field?.isReadOnly ?? false) &&
        widget.onChanged != null;
    if (!interactive && _pressedStarIndex != null) {
      _pressedStarIndex = null;
    }

    final starSize = widget.size ?? t.iconSize;
    final gutter = widget.gutter ?? t.gutter;
    final activeColor =
        effectiveDisabled ? t.disabledActiveColor : t.activeColor;
    final voidColor = effectiveDisabled ? t.disabledVoidColor : t.voidColor;
    final valueStr = widget.value == widget.value.roundToDouble()
        ? widget.value.round().toString()
        : widget.value.toStringAsFixed(1);
    String fmtRate(double v) {
      final c = v.clamp(0.0, widget.count.toDouble()).toDouble();
      return c == c.roundToDouble()
          ? c.round().toString()
          : c.toStringAsFixed(1);
    }

    final popController = _popController;
    final fastDur = ZMotion.duration(context, (m) => m.fast);
    final enterCurve = ZMotion.curve(context, (m) => m.enter);

    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < widget.count; i++) ...[
          if (i > 0) SizedBox(width: gutter),
          Builder(
            builder: (_) {
              final starValue = i + 1;
              final IconData iconData;
              final Color color;
              if (widget.value >= starValue) {
                iconData = widget.icon;
                color = activeColor;
              } else if (widget.allowHalf && widget.value >= starValue - 0.5) {
                iconData = widget.halfIcon;
                color = activeColor;
              } else {
                iconData = widget.voidIcon;
                color = voidColor;
              }
              final baseStar = AnimatedScale(
                scale: (interactive &&
                        _pressedStarIndex == i &&
                        ZMotion.shouldAnimateSpatial(context))
                    ? 1.18
                    : 1.0,
                duration: fastDur,
                curve: enterCurve,
                child: Icon(iconData, size: starSize, color: color),
              );
              if (popController == null || !interactive) {
                return baseStar;
              }
              return AnimatedBuilder(
                animation: popController,
                child: baseStar,
                builder: (context, child) {
                  final s = ZMotion.shouldAnimateSpatial(context)
                      ? _popScaleForStar(i)
                      : 1.0;
                  if (s == 1.0) return child!;
                  return Transform.scale(scale: s, child: child);
                },
              );
            },
          ),
        ],
      ],
    );

    final control = CallbackShortcuts(
      bindings: !interactive
          ? const {}
          : <ShortcutActivator, VoidCallback>{
              const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
                  _emit(widget.value + _step, field),
              const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
                  _emit(widget.value + _step, field),
              const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
                  _emit(widget.value - _step, field),
              const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
                  _emit(widget.value - _step, field),
            },
      child: Focus(
        focusNode: _focusNode,
        canRequestFocus: interactive,
        child: Semantics(
          key: ZRate.semanticsKey,
          container: true,
          slider: true,
          enabled: interactive,
          label: widget.semanticLabel ?? l10n.rateSemanticLabel,
          value: l10n.rateStarsValue(valueStr),
          increasedValue: interactive && widget.value < widget.count
              ? l10n.rateStarsValue(fmtRate(widget.value + _step))
              : null,
          decreasedValue: interactive && widget.value > 0
              ? l10n.rateStarsValue(fmtRate(widget.value - _step))
              : null,
          onIncrease: interactive && widget.value < widget.count
              ? () => _emit(widget.value + _step, field)
              : null,
          onDecrease: interactive && widget.value > 0
              ? () => _emit(widget.value - _step, field)
              : null,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: !interactive
                ? null
                : (d) => _setPressedStar(
                      _starIndexFromLocalX(
                        d.localPosition.dx,
                        starSize,
                        gutter,
                      ),
                    ),
            onTapCancel: !interactive ? null : () => _setPressedStar(null),
            onTapUp: !interactive
                ? null
                : (d) {
                    _setPressedStar(null);
                    _focusNode.requestFocus();
                    final rawVal =
                        _valueFromLocalX(d.localPosition.dx, starSize, gutter);
                    final clamped =
                        rawVal.clamp(0.0, widget.count.toDouble()).toDouble();
                    final finalVal =
                        (widget.allowClear && clamped == widget.value)
                            ? 0.0
                            : clamped;
                    _emit(rawVal, field, isTap: true);
                    if (finalVal > 0) {
                      ZHaptics.selectionClick(context);
                      _triggerPopRange(0, finalVal.ceil() - 1);
                    }
                  },
            onHorizontalDragStart: !interactive
                ? null
                : (_) {
                    _lastDragStarIndex = null;
                    _setPressedStar(null);
                  },
            onHorizontalDragUpdate: !interactive
                ? null
                : (d) {
                    final starIdx = _starIndexFromLocalX(
                      d.localPosition.dx,
                      starSize,
                      gutter,
                    );
                    if (_lastDragStarIndex != starIdx) {
                      _lastDragStarIndex = starIdx;
                      _setPressedStar(null);
                      ZHaptics.selectionClick(context);
                      _triggerPopRange(starIdx, starIdx);
                    }
                    _emit(
                      _valueFromLocalX(d.localPosition.dx, starSize, gutter),
                      field,
                    );
                  },
            onHorizontalDragEnd: !interactive
                ? null
                : (_) {
                    _lastDragStarIndex = null;
                    _setPressedStar(null);
                  },
            onHorizontalDragCancel: !interactive
                ? null
                : () {
                    _lastDragStarIndex = null;
                    _setPressedStar(null);
                  },
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: t.minTouchTarget),
              child: Align(
                alignment: Alignment.centerLeft,
                widthFactor: 1,
                child: row,
              ),
            ),
          ),
        ),
      ),
    );

    if (field == null || !field.hasError || field.errorText == null) {
      return control;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        control,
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

    return ZFormField<double>(
      name: widget.name,
      initialValue: widget.value,
      controlledValue: widget.value,
      syncControlledValue: true,
      validator: widget.validator,
      onSaved: widget.onSaved,
      autovalidateMode: widget.autovalidateMode,
      enabled: !widget.disabled,
      builder: (field) => _buildBody(context, field),
    );
  }
}
