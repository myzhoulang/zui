import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../l10n/generated/z_localizations.dart';
import '../../core/l10n/z_locale_controller.dart';
import '../../core/theme/theme.dart';
import '../../internal/z_pressable.dart';
import '../feedback/z_bottom_sheet.dart';

/// 数字键盘布局模式。
enum ZNumberKeyboardLayout { standard, actionSidebar }

/// 跨端自绘安全数字键盘（纯 Flutter，绝不呼出系统软键盘）：
/// - 支持 [ZNumberKeyboardLayout.standard] 与 [ZNumberKeyboardLayout.actionSidebar] 双布局
/// - 支持 [randomOrder] 安全乱序（默认使用 `Random.secure()`，可注入测试种子）
/// - 支持直接绑定 [TextEditingController] 或通过 [onInput] / [onDelete] / [onConfirm] 回调消费
/// - 全部按键基于 [ZPressable]（统一 2B 按压态、焦点环与 ≥ 44×44 触控热区）
/// 仅引用组件层 tokens（`context.zTokens.numberKeyboard`）。
class ZNumberKeyboard extends StatefulWidget {
  const ZNumberKeyboard({
    super.key,
    this.layout = ZNumberKeyboardLayout.standard,
    this.title,
    this.leading,
    this.extraKey,
    this.randomOrder = false,
    this.random,
    this.confirmText,
    this.confirmDisabled = false,
    this.confirmLoading = false,
    this.showCloseButton = true,
    this.showDeleteKey = true,
    this.useSafeArea = true,
    this.controller,
    this.maxLength,
    this.onInput,
    this.onDelete,
    this.onConfirm,
    this.onClose,
  });

  final ZNumberKeyboardLayout layout;
  final String? title;
  final Widget? leading;
  final String? extraKey;
  final bool randomOrder;
  final math.Random? random;
  final String? confirmText;
  final bool confirmDisabled;
  final bool confirmLoading;
  final bool showCloseButton;
  final bool showDeleteKey;
  final bool useSafeArea;
  final TextEditingController? controller;
  final int? maxLength;
  final ValueChanged<String>? onInput;
  final VoidCallback? onDelete;
  final VoidCallback? onConfirm;
  final VoidCallback? onClose;

  static Key digitKey(String digit) =>
      ValueKey<String>('z_number_keyboard_key_$digit');

  static const Key deleteKey = ValueKey<String>('z_number_keyboard_delete');
  static const Key confirmKey = ValueKey<String>('z_number_keyboard_confirm');
  static const Key closeKey = ValueKey<String>('z_number_keyboard_close');
  static const Key extraKeyWidgetKey =
      ValueKey<String>('z_number_keyboard_extra');

  /// 弹出底部自绘安全数字键盘（基于 [showZBottomSheet]）。
  static Future<void> show({
    required BuildContext context,
    ZNumberKeyboardLayout layout = ZNumberKeyboardLayout.standard,
    String? title,
    Widget? leading,
    WidgetBuilder? headerBuilder,
    String? extraKey,
    bool randomOrder = false,
    math.Random? random,
    String? confirmText,
    bool confirmDisabled = false,
    bool confirmLoading = false,
    bool showCloseButton = true,
    bool showDeleteKey = true,
    bool barrierDismissible = true,
    bool useRootNavigator = false,
    TextEditingController? controller,
    int? maxLength,
    ValueChanged<String>? onInput,
    VoidCallback? onDelete,
    VoidCallback? onConfirm,
    VoidCallback? onClose,
  }) {
    final l10n = context.zL10n;
    return showZBottomSheet<void>(
      context: context,
      showDragHandle: false,
      showCloseButton: false,
      enableDrag: false,
      barrierDismissible: barrierDismissible,
      useRootNavigator: useRootNavigator,
      builder: (sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (headerBuilder != null) headerBuilder(sheetContext),
          ZNumberKeyboard(
            layout: layout,
            title: title ?? l10n.keyboardSecurityTitle,
            leading: leading,
            extraKey: extraKey,
            randomOrder: randomOrder,
            random: random,
            confirmText: confirmText,
            confirmDisabled: confirmDisabled,
            confirmLoading: confirmLoading,
            showCloseButton: showCloseButton,
            showDeleteKey: showDeleteKey,
            useSafeArea: false,
            controller: controller,
            maxLength: maxLength,
            onInput: onInput,
            onDelete: onDelete,
            onConfirm: () {
              onConfirm?.call();
            },
            onClose: () {
              onClose?.call();
              Navigator.of(sheetContext).maybePop();
            },
          ),
        ],
      ),
    );
  }

  @override
  State<ZNumberKeyboard> createState() => _ZNumberKeyboardState();
}

class _ZNumberKeyboardState extends State<ZNumberKeyboard> {
  static const List<String> _orderedDigits = <String>[
    '1',
    '2',
    '3',
    '4',
    '5',
    '6',
    '7',
    '8',
    '9',
    '0',
  ];

