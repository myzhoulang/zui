import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/l10n/z_locale_controller.dart';
import '../../core/theme/theme.dart';
import '../../internal/z_pressable.dart';
import 'z_form.dart';

/// 输入框表面样式变体。
enum ZInputVariant { outlined, filled, underline }

/// 独立单行输入框原语（从 `ZFormRow` 解耦）：直连冻结 [ZTokens]，
/// 切换清除按钮时不引起高度抖动，且不绑定表单行标签结构。
class ZInput extends StatefulWidget {
  const ZInput({
    super.key,
    this.controller,
    this.initialValue,
    this.focusNode,
    this.placeholder,
    this.prefix,
    this.suffix,
    this.variant = ZInputVariant.outlined,
    this.clearable = false,
    this.obscureText = false,
    this.showPasswordToggle = false,
    this.disabled = false,
    this.readOnly = false,
    this.errorText,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.maxLength,
    this.autofillHints,
    this.textCapitalization = TextCapitalization.none,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.onTapOutside,
    this.onEditingComplete,
    this.onChanged,
    this.onSubmitted,
    this.onClear,
  });

  final TextEditingController? controller;
  final String? initialValue;
  final FocusNode? focusNode;
  final String? placeholder;
  final Widget? prefix;
  final Widget? suffix;
  final ZInputVariant variant;
  final bool clearable;
  final bool obscureText;
  final bool showPasswordToggle;
  final bool disabled;
  final bool readOnly;
  final String? errorText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;
  final Iterable<String>? autofillHints;
  final TextCapitalization textCapitalization;
  final bool autocorrect;
  final bool enableSuggestions;
  final TapRegionCallback? onTapOutside;
  final VoidCallback? onEditingComplete;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onClear;

  static const Key clearButtonKey = ValueKey<String>('z_input_clear_btn');
  static const Key passwordToggleKey =
      ValueKey<String>('z_input_password_toggle_btn');

  @override
  State<ZInput> createState() => _ZInputState();
}

class _ZInputState extends State<ZInput> {
  TextEditingController? _ownedController;
  FocusNode? _ownedFocusNode;
  bool _focused = false;
  late bool _obscured;

  TextEditingController get _effectiveController =>
      widget.controller ??
      (_ownedController ??=
          TextEditingController(text: widget.initialValue ?? ''));

  FocusNode get _effectiveFocusNode =>
      widget.focusNode ?? (_ownedFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _obscured = widget.obscureText;
    _effectiveController.addListener(_handleTextChanged);
    _effectiveFocusNode.addListener(_handleFocusChanged);
    _focused = _effectiveFocusNode.hasFocus;
  }

