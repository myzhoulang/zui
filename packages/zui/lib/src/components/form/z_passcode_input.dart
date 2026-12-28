import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/l10n/z_locale_controller.dart';
import '../../core/theme/theme.dart';
import 'z_form.dart';

/// 跨端密码 / 验证码分格输入框：
/// - `useSystemKeyboard: true`（默认）：挂载透明 `TextField`，支持系统输入法、粘贴与短信自动填充
/// - `useSystemKeyboard: false`：不挂载任何 `TextField`（绝不弹系统键盘），专供搭配 `ZNumberKeyboard` 使用
/// - `obscureText: true` 时在无障碍 [Semantics] 节点中仅播报长度进度，绝不暴露明文密码
/// - 无缝接入 [ZForm] / [ZFormField] / [ZFormScope]
/// 仅引用组件层 tokens（`context.zTokens.passcodeInput`）。
class ZPasscodeInput extends StatefulWidget {
  const ZPasscodeInput({
    super.key,
    this.length = 6,
    this.value,
    this.controller,
    this.initialValue,
    this.focusNode,
    this.autofocus = false,
    this.obscureText = true,
    this.separated = true,
    this.useSystemKeyboard = true,
    this.disabled = false,
    this.readOnly = false,
    this.errorText,
    this.helperText,
    this.semanticLabel,
    this.name,
    this.validator,
    this.onSaved,
    this.autovalidateMode,
    this.onChanged,
    this.onCompleted,
    this.onTap,
  }) : assert(length >= 1 && length <= 12);

  final int length;
  final String? value;
  final TextEditingController? controller;
  final String? initialValue;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool obscureText;
  final bool separated;
  final bool useSystemKeyboard;
  final bool disabled;
  final bool readOnly;
  final String? errorText;
  final String? helperText;
  final String? semanticLabel;
  final String? name;
  final FormFieldValidator<String>? validator;
  final FormFieldSetter<String>? onSaved;
  final AutovalidateMode? autovalidateMode;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onCompleted;
  final VoidCallback? onTap;

  static Key cellKey(int index) => ValueKey<String>('z_passcode_cell_$index');
  static const Key textFieldKey = ValueKey<String>('z_passcode_text_field');

  @override
  State<ZPasscodeInput> createState() => _ZPasscodeInputState();
}

