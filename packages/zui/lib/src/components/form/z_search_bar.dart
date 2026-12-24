import 'package:flutter/material.dart';

import '../../core/l10n/z_locale_controller.dart';
import '../../core/theme/theme.dart';
import '../../internal/z_pressable.dart';

/// 搜索框圆角形态。
enum ZSearchBarShape { pill, rounded }

/// 搜索框背景层级。
enum ZSearchBarSurface { page, elevated }

/// 跨端通用搜索栏（1A 轻盈密度 + 2B 三端统一按压反馈）。
/// 支持两种模式：
/// - 实时输入模式（默认）：管理 `controller`/`focusNode`、聚焦高亮描边、清除按钮与取消按钮
/// - 只读触发模式（`readOnly: true` + `onTap != null`）：作为跳转搜索页的轻量入口
/// 仅引用组件层 tokens（`context.zTokens.searchBar`）。
class ZSearchBar extends StatefulWidget {
  const ZSearchBar({
    super.key,
    this.controller,
    this.focusNode,
    this.initialValue,
    this.placeholder,
    this.leading,
    this.prefix,
    this.suffix,
    this.actionText,
    this.showCancel = false,
    this.showCancelOnFocus = false,
    this.cancelText,
    this.shape = ZSearchBarShape.pill,
    this.surface = ZSearchBarSurface.page,
    this.clearable = true,
    this.readOnly = false,
    this.disabled = false,
    this.loading = false,
    this.autofocus = false,
    this.maxLength,
    this.textInputAction = TextInputAction.search,
    this.onChanged,
    this.onSubmitted,
    this.onClear,
    this.onCancel,
    this.onActionTap,
    this.onTap,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? initialValue;
  final String? placeholder;
  final Widget? leading;
  final Widget? prefix;
  final Widget? suffix;
  final String? actionText;
  final bool showCancel;
  final bool showCancelOnFocus;
  final String? cancelText;
  final ZSearchBarShape shape;
  final ZSearchBarSurface surface;
  final bool clearable;
  final bool readOnly;
  final bool disabled;
  final bool loading;
  final bool autofocus;
  final int? maxLength;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onClear;
  final VoidCallback? onCancel;
  final VoidCallback? onActionTap;
  final VoidCallback? onTap;

  static const Key clearButtonKey =
      ValueKey<String>('z_search_bar_clear_button');
  static const Key cancelButtonKey =
      ValueKey<String>('z_search_bar_cancel_button');
  static const Key actionButtonKey =
      ValueKey<String>('z_search_bar_action_button');
  static const Key triggerKey = ValueKey<String>('z_search_bar_trigger');

  @override
  State<ZSearchBar> createState() => _ZSearchBarState();
}

class _ZSearchBarState extends State<ZSearchBar> {
  TextEditingController? _ownedController;
  FocusNode? _ownedFocusNode;
  bool _focused = false;

  TextEditingController get _effectiveController =>
      widget.controller ??
      (_ownedController ??=
          TextEditingController(text: widget.initialValue ?? ''));

  FocusNode get _effectiveFocusNode =>
      widget.focusNode ?? (_ownedFocusNode ??= FocusNode());

  bool get _hasText => _effectiveController.text.isNotEmpty;

  bool get _isTriggerMode => widget.readOnly && widget.onTap != null;

  @override
  void initState() {
    super.initState();
    _effectiveController.addListener(_handleControllerChanged);
    _effectiveFocusNode.addListener(_handleFocusChanged);
    _focused = _effectiveFocusNode.hasFocus;
  }

  @override
  void didUpdateWidget(ZSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller?.removeListener(_handleControllerChanged);
      if (widget.controller != null) {
        _ownedController?.removeListener(_handleControllerChanged);
        _ownedController?.dispose();
        _ownedController = null;
        widget.controller!.addListener(_handleControllerChanged);
      } else {
        _ownedController ??=
            TextEditingController(text: widget.initialValue ?? '');
        _ownedController!.addListener(_handleControllerChanged);
      }
    }

    if (widget.focusNode != oldWidget.focusNode) {
      oldWidget.focusNode?.removeListener(_handleFocusChanged);
      if (widget.focusNode != null) {
        _ownedFocusNode?.removeListener(_handleFocusChanged);
        _ownedFocusNode?.dispose();
        _ownedFocusNode = null;
        widget.focusNode!.addListener(_handleFocusChanged);
      } else {
        _ownedFocusNode ??= FocusNode();
        _ownedFocusNode!.addListener(_handleFocusChanged);
      }
      _focused = _effectiveFocusNode.hasFocus;
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_handleControllerChanged);
    _ownedController?.removeListener(_handleControllerChanged);
    _ownedController?.dispose();
    widget.focusNode?.removeListener(_handleFocusChanged);
    _ownedFocusNode?.removeListener(_handleFocusChanged);
    _ownedFocusNode?.dispose();
    super.dispose();
  }

  void _handleControllerChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _handleFocusChanged() {
    final hasFocus = _effectiveFocusNode.hasFocus;
    if (hasFocus != _focused && mounted) {
      setState(() => _focused = hasFocus);
    }
  }

  void _handleClear() {
    _effectiveController.clear();
    widget.onChanged?.call('');
    widget.onClear?.call();
  }

  void _handleCancel() {
    _effectiveFocusNode.unfocus();
    widget.onCancel?.call();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.searchBar;
    final l10n = context.zL10n;
    final effectivePlaceholder = widget.placeholder ?? l10n.searchPlaceholder;
    final effectiveCancelText = widget.cancelText ?? l10n.actionCancel;
    final radius = BorderRadius.circular(
      widget.shape == ZSearchBarShape.pill ? t.radiusPill : t.radiusRounded,
    );
    final fieldBg = widget.disabled
        ? t.disabledBg
        : (widget.surface == ZSearchBarSurface.elevated
            ? t.elevatedFieldBg
            : t.fieldBg);
    final borderColor = _focused && !widget.disabled && !_isTriggerMode
        ? t.focusedBorderColor
        : (widget.surface == ZSearchBarSurface.elevated
            ? t.borderColor
            : Colors.transparent);
    final iconColor = widget.disabled ? t.disabledText : t.iconColor;
    final showClear = widget.clearable &&
        _hasText &&
        !widget.disabled &&
        !widget.readOnly &&
        !widget.loading;
    final reserveClearHeight =
        widget.clearable && !widget.disabled && !widget.readOnly;
    final shouldShowCancel =
        widget.showCancel || (widget.showCancelOnFocus && _focused);
    final shouldShowAction =
        widget.actionText != null && widget.actionText!.isNotEmpty;

    final leadingIcon = widget.prefix ??
        Icon(
          Icons.search,
          size: t.iconSize,
          color: iconColor,
        );

    final fieldInner = AnimatedContainer(
      duration: ZMotion.fast,
      curve: Curves.easeOutCubic,
      constraints: BoxConstraints(minHeight: t.fieldMinHeight),
      decoration: BoxDecoration(
        color: fieldBg,
        borderRadius: radius,
        border: Border.all(
          color: borderColor,
          width: t.borderWidth,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.only(
          left: t.fieldPaddingH,
          right: showClear ? 0 : t.fieldPaddingH,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: reserveClearHeight ? t.minTouchTarget : 0,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              IconTheme(
                data: IconThemeData(size: t.iconSize, color: iconColor),
                child: leadingIcon,
              ),
              SizedBox(width: t.gap),
              Expanded(
                child: _isTriggerMode
                    ? Padding(
                        padding:
                            EdgeInsets.symmetric(vertical: t.fieldPaddingV),
                        child: Text(
                          _hasText
                              ? _effectiveController.text
                              : effectivePlaceholder,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textHeightBehavior:
                              ZTextStyles.defaultTextHeightBehavior,
                          style: ZTextStyles.body.copyWith(
                            color: widget.disabled
                                ? t.disabledText
                                : (_hasText ? t.textColor : t.placeholderColor),
                          ),
                        ),
                      )
                    : TextField(
                        controller: _effectiveController,
                        focusNode: _effectiveFocusNode,
                        enabled: !widget.disabled,
                        readOnly: widget.readOnly,
                        autofocus: widget.autofocus,
                        maxLength: widget.maxLength,
                        maxLines: 1,
                        textInputAction: widget.textInputAction,
                        onChanged: widget.onChanged,
                        onSubmitted: widget.onSubmitted,
                        onTap: widget.onTap,
                        style: ZTextStyles.body.copyWith(
                          color: widget.disabled ? t.disabledText : t.textColor,
                        ),
                        decoration: InputDecoration(
                          isCollapsed: true,
                          isDense: true,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          disabledBorder: InputBorder.none,
                          errorBorder: InputBorder.none,
                          focusedErrorBorder: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            vertical: t.fieldPaddingV,
                          ),
                          counterText: '',
                          hintText: effectivePlaceholder,
                          hintStyle: ZTextStyles.body.copyWith(
                            color: widget.disabled
                                ? t.disabledText
                                : t.placeholderColor,
                          ),
                        ),
                      ),
              ),
              if (widget.loading) ...[
                SizedBox(width: t.gap),
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: t.loadingIndicatorColor,
                  ),
                ),
              ] else if (showClear) ...[
                ZPressable(
                  key: ZSearchBar.clearButtonKey,
                  onTap: _handleClear,
                  minWidth: t.minTouchTarget,
                  minHeight: t.minTouchTarget,
                  pressedOpacity: 0.72,
                  borderRadius: radius,
                  semanticLabel: l10n.actionClear,
                  excludeSemantics: true,
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: Icon(
                      Icons.cancel,
                      size: t.iconSize,
                      color: t.clearIconColor,
                    ),
                  ),
                ),
              ],
              if (widget.suffix != null) ...[
                SizedBox(width: t.gap),
                widget.suffix!,
              ],
            ],
          ),
        ),
      ),
    );

    final fieldWidget = _isTriggerMode
        ? ZPressable(
            key: ZSearchBar.triggerKey,
            disabled: widget.disabled,
            onTap: widget.onTap,
            minHeight: t.minTouchTarget,
            pressedOpacity: 0.80,
            borderRadius: radius,
            semanticLabel:
                _hasText ? _effectiveController.text : effectivePlaceholder,
            excludeSemantics: true,
            child: Center(
              heightFactor: 1,
              child: fieldInner,
            ),
          )
        : fieldInner;

    return ColoredBox(
      color: widget.surface == ZSearchBarSurface.elevated
          ? Colors.transparent
          : t.bg,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: t.barPaddingH,
          vertical: t.barPaddingV,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (widget.leading != null) ...[
              widget.leading!,
              SizedBox(width: t.gap),
            ],
            Expanded(child: fieldWidget),
            if (shouldShowAction) ...[
              SizedBox(width: t.gap),
              ZPressable(
                key: ZSearchBar.actionButtonKey,
                disabled: widget.disabled,
                onTap: widget.onActionTap ??
                    () => widget.onSubmitted?.call(_effectiveController.text),
                minWidth: t.minTouchTarget,
                minHeight: t.minTouchTarget,
                pressedColor: t.pressedBg,
                pressedOpacity: 0.72,
                borderRadius: BorderRadius.circular(ZRadius.sm),
                child: Center(
                  widthFactor: 1,
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: ZSpacing.s1),
                    child: Text(
                      widget.actionText!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                      style: ZTextStyles.body.copyWith(
                        color: widget.disabled
                            ? t.disabledText
                            : t.actionTextColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ],
            if (shouldShowCancel) ...[
              SizedBox(width: t.gap),
              ZPressable(
                key: ZSearchBar.cancelButtonKey,
                disabled: widget.disabled,
                onTap: _handleCancel,
                minWidth: t.minTouchTarget,
                minHeight: t.minTouchTarget,
                pressedColor: t.pressedBg,
                pressedOpacity: 0.72,
                borderRadius: BorderRadius.circular(ZRadius.sm),
                child: Center(
                  widthFactor: 1,
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: ZSpacing.s1),
                    child: Text(
                      effectiveCancelText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                      style: ZTextStyles.body.copyWith(
                        color: widget.disabled
                            ? t.disabledText
                            : t.cancelTextColor,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