  @override
  void didUpdateWidget(ZInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.obscureText != widget.obscureText ||
        (oldWidget.showPasswordToggle != widget.showPasswordToggle &&
            !widget.showPasswordToggle)) {
      _obscured = widget.obscureText;
    }
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _ownedController)
          ?.removeListener(_handleTextChanged);
      if (widget.controller != null && _ownedController != null) {
        _ownedController!.dispose();
        _ownedController = null;
      }
      _effectiveController.addListener(_handleTextChanged);
    }
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownedFocusNode)
          ?.removeListener(_handleFocusChanged);
      if (widget.focusNode != null && _ownedFocusNode != null) {
        _ownedFocusNode!.dispose();
        _ownedFocusNode = null;
      }
      _effectiveFocusNode.addListener(_handleFocusChanged);
      _focused = _effectiveFocusNode.hasFocus;
    }
  }

  @override
  void dispose() {
    _effectiveController.removeListener(_handleTextChanged);
    _effectiveFocusNode.removeListener(_handleFocusChanged);
    _ownedController?.dispose();
    _ownedFocusNode?.dispose();
    super.dispose();
  }

  void _handleTextChanged() {
    if (mounted) setState(() {});
  }

  void _handleFocusChanged() {
    if (mounted && _focused != _effectiveFocusNode.hasFocus) {
      setState(() => _focused = _effectiveFocusNode.hasFocus);
    }
  }

  void _handleClear() {
    _effectiveController.clear();
    widget.onChanged?.call('');
    widget.onClear?.call();
  }

  void _handleTogglePasswordVisibility() {
    setState(() => _obscured = !_obscured);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final l10n = context.zL10n;
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;
    final showClear = widget.clearable &&
        !widget.disabled &&
        !widget.readOnly &&
        _effectiveController.text.isNotEmpty;
    final hasPasswordToggle = widget.obscureText && widget.showPasswordToggle;
    final effectiveObscureText =
        hasPasswordToggle ? _obscured : widget.obscureText;
    final hasTrailingButton = widget.clearable || hasPasswordToggle;

    final borderColor = hasError
        ? t.danger
        : (_focused && !widget.disabled ? t.primary : t.border);

    final bgColor = widget.disabled
        ? t.disabledBg
        : (widget.variant == ZInputVariant.filled ? t.bgPage : t.surface);

    final decoration = switch (widget.variant) {
      ZInputVariant.outlined => BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(ZRadius.md),
          border: Border.all(
            color: borderColor,
            width: _focused || hasError ? 1.5 : 1,
          ),
        ),
      ZInputVariant.filled => BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(ZRadius.md),
          border: (_focused || hasError)
              ? Border.all(color: borderColor, width: 1.5)
              : null,
        ),
      ZInputVariant.underline => BoxDecoration(
          color: Colors.transparent,
          border: Border(
            bottom: BorderSide(
              color: borderColor,
              width: _focused || hasError ? 1.5 : 1,
            ),
          ),
        ),
    };

    final horizontalPad =
        widget.variant == ZInputVariant.underline ? 0.0 : ZSpacing.s3;

    final field = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: DecoratedBox(
        decoration: decoration,
        child: Padding(
          padding: EdgeInsets.only(
            left: horizontalPad,
            right: hasTrailingButton ? 0 : horizontalPad,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (widget.prefix != null) ...[
                widget.prefix!,
                const SizedBox(width: ZSpacing.s2),
              ],
              Expanded(
                child: TextField(
                  controller: _effectiveController,
                  focusNode: _effectiveFocusNode,
                  enabled: !widget.disabled,
                  readOnly: widget.readOnly,
                  obscureText: effectiveObscureText,
                  keyboardType: widget.keyboardType,
                  textInputAction: widget.textInputAction,
                  inputFormatters: widget.inputFormatters,
                  maxLength: widget.maxLength,
                  autofillHints: widget.autofillHints,
                  textCapitalization: widget.textCapitalization,
                  autocorrect: widget.autocorrect,
                  enableSuggestions: widget.enableSuggestions,
                  onTapOutside: widget.onTapOutside,
                  onEditingComplete: widget.onEditingComplete,
                  onChanged: widget.onChanged,
                  onSubmitted: widget.onSubmitted,
                  style: ZTextStyles.body.copyWith(
                    color: widget.disabled ? t.disabledText : t.textPrimary,
                  ),
                  cursorColor: t.primary,
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    counterText: '',
                    hintText: widget.placeholder,
                    hintStyle: ZTextStyles.body.copyWith(
                      color: t.textPlaceholder,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: ZSpacing.s2,
                    ),
                  ),
                ),
              ),
              if (widget.clearable)
                SizedBox(
                  width: 44,
                  height: 44,
                  child: showClear
                      ? Semantics(
                          button: true,
                          label: l10n.actionClear,
                          child: ZPressable(
                            key: ZInput.clearButtonKey,
                            onTap: _handleClear,
                            minWidth: 44,
                            minHeight: 44,
                            semanticButton: false,
                            child: Center(
                              child: Icon(
                                Icons.cancel_rounded,
                                size: 18,
                                color: t.textTertiary,
                              ),
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              if (hasPasswordToggle)
                SizedBox(
                  width: 44,
                  height: 44,
                  child: Semantics(
                    button: true,
                    label: _obscured
                        ? l10n.inputShowPassword
                        : l10n.inputHidePassword,
                    child: ZPressable(
                      key: ZInput.passwordToggleKey,
                      onTap: widget.disabled
                          ? null
                          : _handleTogglePasswordVisibility,
                      minWidth: 44,
                      minHeight: 44,
                      semanticButton: false,
                      child: Center(
                        child: Icon(
                          _obscured
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          size: 18,
                          color:
                              widget.disabled ? t.disabledText : t.textTertiary,
                        ),
                      ),
                    ),
                  ),
                ),
              if (widget.suffix != null) ...[
                if (!hasTrailingButton) const SizedBox(width: ZSpacing.s2),
                Padding(
                  padding: EdgeInsets.only(
                    right: hasTrailingButton ? horizontalPad : 0,
                  ),
                  child: widget.suffix!,
                ),
              ],
            ],
          ),
        ),
      ),
    );

    if (!hasError) return field;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        field,
        const SizedBox(height: ZSpacing.s1),
        Text(
          widget.errorText!,
          textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
          style: ZTextStyles.caption.copyWith(color: t.danger),
        ),
      ],
    );
  }
}

