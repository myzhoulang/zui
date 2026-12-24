import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../l10n/generated/z_localizations.dart';
import '../../core/l10n/z_locale_controller.dart';
import '../../core/theme/theme.dart';
import '../../internal/z_pressable.dart';

/// 表单行布局方向：
/// - [horizontal] 左右并排（默认）
/// - [vertical] 标签在上、输入/内容在下（适合长备注、多行说明）
enum ZFormRowLayout { horizontal, vertical }

/// 表单行右侧内容/值对齐方式。
enum ZFormRowValueAlignment { start, end }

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
    this.layout = ZFormRowLayout.horizontal,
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
  final ZFormRowLayout layout;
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
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final VoidCallback? onClear;

  static const Key clearButtonKey = ValueKey<String>('z_form_row_clear_button');

  @override
  State<ZFormRow> createState() => _ZFormRowState();
}

class _ZFormRowState extends State<ZFormRow> {
  TextEditingController? _ownedController;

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

  void _handleControllerChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _handleClear() {
    final ctrl = _effectiveController;
    if (ctrl != null) {
      ctrl.clear();
    }
    widget.onChanged?.call('');
    widget.onClear?.call();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.formRow;
    final l10n = context.zL10n;
    final canTapRow =
        widget.onTap != null && !widget.disabled && !widget.loading;
    final effectiveAlignment = widget.valueAlignment ??
        ((widget.layout == ZFormRowLayout.vertical || _isEditable)
            ? ZFormRowValueAlignment.start
            : ZFormRowValueAlignment.end);
    final textAlign = effectiveAlignment == ZFormRowValueAlignment.end
        ? TextAlign.end
        : TextAlign.start;

    final bgColor = widget.disabled ? t.disabledBg : t.bg;
    final labelColor = widget.disabled ? t.disabledText : t.labelColor;
    final valueColor = widget.disabled ? t.disabledText : t.valueColor;
    final placeholderColor =
        widget.disabled ? t.disabledText : t.placeholderColor;
    final iconColor = widget.disabled ? t.disabledText : t.iconColor;
    final arrowColor = widget.disabled ? t.disabledText : t.arrowColor;
    final showClear = widget.clearable &&
        _hasText &&
        !widget.disabled &&
        !widget.readOnly &&
        !widget.loading;
    final reserveClearHeight =
        widget.clearable && !widget.disabled && !widget.readOnly;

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
    );

    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;
    final hasHelper =
        !hasError && widget.helperText != null && widget.helperText!.isNotEmpty;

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
          showClear: showClear && widget.layout == ZFormRowLayout.horizontal,
        );

        final isHorizontal = widget.layout == ZFormRowLayout.horizontal;
        final hasSubtext = hasError || hasHelper;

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
                        padding: EdgeInsets.only(
                          top: t.paddingV,
                          bottom: hasSubtext ? ZSpacing.s1 : t.paddingV,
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
                mainRow,
                if (hasError) ...[
                  if (!isHorizontal) const SizedBox(height: ZSpacing.s1),
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: isHorizontal ? t.paddingV : 0,
                    ),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        widget.errorText!,
                        textHeightBehavior:
                            ZTextStyles.defaultTextHeightBehavior,
                        style: ZTextStyles.caption.copyWith(
                          color: t.errorColor,
                        ),
                      ),
                    ),
                  ),
                ] else if (hasHelper) ...[
                  if (!isHorizontal) const SizedBox(height: ZSpacing.s1),
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: isHorizontal ? t.paddingV : 0,
                    ),
                    child: Text(
                      widget.helperText!,
                      textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                      style: ZTextStyles.caption.copyWith(color: t.helperColor),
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
      enabled: !widget.disabled,
      child: content,
    );
  }

  Widget _buildControl({
    required ZFormRowTokens t,
    required TextAlign textAlign,
    required Color valueColor,
    required Color placeholderColor,
  }) {
    if (widget.child != null) {
      return widget.child!;
    }

    if (_isEditable) {
      return TextField(
        controller: _effectiveController,
        focusNode: widget.focusNode,
        enabled: !widget.disabled,
        readOnly: widget.readOnly,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        obscureText: widget.obscureText,
        maxLength: widget.maxLength,
        maxLines: widget.obscureText ? 1 : widget.maxLines,
        minLines: 1,
        textAlign: textAlign,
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
          Icons.chevron_right,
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