class _ZPasscodeInputState extends State<ZPasscodeInput>
    with SingleTickerProviderStateMixin {
  static final Animatable<double> _shakeTween = TweenSequence<double>([
    TweenSequenceItem(tween: Tween<double>(begin: 0.0, end: -6.0), weight: 15),
    TweenSequenceItem(tween: Tween<double>(begin: -6.0, end: 6.0), weight: 25),
    TweenSequenceItem(tween: Tween<double>(begin: 6.0, end: -4.0), weight: 25),
    TweenSequenceItem(tween: Tween<double>(begin: -4.0, end: 4.0), weight: 20),
    TweenSequenceItem(tween: Tween<double>(begin: 4.0, end: 0.0), weight: 15),
  ]);

  final GlobalKey<ZFormFieldState<String>> _formFieldKey =
      GlobalKey<ZFormFieldState<String>>();
  TextEditingController? _ownedController;
  FocusNode? _ownedFocusNode;
  AnimationController? _shakeController;
  bool _isFocused = false;
  bool _isResetting = false;
  String? _lastCompletedValue;
  String? _lastErrorText;

  bool get _needsFormField =>
      widget.name != null || widget.validator != null || widget.onSaved != null;

  bool get _hasController =>
      widget.controller != null || widget.useSystemKeyboard;

  TextEditingController? get _effectiveController {
    if (!_hasController) return null;
    if (widget.controller != null) return widget.controller;
    _ownedController ??=
        TextEditingController(text: widget.initialValue ?? widget.value ?? '');
    return _ownedController;
  }

  FocusNode get _effectiveFocusNode {
    if (widget.focusNode != null) return widget.focusNode!;
    _ownedFocusNode ??= FocusNode();
    return _ownedFocusNode!;
  }

  String get _currentText {
    final ctrl = _effectiveController;
    final raw = ctrl != null ? ctrl.text : (widget.value ?? '');
    final chars = raw.characters;
    if (chars.length > widget.length) {
      return chars.take(widget.length).toString();
    }
    return raw;
  }

  @override
  void initState() {
    super.initState();
    _effectiveController?.addListener(_handleControllerChanged);
    _effectiveFocusNode.addListener(_handleFocusChanged);
    _isFocused = _effectiveFocusNode.hasFocus;
  }

  @override
  void didUpdateWidget(ZPasscodeInput oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.controller != oldWidget.controller) {
      oldWidget.controller?.removeListener(_handleControllerChanged);
      if (widget.controller != null) {
        _ownedController?.removeListener(_handleControllerChanged);
        _ownedController?.dispose();
        _ownedController = null;
        widget.controller!.addListener(_handleControllerChanged);
      } else if (widget.useSystemKeyboard) {
        _ownedController ??= TextEditingController(
          text: widget.initialValue ?? widget.value ?? '',
        );
        _ownedController!.addListener(_handleControllerChanged);
      }
    } else if (widget.useSystemKeyboard &&
        widget.controller == null &&
        _ownedController == null) {
      _ownedController = TextEditingController(
        text: widget.initialValue ?? widget.value ?? '',
      );
      _ownedController!.addListener(_handleControllerChanged);
    } else if (!widget.useSystemKeyboard &&
        widget.controller == null &&
        _ownedController != null) {
      _ownedController!.removeListener(_handleControllerChanged);
      _ownedController!.dispose();
      _ownedController = null;
    }

    if (widget.focusNode != oldWidget.focusNode) {
      oldWidget.focusNode?.removeListener(_handleFocusChanged);
      if (widget.focusNode != null) {
        _ownedFocusNode?.removeListener(_handleFocusChanged);
        _ownedFocusNode?.dispose();
        _ownedFocusNode = null;
      }
      _effectiveFocusNode.addListener(_handleFocusChanged);
      _isFocused = _effectiveFocusNode.hasFocus;
    }

    if (!_hasController && widget.value != oldWidget.value) {
      final text = _currentText;
      if (text.characters.length == widget.length &&
          _lastCompletedValue != text) {
        _lastCompletedValue = text;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            widget.onCompleted?.call(text);
          }
        });
      } else if (text.characters.length < widget.length) {
        _lastCompletedValue = null;
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ZMotion.isReduced(context) &&
        _shakeController != null &&
        _shakeController!.isAnimating) {
      _shakeController!
        ..stop()
        ..value = 0.0;
    }
  }

  @override
  void dispose() {
    _shakeController?.dispose();
    widget.controller?.removeListener(_handleControllerChanged);
    _ownedController?.removeListener(_handleControllerChanged);
    _ownedController?.dispose();
    widget.focusNode?.removeListener(_handleFocusChanged);
    _ownedFocusNode?.removeListener(_handleFocusChanged);
    _ownedFocusNode?.dispose();
    super.dispose();
  }

  void _triggerShake() {
    if (!mounted || !ZMotion.shouldAnimateSpatial(context)) return;
    final duration = ZMotion.duration(context, (m) => m.normal);
    final created = _shakeController == null;
    final controller = _shakeController ??= AnimationController(
      vsync: this,
      duration: duration,
    );
    controller
      ..duration = duration
      ..forward(from: 0.0);
    if (created) {
      setState(() {});
    }
  }

  void _handleFocusChanged() {
    final next = _effectiveFocusNode.hasFocus;
    if (_isFocused != next && mounted) {
      setState(() => _isFocused = next);
    }
  }

  void _handleControllerChanged() {
    final ctrl = _effectiveController;
    if (ctrl == null) return;
    final text = _currentText;
    if (!_isResetting) {
      final fieldState = _formFieldKey.currentState;
      if (fieldState != null && fieldState.value != text) {
        fieldState.didChange(text);
      }
      if (text.characters.length == widget.length &&
          _lastCompletedValue != text) {
        _lastCompletedValue = text;
        widget.onCompleted?.call(text);
      } else if (text.characters.length < widget.length) {
        _lastCompletedValue = null;
      }
    }
    if (mounted) {
      setState(() {});
    }
  }

  void _handleFormReset() {
    final ctrl = _effectiveController;
    if (ctrl == null) {
      _lastCompletedValue = null;
      return;
    }
    _isResetting = true;
    try {
      ctrl.text = widget.initialValue ?? widget.value ?? '';
      _lastCompletedValue = null;
    } finally {
      _isResetting = false;
    }
  }

  void _handleTap({required bool disabled}) {
    if (disabled) return;
    _effectiveFocusNode.requestFocus();
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final scope = ZFormScope.maybeOf(context);
    if (!_needsFormField) {
      return _buildContent(context, scope: scope);
    }

    final initialFieldValue = _hasController
        ? _currentText
        : (widget.value ?? widget.initialValue ?? '');

    return ZFormField<String>(
      key: _formFieldKey,
      name: widget.name,
      initialValue: initialFieldValue,
      syncControlledValue: !_hasController,
      controlledValue: _hasController ? null : _currentText,
      validator: widget.validator,
      onSaved: widget.onSaved,
      autovalidateMode: widget.autovalidateMode ?? scope?.autovalidateMode,
      enabled: !widget.disabled,
      onReset: _handleFormReset,
      builder: (field) => _buildContent(
        context,
        scope: scope,
        fieldError: field.errorText,
      ),
    );
  }

  Widget _buildContent(
    BuildContext context, {
    required ZFormScope? scope,
    String? fieldError,
  }) {
    final t = context.zTokens.passcodeInput;
    final l10n = context.zL10n;
    final effectiveDisabled = widget.disabled || (scope?.disabled ?? false);
    final effectiveReadOnly = widget.readOnly || (scope?.readOnly ?? false);
    final effectiveError = widget.errorText ?? fieldError;
    final hasError = effectiveError != null && effectiveError.isNotEmpty;
    if (effectiveError != _lastErrorText) {
      _lastErrorText = effectiveError;
      if (hasError && ZMotion.shouldAnimateSpatial(context)) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _triggerShake());
      }
    }
    final hasHelper =
        !hasError && widget.helperText != null && widget.helperText!.isNotEmpty;

    final text = _currentText;
    final chars = text.characters.toList();
    final activeIndex = chars.length < widget.length ? chars.length : -1;
    final showActiveFocus =
        _isFocused && !effectiveDisabled && !effectiveReadOnly;
    final semanticLabel = widget.semanticLabel ?? l10n.passcodeSemanticLabel;
    final semanticValue =
        widget.obscureText ? '${chars.length}/${widget.length}' : text;

    final rawCellsWidget = widget.separated
        ? _buildSeparatedCells(
            context: context,
            t: t,
            chars: chars,
            activeIndex: activeIndex,
            showActiveFocus: showActiveFocus,
            disabled: effectiveDisabled,
            hasError: hasError,
          )
        : _buildJoinedCells(
            context: context,
            t: t,
            chars: chars,
            activeIndex: activeIndex,
            showActiveFocus: showActiveFocus,
            disabled: effectiveDisabled,
            hasError: hasError,
          );

    final shakeController = _shakeController;
    final cellsWidget = (shakeController != null &&
            ZMotion.shouldAnimateSpatial(context))
        ? AnimatedBuilder(
            animation: shakeController,
            child: rawCellsWidget,
            builder: (context, child) => Transform.translate(
              offset: Offset(_shakeTween.transform(shakeController.value), 0),
              child: child,
            ),
          )
        : rawCellsWidget;

    final Widget interactiveCells = widget.useSystemKeyboard
        ? Stack(
            children: [
              cellsWidget,
              Positioned.fill(
                child: Opacity(
                  opacity: 0,
                  child: TextField(
                    key: ZPasscodeInput.textFieldKey,
                    controller: _effectiveController,
                    focusNode: _effectiveFocusNode,
                    autofocus: widget.autofocus,
                    enabled: !effectiveDisabled,
                    readOnly: effectiveReadOnly,
                    keyboardType: TextInputType.number,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(widget.length),
                    ],
                    obscureText: widget.obscureText,
                    showCursor: false,
                    enableInteractiveSelection: false,
                    onChanged: (v) {
                      widget.onChanged?.call(v);
                    },
                    onTap: () => widget.onTap?.call(),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
              ),
            ],
          )
        : Focus(
            focusNode: _effectiveFocusNode,
            autofocus: widget.autofocus,
            canRequestFocus: !effectiveDisabled,
            child: MouseRegion(
              cursor: effectiveDisabled
                  ? SystemMouseCursors.forbidden
                  : SystemMouseCursors.click,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _handleTap(disabled: effectiveDisabled),
                child: cellsWidget,
              ),
            ),
          );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          container: true,
          label: semanticLabel,
          value: semanticValue,
          enabled: !effectiveDisabled,
          excludeSemantics: true,
          child: interactiveCells,
        ),
        if (hasError) ...[
          const SizedBox(height: ZSpacing.s2),
          Semantics(
            liveRegion: true,
            child: Text(
              effectiveError,
              textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
              style: ZTextStyles.caption.copyWith(color: t.errorColor),
            ),
          ),
        ] else if (hasHelper) ...[
          const SizedBox(height: ZSpacing.s2),
          Text(
            widget.helperText!,
            textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
            style: ZTextStyles.caption.copyWith(color: t.helperColor),
          ),
        ],
      ],
    );
  }

  Widget _buildSeparatedCells({
    required BuildContext context,
    required ZPasscodeInputTokens t,
    required List<String> chars,
    required int activeIndex,
    required bool showActiveFocus,
    required bool disabled,
    required bool hasError,
  }) {
    return Row(
      children: [
        for (var i = 0; i < widget.length; i++) ...[
          if (i > 0) SizedBox(width: t.cellGap),
          Expanded(
            child: _buildCellDecoration(
              context: context,
              t: t,
              index: i,
              char: i < chars.length ? chars[i] : null,
              isActive: showActiveFocus && i == activeIndex,
              disabled: disabled,
              hasError: hasError,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildJoinedCells({
    required BuildContext context,
    required ZPasscodeInputTokens t,
    required List<String> chars,
    required int activeIndex,
    required bool showActiveFocus,
    required bool disabled,
    required bool hasError,
  }) {
    final borderColor = hasError
        ? t.errorBorderColor
        : (showActiveFocus ? t.focusedBorderColor : t.borderColor);
    final borderWidth =
        (hasError || showActiveFocus) ? t.focusedBorderWidth : t.borderWidth;

    return AnimatedContainer(
      duration: ZMotion.duration(context, (m) => m.fast),
      curve: ZMotion.curve(context, (m) => m.effects),
      decoration: BoxDecoration(
        color: disabled ? t.disabledBg : t.cellBg,
        borderRadius: BorderRadius.circular(t.cellRadius),
        border: Border.all(color: borderColor, width: borderWidth),
        boxShadow: showActiveFocus
            ? [
                BoxShadow(
                  color: t.focusRingColor,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < widget.length; i++) ...[
              if (i > 0)
                SizedBox(
                  width: t.borderWidth,
                  child: ColoredBox(color: t.borderColor),
                ),
              Expanded(
                child: _buildCellBody(
                  context: context,
                  t: t,
                  index: i,
                  char: i < chars.length ? chars[i] : null,
                  isActive: showActiveFocus && i == activeIndex,
                  disabled: disabled,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCellDecoration({
    required BuildContext context,
    required ZPasscodeInputTokens t,
    required int index,
    required String? char,
    required bool isActive,
    required bool disabled,
    required bool hasError,
  }) {
    final borderColor = hasError
        ? t.errorBorderColor
        : (isActive ? t.focusedBorderColor : t.borderColor);
    final borderWidth =
        (hasError || isActive) ? t.focusedBorderWidth : t.borderWidth;

    return AnimatedContainer(
      duration: ZMotion.duration(context, (m) => m.fast),
      curve: ZMotion.curve(context, (m) => m.effects),
      decoration: BoxDecoration(
        color: disabled ? t.disabledBg : t.cellBg,
        borderRadius: BorderRadius.circular(t.cellRadius),
        border: Border.all(color: borderColor, width: borderWidth),
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: t.focusRingColor,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: _buildCellBody(
        context: context,
        t: t,
        index: index,
        char: char,
        isActive: isActive,
        disabled: disabled,
      ),
    );
  }

  Widget _buildCellBody({
    required BuildContext context,
    required ZPasscodeInputTokens t,
    required int index,
    required String? char,
    required bool isActive,
    required bool disabled,
  }) {
    Widget? inner;
    final String stateKey;
    if (char != null) {
      if (widget.obscureText) {
        stateKey = 'dot';
        inner = DecoratedBox(
          decoration: BoxDecoration(
            color: disabled ? t.disabledTextColor : t.dotColor,
            shape: BoxShape.circle,
          ),
          child: SizedBox(width: t.dotSize, height: t.dotSize),
        );
      } else {
        stateKey = 'char:$char';
        inner = Text(
          char,
          maxLines: 1,
          textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
          style: ZTextStyles.pageTitle.copyWith(
            color: disabled ? t.disabledTextColor : t.textColor,
            fontWeight: FontWeight.w600,
          ),
        );
      }
    } else if (isActive) {
      stateKey = 'cursor';
      inner = ColoredBox(
        color: t.cursorColor,
        child: SizedBox(width: t.cursorWidth, height: t.cursorHeight),
      );
    } else {
      stateKey = 'empty';
    }

    return ConstrainedBox(
      key: ZPasscodeInput.cellKey(index),
      constraints: BoxConstraints(minHeight: t.cellMinHeight),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: ZSpacing.s1),
          child: AnimatedSwitcher(
            duration: ZMotion.duration(context, (m) => m.fast),
            switchInCurve: ZMotion.curve(context, (m) => m.enter),
            switchOutCurve: ZMotion.curve(context, (m) => m.exit),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: ZMotion.shouldAnimateSpatial(context)
                  ? ScaleTransition(
                      scale:
                          animation.drive(Tween<double>(begin: 0.6, end: 1.0)),
                      child: child,
                    )
                  : child,
            ),
            child: KeyedSubtree(
              key: ValueKey<String>(stateKey),
              child: inner ?? const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
  }
}