/// 独立多行文本域原语（从 `ZFormRow` 解耦）：直连冻结 [ZTokens]，内置字数统计与错误态。
class ZTextArea extends StatefulWidget {
  const ZTextArea({
    super.key,
    this.controller,
    this.initialValue,
    this.focusNode,
    this.placeholder,
    this.minLines = 3,
    this.maxLines = 6,
    this.maxLength,
    this.showWordLimit = true,
    this.variant = ZInputVariant.outlined,
    this.disabled = false,
    this.readOnly = false,
    this.errorText,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.autofillHints,
    this.textCapitalization = TextCapitalization.none,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.onTapOutside,
    this.onEditingComplete,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController? controller;
  final String? initialValue;
  final FocusNode? focusNode;
  final String? placeholder;
  final int minLines;
  final int maxLines;
  final int? maxLength;
  final bool showWordLimit;
  final ZInputVariant variant;
  final bool disabled;
  final bool readOnly;
  final String? errorText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;
  final TextCapitalization textCapitalization;
  final bool autocorrect;
  final bool enableSuggestions;
  final TapRegionCallback? onTapOutside;
  final VoidCallback? onEditingComplete;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<ZTextArea> createState() => _ZTextAreaState();
}

class _ZTextAreaState extends State<ZTextArea> {
  TextEditingController? _ownedController;
  FocusNode? _ownedFocusNode;
  bool _focused = false;

  TextEditingController get _effectiveController =>
      widget.controller ??
      (_ownedController ??=
          TextEditingController(text: widget.initialValue ?? ''));

  FocusNode get _effectiveFocusNode =>
      widget.focusNode ?? (_ownedFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _effectiveController.addListener(_handleTextChanged);
    _effectiveFocusNode.addListener(_handleFocusChanged);
    _focused = _effectiveFocusNode.hasFocus;
  }

  @override
  void didUpdateWidget(ZTextArea oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _ownedController)
          ?.removeListener(_handleTextChanged);
      if (widget.controller != null && _ownedController != null) {
        _ownedController!.dispose();
        _ownedController = null;
      }
      _effectiveController.addListener(_handleTextChanged);
    }
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownedFocusNode)
          ?.removeListener(_handleFocusChanged);
      if (widget.focusNode != null && _ownedFocusNode != null) {
        _ownedFocusNode!.dispose();
        _ownedFocusNode = null;
      }
      _effectiveFocusNode.addListener(_handleFocusChanged);
      _focused = _effectiveFocusNode.hasFocus;
    }
  }

  @override
  void dispose() {
    _effectiveController.removeListener(_handleTextChanged);
    _effectiveFocusNode.removeListener(_handleFocusChanged);
    _ownedController?.dispose();
    _ownedFocusNode?.dispose();
    super.dispose();
  }

  void _handleTextChanged() {
    if (mounted) setState(() {});
  }

  void _handleFocusChanged() {
    if (mounted && _focused != _effectiveFocusNode.hasFocus) {
      setState(() => _focused = _effectiveFocusNode.hasFocus);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;
    final borderColor = hasError
        ? t.danger
        : (_focused && !widget.disabled ? t.primary : t.border);
    final bgColor = widget.disabled
        ? t.disabledBg
        : (widget.variant == ZInputVariant.filled ? t.bgPage : t.surface);

    final decoration = switch (widget.variant) {
      ZInputVariant.outlined => BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(ZRadius.md),
          border: Border.all(
            color: borderColor,
            width: _focused || hasError ? 1.5 : 1,
          ),
        ),
      ZInputVariant.filled => BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(ZRadius.md),
          border: (_focused || hasError)
              ? Border.all(color: borderColor, width: 1.5)
              : null,
        ),
      ZInputVariant.underline => BoxDecoration(
          color: Colors.transparent,
          border: Border(
            bottom: BorderSide(
              color: borderColor,
              width: _focused || hasError ? 1.5 : 1,
            ),
          ),
        ),
    };

    final showCounter = widget.showWordLimit && widget.maxLength != null;
    final count = _effectiveController.text.characters.length;
    final atLimit = widget.maxLength != null && count >= widget.maxLength!;

    final area = DecoratedBox(
      decoration: decoration,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal:
              widget.variant == ZInputVariant.underline ? 0 : ZSpacing.s3,
          vertical: ZSpacing.s2,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _effectiveController,
              focusNode: _effectiveFocusNode,
              enabled: !widget.disabled,
              readOnly: widget.readOnly,
              minLines: widget.minLines,
              maxLines: widget.maxLines,
              maxLength: widget.maxLength,
              keyboardType: widget.keyboardType,
              textInputAction: widget.textInputAction,
              inputFormatters: widget.inputFormatters,
              autofillHints: widget.autofillHints,
              textCapitalization: widget.textCapitalization,
              autocorrect: widget.autocorrect,
              enableSuggestions: widget.enableSuggestions,
              onTapOutside: widget.onTapOutside,
              onEditingComplete: widget.onEditingComplete,
              onChanged: widget.onChanged,
              onSubmitted: widget.onSubmitted,
              style: ZTextStyles.body.copyWith(
                color: widget.disabled ? t.disabledText : t.textPrimary,
              ),
              cursorColor: t.primary,
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                counterText: '',
                hintText: widget.placeholder,
                hintStyle: ZTextStyles.body.copyWith(
                  color: t.textPlaceholder,
                ),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            if (showCounter) ...[
              const SizedBox(height: ZSpacing.s1),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '$count/${widget.maxLength}',
                  textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                  style: ZTextStyles.caption.copyWith(
                    color: atLimit ? t.danger : t.textTertiary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );

    if (!hasError) return area;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        area,
        const SizedBox(height: ZSpacing.s1),
        Text(
          widget.errorText!,
          textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
          style: ZTextStyles.caption.copyWith(color: t.danger),
        ),
      ],
    );
  }
}

