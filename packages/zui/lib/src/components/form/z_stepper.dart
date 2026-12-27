import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/l10n/z_locale_controller.dart';
import '../../core/theme/theme.dart';
import '../../internal/z_motion_primitives.dart';
import '../../internal/z_pressable.dart';
import 'z_form.dart';

/// 步进器视觉样式。
enum ZStepperTheme { square, round }

/// 跨端通用数值步进器组件。
/// 支持整数/小数精确计算（消除浮点漂移）、长按连加/连减、键盘方向键步进、
/// 失焦自动钳制 `[min, max]`、无障碍 [Semantics] 增减语义以及 [ZForm] 集成。
/// 仅引用组件层 tokens（`context.zTokens.stepper`）。
class ZStepper extends StatefulWidget {
  const ZStepper({
    super.key,
    required this.value,
    this.onChanged,
    this.min = 0,
    this.max = 999999,
    this.step = 1,
    this.decimalLength = 0,
    this.disabled = false,
    this.disableInput = false,
    this.disableMinus = false,
    this.disablePlus = false,
    this.showMinus = true,
    this.showPlus = true,
    this.longPress = true,
    this.theme = ZStepperTheme.square,
    this.semanticLabel,
    this.name,
    this.validator,
    this.onSaved,
    this.autovalidateMode,
  })  : assert(min <= max, 'min must be <= max'),
        assert(step > 0, 'step must be > 0'),
        assert(decimalLength >= 0, 'decimalLength must be >= 0');

  /// 减号按钮 Key。
  static const Key minusButtonKey = ValueKey<String>('z_stepper_minus');

  /// 加号按钮 Key。
  static const Key plusButtonKey = ValueKey<String>('z_stepper_plus');

  /// 中间数值输入框 Key。
  static const Key inputKey = ValueKey<String>('z_stepper_input');

  /// 外层无障碍语义节点 Key。
  static const Key semanticsKey = ValueKey<String>('z_stepper_semantics');

  final double value;
  final ValueChanged<double>? onChanged;
  final double min;
  final double max;
  final double step;
  final int decimalLength;
  final bool disabled;
  final bool disableInput;
  final bool disableMinus;
  final bool disablePlus;
  final bool showMinus;
  final bool showPlus;
  final bool longPress;
  final ZStepperTheme theme;
  final String? semanticLabel;

  /// [ZForm] 集成字段。
  final String? name;
  final FormFieldValidator<double>? validator;
  final FormFieldSetter<double>? onSaved;
  final AutovalidateMode? autovalidateMode;

  @override
  State<ZStepper> createState() => _ZStepperState();
}

class _ZStepperState extends State<ZStepper> {
  final ZMicroShakeController _shakeController = ZMicroShakeController();
  late TextEditingController _textController;
  late FocusNode _inputFocusNode;
  late FocusNode _groupFocusNode;
  Timer? _longPressDelayTimer;
  Timer? _longPressRepeatTimer;
  int _stepDirection = 1;
  ZFormFieldState<double>? _latestField;

  double get _scaleFactor => math.pow(10, widget.decimalLength).toDouble();

  double _normalize(double raw) {
    final clamped = raw.clamp(widget.min, widget.max).toDouble();
    final scaled = (clamped * _scaleFactor).round();
    return scaled / _scaleFactor;
  }

  double _addScaled(double base, double delta) {
    final baseInt = (base * _scaleFactor).round();
    final deltaInt = (delta * _scaleFactor).round();
    return _normalize((baseInt + deltaInt) / _scaleFactor);
  }

