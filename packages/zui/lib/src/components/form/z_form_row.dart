import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../l10n/generated/z_localizations.dart';
import '../../core/l10n/z_locale_controller.dart';
import '../../core/theme/theme.dart';
import '../../internal/z_pressable.dart';
import 'z_form.dart';

export 'z_form.dart' show ZFormRowLayout, ZFormRowValueAlignment;

/// 通用表单行组件：融合 Vant Field/Cell 的扁平参数体验与 AntD Mobile Form.Item 状态语义。
/// 使用 `minHeight` 约束替代固定高度，确保 `textScaler` 放大及长中文文案下零溢出。
/// 仅引用组件层 tokens（`context.zTokens.formRow`）。
class ZFormRow extends StatefulWidget {
  const ZFormRow({
    super.key,
    required this.label,
    this.value,
    this.placeholder,
    this.child,
    this.leading,
    this.trailing,
    this.layout,
    this.valueAlignment,
    this.required = false,
    this.disabled = false,
    this.readOnly = false,
    this.loading = false,
    this.isLink = false,
    this.clearable = false,
    this.showDivider = true,
    this.errorText,
    this.helperText,
    this.maxLines = 1,
    this.labelMaxLines = 2,
    this.controller,
    this.initialValue,
    this.focusNode,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.maxLength,
    this.showWordLimit = false,
    this.inputFormatters,
    this.autofillHints,
    this.name,
    this.validator,
    this.onSaved,
    this.autovalidateMode,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.onClear,
  });

  final String label;
  final String? value;
  final String? placeholder;
  final Widget? child;
  final Widget? leading;
  final Widget? trailing;
  final ZFormRowLayout? layout;
  final ZFormRowValueAlignment? valueAlignment;
  final bool required;
  final bool disabled;
  final bool readOnly;
  final bool loading;
  final bool isLink;
  final bool clearable;
  final bool showDivider;
  final String? errorText;
  final String? helperText;
  final int maxLines;
  final int labelMaxLines;
  final TextEditingController? controller;
  final String? initialValue;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final int? maxLength;
  final bool showWordLimit;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;
  final String? name;
  final FormFieldValidator<String>? validator;
  final FormFieldSetter<String>? onSaved;
  final AutovalidateMode? autovalidateMode;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final VoidCallback? onClear;

  static const Key clearButtonKey = ValueKey<String>('z_form_row_clear_button');
  static const Key wordLimitKey = ValueKey<String>('z_form_row_word_limit');

  @override
  State<ZFormRow> createState() => _ZFormRowState();
}

class _ZFormRowState extends State<ZFormRow> {
  final GlobalKey<ZFormFieldState<String>> _formFieldKey =
      GlobalKey<ZFormFieldState<String>>();
  TextEditingController? _ownedController;
  bool _isResetting = false;

  bool get _isEditable =>
      widget.child == null &&
      (widget.controller != null ||
          widget.onChanged != null ||
          widget.initialValue != null);

  TextEditingController? get _effectiveController {
    if (!_isEditable) return null;
    if (widget.controller != null) return widget.controller;
    _ownedController ??=
        TextEditingController(text: widget.initialValue ?? widget.value ?? '');
    return _ownedController;
  }

  bool get _hasText {
    final ctrl = _effectiveController;
    if (ctrl != null) return ctrl.text.isNotEmpty;
    return widget.value != null && widget.value!.isNotEmpty;
  }

  @override
  void initState() {
    super.initState();
    _effectiveController?.addListener(_handleControllerChanged);
  }