/// 接入 [ZFormField] 与 [ZFormScope] 的单行表单输入框。
class ZInputFormField extends StatefulWidget {
  const ZInputFormField({
    super.key,
    this.name,
    this.validator,
    this.onSaved,
    this.autovalidateMode,
    this.restorationId,
    this.controller,
    this.initialValue,
    this.focusNode,
    this.placeholder,
    this.prefix,
    this.suffix,
    this.variant = ZInputVariant.outlined,
    this.clearable = false,
    this.obscureText = false,
    this.showPasswordToggle = false,
    this.disabled = false,
    this.readOnly = false,
    this.errorText,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.maxLength,
    this.autofillHints,
    this.textCapitalization = TextCapitalization.none,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.onTapOutside,
    this.onEditingComplete,
    this.onChanged,
    this.onSubmitted,
    this.onClear,
  });

  final String? name;
  final FormFieldValidator<String>? validator;
  final FormFieldSetter<String>? onSaved;
  final AutovalidateMode? autovalidateMode;
  final String? restorationId;
  final TextEditingController? controller;
  final String? initialValue;
  final FocusNode? focusNode;
  final String? placeholder;
  final Widget? prefix;
  final Widget? suffix;
  final ZInputVariant variant;
  final bool clearable;
  final bool obscureText;
  final bool showPasswordToggle;
  final bool disabled;
  final bool readOnly;
  final String? errorText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;
  final Iterable<String>? autofillHints;
  final TextCapitalization textCapitalization;
  final bool autocorrect;
  final bool enableSuggestions;
  final TapRegionCallback? onTapOutside;
  final VoidCallback? onEditingComplete;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onClear;

  @override
  State<ZInputFormField> createState() => _ZInputFormFieldState();
}