  String _format(double value) {
    final normalized = _normalize(value);
    if (widget.decimalLength == 0) {
      return normalized.round().toString();
    }
    return normalized.toStringAsFixed(widget.decimalLength);
  }

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: _format(widget.value));
    _inputFocusNode = FocusNode()..addListener(_handleInputFocusChange);
    _groupFocusNode = FocusNode();
  }

  @override
  void didUpdateWidget(ZStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    final prevNormalized = _normalize(oldWidget.value);
    final nextNormalized = _normalize(widget.value);
    if (nextNormalized > prevNormalized) {
      _stepDirection = 1;
    } else if (nextNormalized < prevNormalized) {
      _stepDirection = -1;
    }
    if (oldWidget.value != widget.value ||
        oldWidget.decimalLength != widget.decimalLength ||
        oldWidget.min != widget.min ||
        oldWidget.max != widget.max) {
      if (!_inputFocusNode.hasFocus) {
        final formatted = _format(widget.value);
        if (_textController.text != formatted) {
          _textController.text = formatted;
        }
      }
    }
  }

  @override
  void deactivate() {
    _cancelLongPress();
    super.deactivate();
  }

  @override
  void dispose() {
    _cancelLongPress();
    _shakeController.dispose();
    _inputFocusNode
      ..removeListener(_handleInputFocusChange)
      ..dispose();
    _groupFocusNode.dispose();
    _textController.dispose();
    super.dispose();
  }

  void _handleInputFocusChange() {
    if (!_inputFocusNode.hasFocus) {
      _commitInput(_textController.text, null);
    }
  }

  void _cancelLongPress() {
    _longPressDelayTimer?.cancel();
    _longPressDelayTimer = null;
    _longPressRepeatTimer?.cancel();
    _longPressRepeatTimer = null;
  }

  void _startLongPress(bool Function() action) {
    if (!widget.longPress) return;
    _cancelLongPress();
    _longPressDelayTimer = Timer(const Duration(milliseconds: 450), () {
      _longPressRepeatTimer = Timer.periodic(
        const Duration(milliseconds: 110),
        (_) {
          if (!mounted || !action()) {
            _cancelLongPress();
          }
        },
      );
    });
  }

  bool _performStep({required bool isPlus}) {
    final field = _latestField;
    final effectiveDisabled = widget.disabled ||
        (field?.isDisabled ?? false) ||
        widget.onChanged == null;
    final effectiveReadOnly = field?.isReadOnly ?? false;
    final hardDisabled = effectiveDisabled ||
        effectiveReadOnly ||
        (isPlus ? widget.disablePlus : widget.disableMinus);
    if (hardDisabled) return false;

    final current = _normalize(widget.value);
    final atBoundary = isPlus ? current >= widget.max : current <= widget.min;
    if (atBoundary) {
      _shakeController.shake();
      ZHaptics.lightImpact(context);
      return false;
    }

    ZHaptics.selectionClick(context);
    _commitValue(
      _addScaled(current, isPlus ? widget.step : -widget.step),
      field,
    );
    return true;
  }

  void _commitValue(double next, ZFormFieldState<double>? field) {
    final normalized = _normalize(next);
    final formatted = _format(normalized);
    if (_textController.text != formatted && !_inputFocusNode.hasFocus) {
      _textController.text = formatted;
    }
    if (normalized != _normalize(widget.value)) {
      widget.onChanged?.call(normalized);
      field?.didChange(normalized);
    }
  }

  void _commitInput(String text, ZFormFieldState<double>? field) {
    final parsed = double.tryParse(text.trim());
    final resolved =
        parsed == null ? _normalize(widget.value) : _normalize(parsed);
    final formatted = _format(resolved);
    if (_textController.text != formatted) {
      _textController.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }
    if (resolved != _normalize(widget.value)) {
      widget.onChanged?.call(resolved);
      field?.didChange(resolved);
    }
  }

  Widget _buildStepperButton({
    required BuildContext context,
    required Key key,
    required IconData icon,
    required String semanticLabel,
    required bool isPlus,
    required bool enabled,
    required bool hardDisabled,
    required bool Function() onStep,
  }) {
    final t = context.zTokens.stepper;
    final isRound = widget.theme == ZStepperTheme.round;

    final Color bg;
    final Color fg;
    Border? border;
    if (isRound) {
      if (isPlus) {
        bg = enabled ? t.roundPlusBg : t.buttonDisabledBg;
        fg = enabled ? t.roundPlusIconColor : t.disabledIconColor;
      } else {
        bg = Colors.transparent;
        fg = enabled ? t.roundMinusIconColor : t.disabledIconColor;
        border = Border.all(
          color: enabled ? t.roundMinusBorderColor : t.borderColor,
          width: 1,
        );
      }
    } else {
      bg = enabled ? t.buttonBg : t.buttonDisabledBg;
      fg = enabled ? t.iconColor : t.disabledIconColor;
    }

    final visual = DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: isRound ? null : BorderRadius.circular(t.radius),
        shape: isRound ? BoxShape.circle : BoxShape.rectangle,
        border: border,
      ),
      child: SizedBox(
        width: t.visualButtonSize,
        height: t.visualButtonSize,
        child: Icon(icon, size: 16, color: fg),
      ),
    );

    final pressable = ZPressable(
      key: key,
      disabled: !enabled,
      onTap: enabled ? () => onStep() : null,
      minWidth: t.minTouchTarget,
      minHeight: t.minTouchTarget,
      borderRadius: BorderRadius.circular(isRound ? ZRadius.pill : t.radius),
      pressedColor:
          isRound ? null : t.buttonPressedBg.withValues(alpha: 0.4),
      pressedOpacity: 0.78,
      pressedScale: 0.92,
      semanticButton: false,
      child: Center(child: visual),
    );

    final interactiveButton = (!enabled && !hardDisabled)
        ? GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onStep(),
            child: pressable,
          )
        : pressable;

    return Listener(
      onPointerDown: enabled ? (_) => _startLongPress(onStep) : null,
      onPointerUp: (_) => _cancelLongPress(),
      onPointerCancel: (_) => _cancelLongPress(),
      child: Semantics(
        button: true,
        enabled: enabled,
        label: semanticLabel,
        child: interactiveButton,
      ),
    );
  }

  Widget _buildBody(BuildContext context, ZFormFieldState<double>? field) {
    _latestField = field;
    final t = context.zTokens.stepper;
    final l10n = context.zL10n;
    final effectiveDisabled = widget.disabled ||
        (field?.isDisabled ?? false) ||
        widget.onChanged == null;
    final effectiveReadOnly = field?.isReadOnly ?? false;
    final current = _normalize(widget.value);

    final hardDisableMinus =
        effectiveDisabled || effectiveReadOnly || widget.disableMinus;
    final hardDisablePlus =
        effectiveDisabled || effectiveReadOnly || widget.disablePlus;
    final canMinus = !hardDisableMinus && current > widget.min;
    final canPlus = !hardDisablePlus && current < widget.max;

    bool stepMinus() => _performStep(isPlus: false);
    bool stepPlus() => _performStep(isPlus: true);

    final inputDisabled =
        effectiveDisabled || effectiveReadOnly || widget.disableInput;

    final Widget valueWidget = Container(
      constraints: BoxConstraints(
        minWidth: t.minValueWidth,
        minHeight: t.visualButtonSize,
      ),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: ZSpacing.s1),
      decoration: widget.theme == ZStepperTheme.square
          ? BoxDecoration(
              color: effectiveDisabled ? t.buttonDisabledBg : t.valueBg,
              borderRadius: BorderRadius.circular(t.radius),
            )
          : null,
      child: inputDisabled
          ? ExcludeSemantics(
              child: ClipRect(
                child: AnimatedSwitcher(
                  duration: ZMotion.duration(context, (m) => m.fast),
                  switchInCurve: ZMotion.curve(context, (m) => m.enter),
                  switchOutCurve: ZMotion.curve(context, (m) => m.exit),
                  transitionBuilder: (child, animation) {
                    final formatted = _format(current);
                    final isIncoming = child.key == ValueKey<String>(formatted);
                    if (!ZMotion.shouldAnimateSpatial(context)) {
                      return FadeTransition(opacity: animation, child: child);
                    }
                    final beginOffset = isIncoming
                        ? Offset(0, 0.5 * _stepDirection)
                        : Offset(0, -0.5 * _stepDirection);
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: animation.drive(
                          Tween<Offset>(begin: beginOffset, end: Offset.zero),
                        ),
                        child: child,
                      ),
                    );
                  },
                  child: Text(
                    _format(current),
                    key: ValueKey<String>(_format(current)),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                    style: ZTextStyles.body.copyWith(
                      color: effectiveDisabled
                          ? t.disabledTextColor
                          : t.valueTextColor,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            )
          : IntrinsicWidth(
              child: TextField(
                key: ZStepper.inputKey,
                controller: _textController,
                focusNode: _inputFocusNode,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.numberWithOptions(
                  decimal: widget.decimalLength > 0,
                  signed: widget.min < 0,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(
                    RegExp(widget.decimalLength > 0 ? r'[-0-9.]' : r'[-0-9]'),
                  ),
                ],
                textInputAction: TextInputAction.done,
                style: ZTextStyles.body.copyWith(
                  color: t.valueTextColor,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
                decoration: const InputDecoration(
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: ZSpacing.s1,
                    vertical: ZSpacing.s1,
                  ),
                  border: InputBorder.none,
                ),
                onSubmitted: (text) => _commitInput(text, field),
                onTapOutside: (_) {
                  if (_inputFocusNode.hasFocus) {
                    _inputFocusNode.unfocus();
                  }
                },
              ),
            ),
    );

    final stepperRow = CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.arrowUp): stepPlus,
        const SingleActivator(LogicalKeyboardKey.arrowRight): stepPlus,
        const SingleActivator(LogicalKeyboardKey.arrowDown): stepMinus,
        const SingleActivator(LogicalKeyboardKey.arrowLeft): stepMinus,
      },
      child: Focus(
        focusNode: _groupFocusNode,
        canRequestFocus: !effectiveDisabled,
        child: Semantics(
          key: ZStepper.semanticsKey,
          container: true,
          explicitChildNodes: true,
          label: widget.semanticLabel ?? l10n.stepperSemanticLabel,
          value: _format(current),
          increasedValue:
              canPlus ? _format(_addScaled(current, widget.step)) : null,
          decreasedValue:
              canMinus ? _format(_addScaled(current, -widget.step)) : null,
          onIncrease: canPlus ? stepPlus : null,
          onDecrease: canMinus ? stepMinus : null,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (widget.showMinus)
                _buildStepperButton(
                  context: context,
                  key: ZStepper.minusButtonKey,
                  icon: Icons.remove_rounded,
                  semanticLabel: l10n.stepperDecrease,
                  isPlus: false,
                  enabled: canMinus,
                  hardDisabled: hardDisableMinus,
                  onStep: stepMinus,
                ),
              Flexible(
                child: ZMicroShake(
                  controller: _shakeController,
                  child: valueWidget,
                ),
              ),
              if (widget.showPlus)
                _buildStepperButton(
                  context: context,
                  key: ZStepper.plusButtonKey,
                  icon: Icons.add_rounded,
                  semanticLabel: l10n.stepperIncrease,
                  isPlus: true,
                  enabled: canPlus,
                  hardDisabled: hardDisablePlus,
                  onStep: stepPlus,
                ),
            ],
          ),
        ),
      ),
    );

    if (field == null || !field.hasError || field.errorText == null) {
      return stepperRow;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        stepperRow,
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
    if (!attachForm) {
      return _buildBody(context, null);
    }

    return ZFormField<double>(
      name: widget.name,
      initialValue: _normalize(widget.value),
      controlledValue: _normalize(widget.value),
      syncControlledValue: true,
      validator: widget.validator,
      onSaved: widget.onSaved,
      autovalidateMode: widget.autovalidateMode,
      enabled: !widget.disabled,
      builder: (field) => _buildBody(context, field),
    );
  }
}