  late List<String> _digits;

  @override
  void initState() {
    super.initState();
    _digits = _generateDigits();
  }

  @override
  void didUpdateWidget(ZNumberKeyboard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.randomOrder != oldWidget.randomOrder ||
        (widget.randomOrder && widget.random != oldWidget.random)) {
      _digits = _generateDigits();
    }
  }

  List<String> _generateDigits() {
    if (!widget.randomOrder) {
      return List<String>.from(_orderedDigits);
    }
    final pool = <String>['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    final rng = widget.random ?? math.Random.secure();
    pool.shuffle(rng);
    return pool;
  }

  void _handleInput(String key) {
    final ctrl = widget.controller;
    if (ctrl != null) {
      final currentLen = ctrl.text.characters.length;
      final maxLen = widget.maxLength;
      if (maxLen != null && currentLen >= maxLen) {
        return;
      }
      final nextText = '${ctrl.text}$key';
      ctrl.value = TextEditingValue(
        text: nextText,
        selection: TextSelection.collapsed(offset: nextText.length),
      );
    }
    widget.onInput?.call(key);
  }

  void _handleDelete() {
    final ctrl = widget.controller;
    if (ctrl != null && ctrl.text.isNotEmpty) {
      final nextText = ctrl.text.characters.skipLast(1).toString();
      ctrl.value = TextEditingValue(
        text: nextText,
        selection: TextSelection.collapsed(offset: nextText.length),
      );
    }
    widget.onDelete?.call();
  }

  void _handleConfirm() {
    if (widget.confirmDisabled || widget.confirmLoading) return;
    widget.onConfirm?.call();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.numberKeyboard;
    final l10n = context.zL10n;
    final safeBottom =
        widget.useSafeArea ? MediaQuery.viewPaddingOf(context).bottom : 0.0;
    final showHeader =
        (widget.title != null && widget.title!.isNotEmpty) ||
            widget.showCloseButton;

    return ColoredBox(
      color: t.bg,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showHeader) _buildHeader(t, l10n),
          Padding(
            padding: EdgeInsets.fromLTRB(
              t.padding,
              t.padding,
              t.padding,
              t.padding + safeBottom,
            ),
            child: widget.layout == ZNumberKeyboardLayout.standard
                ? _buildStandardGrid(t, l10n)
                : _buildActionSidebarGrid(t, l10n),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(ZNumberKeyboardTokens t, ZLocalizations l10n) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.headerBg,
        border: Border(
          top: BorderSide(color: t.headerBorderColor),
          bottom: BorderSide(color: t.headerBorderColor),
        ),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: t.headerMinHeight),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: ZSpacing.s2),
          child: Row(
            children: [
              SizedBox(
                width: t.minTouchTarget,
                child: widget.leading != null
                    ? Center(
                        child: IconTheme(
                          data: IconThemeData(
                            size: 18,
                            color: t.titleColor,
                          ),
                          child: widget.leading!,
                        ),
                      )
                    : null,
              ),
              Expanded(
                child: widget.title != null && widget.title!.isNotEmpty
                    ? Text(
                        widget.title!,
                        maxLines: 1,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        textHeightBehavior:
                            ZTextStyles.defaultTextHeightBehavior,
                        style: ZTextStyles.caption.copyWith(
                          color: t.titleColor,
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              if (widget.showCloseButton)
                ZPressable(
                  key: ZNumberKeyboard.closeKey,
                  onTap: widget.onClose,
                  minWidth: t.minTouchTarget,
                  minHeight: t.minTouchTarget,
                  borderRadius: BorderRadius.circular(t.keyRadius),
                  semanticButton: true,
                  semanticLabel: l10n.keyboardClose,
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: Icon(
                      Icons.keyboard_hide_outlined,
                      size: 20,
                      color: t.closeIconColor,
                    ),
                  ),
                )
              else
                SizedBox(width: t.minTouchTarget),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStandardGrid(ZNumberKeyboardTokens t, ZLocalizations l10n) {
    final gap = t.keyGap;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var row = 0; row < 3; row++) ...[
          if (row > 0) SizedBox(height: gap),
          Row(
            children: [
              Expanded(child: _buildDigitKey(t, _digits[row * 3])),
              SizedBox(width: gap),
              Expanded(child: _buildDigitKey(t, _digits[row * 3 + 1])),
              SizedBox(width: gap),
              Expanded(child: _buildDigitKey(t, _digits[row * 3 + 2])),
            ],
          ),
        ],
        SizedBox(height: gap),
        Row(
          children: [
            Expanded(
              child: widget.extraKey != null
                  ? _buildExtraKey(t, widget.extraKey!)
                  : const SizedBox.shrink(),
            ),
            SizedBox(width: gap),
            Expanded(child: _buildDigitKey(t, _digits[9])),
            SizedBox(width: gap),
            Expanded(
              child: widget.showDeleteKey
                  ? _buildDeleteKey(t, l10n)
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionSidebarGrid(ZNumberKeyboardTokens t, ZLocalizations l10n) {
    final gap = t.keyGap;
    final effectiveConfirmText = widget.confirmText ?? l10n.actionConfirm;
    final confirmInteractive =
        !widget.confirmDisabled && !widget.confirmLoading;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 3,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var row = 0; row < 3; row++) ...[
                  if (row > 0) SizedBox(height: gap),
                  Row(
                    children: [
                      Expanded(child: _buildDigitKey(t, _digits[row * 3])),
                      SizedBox(width: gap),
                      Expanded(child: _buildDigitKey(t, _digits[row * 3 + 1])),
                      SizedBox(width: gap),
                      Expanded(child: _buildDigitKey(t, _digits[row * 3 + 2])),
                    ],
                  ),
                ],
                SizedBox(height: gap),
                Row(
                  children: [
                    if (widget.extraKey != null) ...[
                      Expanded(
                        flex: 2,
                        child: _buildDigitKey(t, _digits[9]),
                      ),
                      SizedBox(width: gap),
                      Expanded(
                        flex: 1,
                        child: _buildExtraKey(t, widget.extraKey!),
                      ),
                    ] else
                      Expanded(child: _buildDigitKey(t, _digits[9])),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(width: gap),
          Expanded(
            flex: 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.showDeleteKey) ...[
                  Expanded(
                    flex: 1,
                    child: _buildDeleteKey(t, l10n, fillHeight: true),
                  ),
                  SizedBox(height: gap),
                ],
                Expanded(
                  flex: widget.showDeleteKey ? 3 : 1,
                  child: Semantics(
                    button: true,
                    enabled: confirmInteractive,
                    label: effectiveConfirmText,
                    excludeSemantics: true,
                    child: ZPressable(
                      key: ZNumberKeyboard.confirmKey,
                      disabled: !confirmInteractive,
                      onTap: confirmInteractive ? _handleConfirm : null,
                      normalColor: widget.confirmDisabled
                          ? t.disabledConfirmBg
                          : t.confirmBg,
                      pressedColor: t.confirmPressedBg,
                      borderRadius: BorderRadius.circular(t.keyRadius),
                      minWidth: t.minTouchTarget,
                      minHeight: t.keyMinHeight,
                      semanticButton: false,
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: ZSpacing.s2,
                          ),
                          child: widget.confirmLoading
                              ? SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: t.confirmTextColor,
                                  ),
                                )
                              : Text(
                                  effectiveConfirmText,
                                  maxLines: 2,
                                  textAlign: TextAlign.center,
                                  overflow: TextOverflow.ellipsis,
                                  textHeightBehavior:
                                      ZTextStyles.defaultTextHeightBehavior,
                                  style: ZTextStyles.body.copyWith(
                                    color: widget.confirmDisabled
                                        ? t.disabledConfirmTextColor
                                        : t.confirmTextColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDigitKey(ZNumberKeyboardTokens t, String digit) {
    return ZPressable(
      key: ZNumberKeyboard.digitKey(digit),
      onTap: () => _handleInput(digit),
      normalColor: t.keyBg,
      pressedColor: t.keyPressedBg,
      borderRadius: BorderRadius.circular(t.keyRadius),
      minWidth: t.minTouchTarget,
      minHeight: t.keyMinHeight,
      semanticButton: true,
      semanticLabel: digit,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: ZSpacing.s1),
          child: Text(
            digit,
            textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
            style: ZTextStyles.pageTitle.copyWith(
              color: t.keyTextColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExtraKey(ZNumberKeyboardTokens t, String label) {
    return ZPressable(
      key: ZNumberKeyboard.extraKeyWidgetKey,
      onTap: () => _handleInput(label),
      normalColor: t.actionKeyBg,
      pressedColor: t.keyPressedBg,
      borderRadius: BorderRadius.circular(t.keyRadius),
      minWidth: t.minTouchTarget,
      minHeight: t.keyMinHeight,
      semanticButton: true,
      semanticLabel: label,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: ZSpacing.s1),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
            style: ZTextStyles.pageTitle.copyWith(
              color: t.keyTextColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDeleteKey(
    ZNumberKeyboardTokens t,
    ZLocalizations l10n, {
    bool fillHeight = false,
  }) {
    return ZPressable(
      key: ZNumberKeyboard.deleteKey,
      onTap: _handleDelete,
      normalColor: t.actionKeyBg,
      pressedColor: t.keyPressedBg,
      borderRadius: BorderRadius.circular(t.keyRadius),
      minWidth: t.minTouchTarget,
      minHeight: t.keyMinHeight,
      semanticButton: true,
      semanticLabel: l10n.keyboardDelete,
      child: Center(
        heightFactor: fillHeight ? null : 1,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: ZSpacing.s2),
          child: Icon(
            Icons.backspace_outlined,
            size: 22,
            color: t.keyTextColor,
          ),
        ),
      ),
    );
  }
}