class _ZInputFormFieldState extends State<ZInputFormField> {
  final GlobalKey<ZFormFieldState<String>> _formFieldKey =
      GlobalKey<ZFormFieldState<String>>();
  TextEditingController? _ownedController;
  late String _initialFieldValue;
  bool _isResetting = false;

  TextEditingController get _effectiveController =>
      widget.controller ??
      (_ownedController ??=
          TextEditingController(text: widget.initialValue ?? ''));

  @override
  void initState() {
    super.initState();
    _initialFieldValue = widget.controller?.text ?? widget.initialValue ?? '';
    _effectiveController.addListener(_handleControllerChanged);
  }

  @override
  void didUpdateWidget(ZInputFormField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _ownedController)
          ?.removeListener(_handleControllerChanged);
      if (widget.controller != null && _ownedController != null) {
        _ownedController!.dispose();
        _ownedController = null;
      }
      _effectiveController.addListener(_handleControllerChanged);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _handleControllerChanged();
      });
    }
    if (oldWidget.initialValue != widget.initialValue &&
        widget.controller == null) {
      _initialFieldValue = widget.initialValue ?? '';
    }
  }

  @override
  void dispose() {
    _effectiveController.removeListener(_handleControllerChanged);
    _ownedController?.dispose();
    super.dispose();
  }

  void _handleControllerChanged() {
    if (_isResetting) return;
    final fieldState = _formFieldKey.currentState;
    final text = _effectiveController.text;
    if (fieldState != null && fieldState.value != text) {
      fieldState.didChange(text);
    }
  }

  void _handleFormReset() {
    _isResetting = true;
    try {
      _effectiveController.text = _initialFieldValue;
    } finally {
      _isResetting = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scope = ZFormScope.maybeOf(context);
    final effectiveDisabled = widget.disabled || (scope?.disabled ?? false);
    final effectiveReadOnly = widget.readOnly || (scope?.readOnly ?? false);

    return ZFormField<String>(
      key: _formFieldKey,
      name: widget.name,
      initialValue: _initialFieldValue,
      validator: widget.validator,
      onSaved: widget.onSaved,
      autovalidateMode: widget.autovalidateMode ?? scope?.autovalidateMode,
      enabled: !effectiveDisabled,
      restorationId: widget.restorationId,
      onReset: _handleFormReset,
      builder: (field) => ZInput(
        controller: _effectiveController,
        focusNode: widget.focusNode,
        placeholder: widget.placeholder,
        prefix: widget.prefix,
        suffix: widget.suffix,
        variant: widget.variant,
        clearable: widget.clearable,
        obscureText: widget.obscureText,
        showPasswordToggle: widget.showPasswordToggle,
        disabled: effectiveDisabled,
        readOnly: effectiveReadOnly,
        errorText: widget.errorText ?? field.errorText,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        inputFormatters: widget.inputFormatters,
        maxLength: widget.maxLength,
        autofillHints: widget.autofillHints,
        textCapitalization: widget.textCapitalization,
        autocorrect: widget.autocorrect,
        enableSuggestions: widget.enableSuggestions,
        onTapOutside: widget.onTapOutside,
        onEditingComplete: widget.onEditingComplete,
        onChanged: (value) {
          if (!_isResetting && field.value != value) {
            field.didChange(value);
          }
          widget.onChanged?.call(value);
        },
        onSubmitted: widget.onSubmitted,
        onClear: widget.onClear,
      ),
    );
  }
}

/// 接入 [ZFormField] 与 [ZFormScope] 的多行表单文本域。
class ZTextAreaFormField extends StatefulWidget {
  const ZTextAreaFormField({
    super.key,
    this.name,
    this.validator,
    this.onSaved,
    this.autovalidateMode,
    this.restorationId,
    this.controller,
    this.initialValue,
    this.focusNode,
    this.placeholder,
    this.minLines = 3,
    this.maxLines = 6,
    this.maxLength,
    this.showWordLimit = true,
    this.variant = ZInputVariant.outlined,
    this.disabled = false,
    this.readOnly = false,
    this.errorText,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.autofillHints,
    this.textCapitalization = TextCapitalization.none,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.onTapOutside,
    this.onEditingComplete,
    this.onChanged,
    this.onSubmitted,
  });