  @override
  void didUpdateWidget(ZFormRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller?.removeListener(_handleControllerChanged);
      if (widget.controller != null) {
        _ownedController?.removeListener(_handleControllerChanged);
        _ownedController?.dispose();
        _ownedController = null;
        widget.controller!.addListener(_handleControllerChanged);
      } else if (_isEditable) {
        _ownedController ??= TextEditingController(
          text: widget.initialValue ?? widget.value ?? '',
        );
        _ownedController!.addListener(_handleControllerChanged);
      }
    } else if (_isEditable &&
        widget.controller == null &&
        _ownedController == null) {
      _ownedController = TextEditingController(
        text: widget.initialValue ?? widget.value ?? '',
      );
      _ownedController!.addListener(_handleControllerChanged);
    } else if (!_isEditable && _ownedController != null) {
      _ownedController!.removeListener(_handleControllerChanged);
      _ownedController!.dispose();
      _ownedController = null;
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_handleControllerChanged);
    _ownedController?.removeListener(_handleControllerChanged);
    _ownedController?.dispose();
    super.dispose();
  }

  bool get _needsFormField =>
      widget.name != null || widget.validator != null || widget.onSaved != null;

  void _handleControllerChanged() {
    final ctrl = _effectiveController;
    if (!_isResetting && ctrl != null) {
      final fieldState = _formFieldKey.currentState;
      if (fieldState != null && fieldState.value != ctrl.text) {
        fieldState.didChange(ctrl.text);
      }
    }
    if (mounted) {
      setState(() {});
    }
  }

  void _handleClear() {
    final ctrl = _effectiveController;
    if (ctrl != null) {
      ctrl.clear();
    }
    final fieldState = _formFieldKey.currentState;
    if (fieldState != null && fieldState.value != '') {
      fieldState.didChange('');
    }
    widget.onChanged?.call('');
    widget.onClear?.call();
  }

  void _handleFormReset() {
    if (!_isEditable) return;
    final ctrl = _effectiveController;
    if (ctrl == null) return;
    _isResetting = true;
    try {
      ctrl.text = widget.initialValue ?? widget.value ?? '';
    } finally {
      _isResetting = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scope = ZFormScope.maybeOf(context);
    if (!_needsFormField) {
      return _buildRow(context, scope: scope);
    }

    final initialFieldValue = _isEditable
        ? (_effectiveController?.text ??
            widget.initialValue ??
            widget.value ??
            '')
        : (widget.value ?? widget.initialValue ?? '');

    return ZFormField<String>(
      key: _formFieldKey,
      name: widget.name,
      initialValue: initialFieldValue,
      syncControlledValue: !_isEditable,
      controlledValue: _isEditable ? null : (widget.value ?? ''),
      validator: widget.validator,
      onSaved: widget.onSaved,
      autovalidateMode: widget.autovalidateMode ?? scope?.autovalidateMode,
      enabled: !widget.disabled,
      onReset: _handleFormReset,
      builder: (field) => _buildRow(
        context,
        scope: scope,
        fieldError: field.errorText,
      ),
    );
  }

  Widget _buildRow(
    BuildContext context, {
    required ZFormScope? scope,
    String? fieldError,
  }) {
    final t = context.zTokens.formRow;
    final l10n = context.zL10n;
    final effectiveDisabled = widget.disabled || (scope?.disabled ?? false);
    final effectiveReadOnly = widget.readOnly || (scope?.readOnly ?? false);
    final effectiveLayout =
        widget.layout ?? scope?.layout ?? ZFormRowLayout.horizontal;
    final canTapRow =
        widget.onTap != null && !effectiveDisabled && !widget.loading;
    final effectiveAlignment = widget.valueAlignment ??
        scope?.valueAlignment ??
        ((effectiveLayout == ZFormRowLayout.vertical || _isEditable)
            ? ZFormRowValueAlignment.start
            : ZFormRowValueAlignment.end);
    final textAlign = effectiveAlignment == ZFormRowValueAlignment.end
        ? TextAlign.end
        : TextAlign.start;

    final bgColor = effectiveDisabled ? t.disabledBg : t.bg;
    final labelColor = effectiveDisabled ? t.disabledText : t.labelColor;
    final valueColor = effectiveDisabled ? t.disabledText : t.valueColor;
    final placeholderColor =
        effectiveDisabled ? t.disabledText : t.placeholderColor;
    final iconColor = effectiveDisabled ? t.disabledText : t.iconColor;
    final arrowColor = effectiveDisabled ? t.disabledText : t.arrowColor;
    final showClear = widget.clearable &&
        _hasText &&
        !effectiveDisabled &&
        !effectiveReadOnly &&
        !widget.loading;
    final reserveClearHeight =
        widget.clearable && !effectiveDisabled && !effectiveReadOnly;

    final labelWidget = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (widget.required)
          Padding(
            padding: const EdgeInsets.only(right: ZSpacing.s1 / 2),
            child: Text(
              '*',
              textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
              style: ZTextStyles.body.copyWith(color: t.requiredColor),
            ),
          ),
        Flexible(
          child: Text(
            widget.label,
            maxLines: widget.labelMaxLines,
            overflow: TextOverflow.ellipsis,
            textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
            style: ZTextStyles.body.copyWith(color: labelColor),
          ),
        ),
      ],
    );

    final controlWidget = _buildControl(
      t: t,
      textAlign: textAlign,
      valueColor: valueColor,
      placeholderColor: placeholderColor,
      disabled: effectiveDisabled,
      readOnly: effectiveReadOnly,
    );

    final effectiveErrorText = widget.errorText ?? fieldError;
    final hasError =
        effectiveErrorText != null && effectiveErrorText.isNotEmpty;
    final hasHelper =
        !hasError && widget.helperText != null && widget.helperText!.isNotEmpty;
    final showCounter =
        widget.showWordLimit && widget.maxLength != null && _isEditable;
    final currentLength =
        showCounter ? (_effectiveController?.text.characters.length ?? 0) : 0;

    Widget content = LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth =
            constraints.hasBoundedWidth ? constraints.maxWidth : 360.0;
        final labelMinW = math.min(t.labelMinWidth, availableWidth * 0.35);
        final labelMaxW = math.min(t.labelMaxWidth, availableWidth * 0.42);

        final trailingActions = _buildTrailingActions(
          t: t,
          l10n: l10n,
          arrowColor: arrowColor,
          showClear: showClear && effectiveLayout == ZFormRowLayout.horizontal,
        );

        final isHorizontal = effectiveLayout == ZFormRowLayout.horizontal;
        final hasSubtext = hasError || hasHelper || showCounter;
        final double mainRowTopPad = !isHorizontal
            ? 0
            : (!hasSubtext
                ? 0
                : (reserveClearHeight ? ZSpacing.s1 / 2 : ZSpacing.s2));
        final double mainRowInnerPadV = !hasSubtext
            ? t.paddingV
            : (reserveClearHeight ? ZSpacing.s2 : ZSpacing.s1);

        final mainRow = isHorizontal
            ? ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: reserveClearHeight ? t.minTouchTarget : 0,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: mainRowInnerPadV,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            if (widget.leading != null) ...[
                              IconTheme(
                                data: IconThemeData(
                                  size: t.iconSize,
                                  color: iconColor,
                                ),
                                child: widget.leading!,
                              ),
                              const SizedBox(width: ZSpacing.s2),
                            ],
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                minWidth: labelMinW,
                                maxWidth: math.max(labelMinW, labelMaxW),
                              ),
                              child: labelWidget,
                            ),
                            SizedBox(width: t.gap),
                            Expanded(child: controlWidget),
                          ],
                        ),
                      ),
                    ),
                    ...trailingActions,
                  ],
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      if (widget.leading != null) ...[
                        IconTheme(
                          data: IconThemeData(
                            size: t.iconSize,
                            color: iconColor,
                          ),
                          child: widget.leading!,
                        ),
                        const SizedBox(width: ZSpacing.s2),
                      ],
                      Expanded(child: labelWidget),
                      ...trailingActions,
                    ],
                  ),
                  SizedBox(height: t.verticalGap),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: reserveClearHeight ? t.minTouchTarget : 0,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(child: controlWidget),
                        if (showClear) _buildClearButton(t: t, l10n: l10n),
                      ],
                    ),
                  ),
                ],
              );

        return ConstrainedBox(
          constraints: BoxConstraints(minHeight: t.minHeight),
          child: Padding(
            padding: isHorizontal
                ? EdgeInsets.symmetric(horizontal: t.paddingH)
                : EdgeInsets.symmetric(
                    horizontal: t.paddingH,
                    vertical: t.paddingV,
                  ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isHorizontal && mainRowTopPad > 0)
                  Padding(
                    padding: EdgeInsets.only(top: mainRowTopPad),
                    child: mainRow,
                  )
                else
                  mainRow,
                if (hasSubtext) ...[
                  if (!isHorizontal) const SizedBox(height: ZSpacing.s1),
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: isHorizontal ? t.paddingV : 0,
                    ),
                    child: _buildSubtextRow(
                      t: t,
                      errorText: hasError ? effectiveErrorText : null,
                      helperText: hasHelper ? widget.helperText : null,
                      showCounter: showCounter,
                      currentLength: currentLength,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );

    content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        content,
        if (widget.showDivider)
          Padding(
            padding: EdgeInsets.only(left: t.dividerIndent),
            child: SizedBox(
              height: t.dividerHeight,
              child: ColoredBox(color: t.dividerColor),
            ),
          ),
      ],
    );

    if (canTapRow) {
      return ZPressable(
        onTap: widget.onTap,
        normalColor: t.bg,
        pressedColor: t.pressedBg,
        semanticButton: true,
        focusNode: _isEditable ? null : widget.focusNode,
        child: content,
      );
    }

    content = DecoratedBox(
      decoration: BoxDecoration(color: bgColor),
      child: content,
    );

    return Semantics(
      enabled: !effectiveDisabled,
      child: content,
    );
  }

  Widget _buildSubtextRow({
    required ZFormRowTokens t,
    required String? errorText,
    required String? helperText,
    required bool showCounter,
    required int currentLength,
  }) {
    final Widget? messageWidget = errorText != null
        ? Semantics(
            liveRegion: true,
            child: Text(
              errorText,
              textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
              style: ZTextStyles.caption.copyWith(color: t.errorColor),
            ),
          )
        : (helperText != null
            ? Text(
                helperText,
                textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                style: ZTextStyles.caption.copyWith(color: t.helperColor),
              )
            : null);

    if (!showCounter) {
      return messageWidget ?? const SizedBox.shrink();
    }

    final maxLength = widget.maxLength!;
    final atLimit = currentLength >= maxLength;
    final counterWidget = Text(
      '$currentLength/$maxLength',
      key: ZFormRow.wordLimitKey,
      textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
      style: ZTextStyles.caption.copyWith(
        color: atLimit ? t.counterLimitColor : t.counterColor,
      ),
    );

    if (messageWidget == null) {
      return Align(
        alignment: Alignment.centerRight,
        child: counterWidget,
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: messageWidget),
        const SizedBox(width: ZSpacing.s2),
        counterWidget,
      ],
    );
  }

  Widget _buildControl({
    required ZFormRowTokens t,
    required TextAlign textAlign,
    required Color valueColor,
    required Color placeholderColor,
    required bool disabled,
    required bool readOnly,
  }) {
    if (widget.child != null) {
      return widget.child!;
    }

    if (_isEditable) {
      return DefaultTextHeightBehavior(
        textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
        child: TextField(
          controller: _effectiveController,
          focusNode: widget.focusNode,
          enabled: !disabled,
          readOnly: readOnly,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          obscureText: widget.obscureText,
          maxLength: widget.maxLength,
          inputFormatters: widget.inputFormatters,
          autofillHints: widget.autofillHints,
          maxLines: widget.obscureText ? 1 : widget.maxLines,
          minLines: 1,
          textAlign: textAlign,
          textAlignVertical: TextAlignVertical.center,
          strutStyle: StrutStyle(
            fontSize: ZTextStyles.body.fontSize,
            height: ZTextStyles.body.height,
            forceStrutHeight: true,
            leadingDistribution:
                ZTextStyles.defaultTextHeightBehavior.leadingDistribution,
          ),
          onChanged: widget.onChanged,
          onSubmitted: widget.onSubmitted,
          style: ZTextStyles.body.copyWith(color: valueColor),
          decoration: InputDecoration(
            isCollapsed: true,
            isDense: true,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            disabledBorder: InputBorder.none,
            errorBorder: InputBorder.none,
            focusedErrorBorder: InputBorder.none,
            contentPadding: EdgeInsets.zero,
            counterText: '',
            hintText: widget.placeholder,
            hintStyle: ZTextStyles.body.copyWith(color: placeholderColor),
          ),
        ),
      );
    }

    final hasValue = widget.value != null && widget.value!.isNotEmpty;
    final displayText = hasValue ? widget.value! : (widget.placeholder ?? '');
    if (displayText.isEmpty) {
      return const SizedBox.shrink();
    }

    return Text(
      displayText,
      textAlign: textAlign,
      maxLines: widget.maxLines,
      overflow: TextOverflow.ellipsis,
      textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
      style: ZTextStyles.body.copyWith(
        color: hasValue ? valueColor : placeholderColor,
      ),
    );
  }

  List<Widget> _buildTrailingActions({
    required ZFormRowTokens t,
    required ZLocalizations l10n,
    required Color arrowColor,
    required bool showClear,
  }) {
    final items = <Widget>[];
    if (widget.loading) {
      items.add(const SizedBox(width: ZSpacing.s2));
      items.add(
        SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: t.loadingIndicatorColor,
          ),
        ),
      );
    } else if (showClear) {
      items.add(_buildClearButton(t: t, l10n: l10n));
    }

    if (widget.trailing != null) {
      items.add(const SizedBox(width: ZSpacing.s2));
      items.add(widget.trailing!);
    }

    if (widget.isLink) {
      items.add(const SizedBox(width: ZSpacing.s1));
      items.add(
        Icon(
          Icons.chevron_right_rounded,
          size: t.arrowSize,
          color: arrowColor,
        ),
      );
    }

    return items;
  }

  Widget _buildClearButton({
    required ZFormRowTokens t,
    required ZLocalizations l10n,
  }) {
    return ZPressable(
      key: ZFormRow.clearButtonKey,
      onTap: _handleClear,
      minWidth: t.minTouchTarget,
      minHeight: t.minTouchTarget,
      borderRadius: BorderRadius.circular(t.minTouchTarget / 2),
      semanticButton: true,
      semanticLabel: l10n.actionClear,
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Icon(
          Icons.cancel,
          size: t.iconSize,
          color: t.clearIconColor,
        ),
      ),
    );
  }
}