  final String? name;
  final FormFieldValidator<String>? validator;
  final FormFieldSetter<String>? onSaved;
  final AutovalidateMode? autovalidateMode;
  final String? restorationId;
  final TextEditingController? controller;
  final String? initialValue;
  final FocusNode? focusNode;
  final String? placeholder;
  final int minLines;
  final int maxLines;
  final int? maxLength;
  final bool showWordLimit;
  final ZInputVariant variant;
  final bool disabled;
  final bool readOnly;
  final String? errorText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;
  final TextCapitalization textCapitalization;
  final bool autocorrect;
  final bool enableSuggestions;
  final TapRegionCallback? onTapOutside;
  final VoidCallback? onEditingComplete;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<ZTextAreaFormField> createState() => _ZTextAreaFormFieldState();
}

class _ZTextAreaFormFieldState extends State<ZTextAreaFormField> {
  final GlobalKey<ZFormFieldState<String>> _formFieldKey =
      GlobalKey<ZFormFieldState<String>>();
  TextEditingController? _ownedController;
  late String _initialFieldValue;
  bool _isResetting = false;

  TextEditingController get _effectiveController =>
      widget.controller ??
      (_ownedController ??=
          TextEditingController(text: widget.initialValue ?? ''));

  @override
  void initState() {
    super.initState();
    _initialFieldValue = widget.controller?.text ?? widget.initialValue ?? '';
    _effectiveController.addListener(_handleControllerChanged);
  }

  @override
  void didUpdateWidget(ZTextAreaFormField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _ownedController)
          ?.removeListener(_handleControllerChanged);
      if (widget.controller != null && _ownedController != null) {
        _ownedController!.dispose();
        _ownedController = null;
      }
      _effectiveController.addListener(_handleControllerChanged);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _handleControllerChanged();
      });
    }
    if (oldWidget.initialValue != widget.initialValue &&
        widget.controller == null) {
      _initialFieldValue = widget.initialValue ?? '';
    }
  }

  @override
  void dispose() {
    _effectiveController.removeListener(_handleControllerChanged);
    _ownedController?.dispose();
    super.dispose();
  }

  void _handleControllerChanged() {
    if (_isResetting) return;
    final fieldState = _formFieldKey.currentState;
    final text = _effectiveController.text;
    if (fieldState != null && fieldState.value != text) {
      fieldState.didChange(text);
    }
  }

  void _handleFormReset() {
    _isResetting = true;
    try {
      _effectiveController.text = _initialFieldValue;
    } finally {
      _isResetting = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scope = ZFormScope.maybeOf(context);
    final effectiveDisabled = widget.disabled || (scope?.disabled ?? false);
    final effectiveReadOnly = widget.readOnly || (scope?.readOnly ?? false);

    return ZFormField<String>(
      key: _formFieldKey,
      name: widget.name,
      initialValue: _initialFieldValue,
      validator: widget.validator,
      onSaved: widget.onSaved,
      autovalidateMode: widget.autovalidateMode ?? scope?.autovalidateMode,
      enabled: !effectiveDisabled,
      restorationId: widget.restorationId,
      onReset: _handleFormReset,
      builder: (field) => ZTextArea(
        controller: _effectiveController,
        focusNode: widget.focusNode,
        placeholder: widget.placeholder,
        minLines: widget.minLines,
        maxLines: widget.maxLines,
        maxLength: widget.maxLength,
        showWordLimit: widget.showWordLimit,
        variant: widget.variant,
        disabled: effectiveDisabled,
        readOnly: effectiveReadOnly,
        errorText: widget.errorText ?? field.errorText,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        inputFormatters: widget.inputFormatters,
        autofillHints: widget.autofillHints,
        textCapitalization: widget.textCapitalization,
        autocorrect: widget.autocorrect,
        enableSuggestions: widget.enableSuggestions,
        onTapOutside: widget.onTapOutside,
        onEditingComplete: widget.onEditingComplete,
        onChanged: (value) {
          if (!_isResetting && field.value != value) {
            field.didChange(value);
          }
          widget.onChanged?.call(value);
        },
        onSubmitted: widget.onSubmitted,
      ),
    );
  }
}
