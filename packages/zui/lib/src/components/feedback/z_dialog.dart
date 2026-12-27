import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/l10n/z_locale_controller.dart';
import '../../core/theme/theme.dart';
import '../../internal/z_pressable.dart';

/// 对话框按钮排列方式。
enum ZDialogButtonLayout { horizontal, stacked }

/// 跨端自研居中对话框（1A 轻盈留白 + 2B 三端统一按压反馈）。
/// 绕开 Material `AlertDialog` 的平台主题漂移，在 iOS / Android / HarmonyOS 上
/// 保持统一圆角、遮罩、缩放淡入动效与按钮分割线；支持异步提交加载态。
/// 仅引用组件层 tokens（`context.zTokens.dialog`）。
class ZDialog extends StatelessWidget {
  const ZDialog({
    super.key,
    this.title,
    this.message,
    this.content,
    this.errorText,
    this.icon,
    this.confirmText,
    this.cancelText,
    this.showCancel = true,
    this.danger = false,
    this.confirmLoading = false,
    this.buttonLayout = ZDialogButtonLayout.horizontal,
    this.onConfirm,
    this.onCancel,
  });

  final String? title;
  final String? message;
  final Widget? content;
  final String? errorText;
  final Widget? icon;
  final String? confirmText;
  final String? cancelText;
  final bool showCancel;
  final bool danger;
  final bool confirmLoading;
  final ZDialogButtonLayout buttonLayout;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;

  static const Key confirmButtonKey =
      ValueKey<String>('z_dialog_confirm_button');
  static const Key cancelButtonKey = ValueKey<String>('z_dialog_cancel_button');
  static const Key errorTextKey = ValueKey<String>('z_dialog_error_text');

  /// 弹出单按钮提示框。
  static Future<void> alert({
    required BuildContext context,
    String? title,
    String? message,
    Widget? content,
    Widget? icon,
    String? confirmText,
    bool barrierDismissible = true,
    bool useRootNavigator = false,
  }) {
    final tokens = context.zTokens;
    final closeLabel = context.zL10n.actionClose;
    return Navigator.of(context, rootNavigator: useRootNavigator).push<void>(
      _ZDialogRoute<void>(
        fallbackTokens: tokens,
        barrierDismissible: barrierDismissible,
        barrierLabel: closeLabel,
        builder: (dialogContext) => ZDialog(
          title: title,
          message: message,
          content: content,
          icon: icon,
          confirmText: confirmText,
          showCancel: false,
          onConfirm: () => Navigator.of(dialogContext).pop(),
        ),
      ),
    );
  }

  /// 弹出双按钮确认框；取消或点击遮罩返回 `false`，确认返回 `true`。
  /// 传入 [onBeforeConfirm] 时自动进入提交加载态，返回 `true` 才关闭对话框；
  /// 若 [onBeforeConfirm] 抛出异常，将交由 [onConfirmError] 处理并在弹窗内展示错误提示。
  /// 当 [barrierDismissible] 未显式指定时，危险确认或异步确认默认禁止点击遮罩关闭。
  static Future<bool> confirm({
    required BuildContext context,
    String? title,
    String? message,
    Widget? content,
    Widget? icon,
    String? confirmText,
    String? cancelText,
    bool danger = false,
    bool? barrierDismissible,
    bool useRootNavigator = false,
    ZDialogButtonLayout buttonLayout = ZDialogButtonLayout.horizontal,
    Future<bool> Function()? onBeforeConfirm,
    String? Function(Object error, StackTrace stackTrace)? onConfirmError,
  }) async {
    final tokens = context.zTokens;
    final closeLabel = context.zL10n.actionClose;
    final effectiveBarrierDismissible =
        barrierDismissible ?? (!danger && onBeforeConfirm == null);
    final result = await Navigator.of(
      context,
      rootNavigator: useRootNavigator,
    ).push<bool>(
      _ZDialogRoute<bool>(
        fallbackTokens: tokens,
        barrierDismissible: effectiveBarrierDismissible,
        barrierLabel: closeLabel,
        builder: (_) => _ZDialogConfirmHost(
          title: title,
          message: message,
          content: content,
          icon: icon,
          confirmText: confirmText,
          cancelText: cancelText,
          danger: danger,
          buttonLayout: buttonLayout,
          onBeforeConfirm: onBeforeConfirm,
          onConfirmError: onConfirmError,
        ),
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.dialog;
    final l10n = context.zL10n;
    final mq = MediaQuery.of(context);
    final availableWidth = math.max(
      0.0,
      mq.size.width - mq.padding.horizontal - mq.viewInsets.horizontal,
    );
    final usableWidth = math.max(0.0, availableWidth - ZSpacing.s6 * 2);
    final effectiveWidth = math.min(
      t.maxWidth,
      math.min(availableWidth, math.max(220.0, usableWidth)),
    );
    final usableHeight = math.max(
      0.0,
      mq.size.height -
          mq.viewInsets.vertical -
          mq.padding.vertical -
          ZSpacing.s6 * 2,
    );
    final effectiveMaxHeight = math.min(
      usableHeight,
      math.max(180.0, mq.size.height * 0.80),
    );
    final effectiveConfirmText = confirmText ?? l10n.actionConfirm;
    final effectiveCancelText = cancelText ?? l10n.actionCancel;
    final confirmColor = danger ? t.dangerTextColor : t.confirmTextColor;

    final hasError = errorText != null && errorText!.isNotEmpty;
    final hasBody =
        (message != null && message!.isNotEmpty) || content != null || hasError;

    final confirmBtn = ZPressable(
      key: confirmButtonKey,
      disabled: confirmLoading,
      normalColor: t.bg,
      pressedColor: t.pressedBg,
      minHeight: t.buttonMinHeight,
      onTap: confirmLoading ? null : onConfirm,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ZSpacing.s3,
            vertical: ZSpacing.s2,
          ),
          child: confirmLoading
              ? SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: confirmColor,
                  ),
                )
              : Text(
                  effectiveConfirmText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                  style: ZTextStyles.section.copyWith(
                    color: confirmColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
      ),
    );

    final cancelBtn = ZPressable(
      key: cancelButtonKey,
      disabled: confirmLoading,
      normalColor: t.bg,
      pressedColor: t.pressedBg,
      minHeight: t.buttonMinHeight,
      onTap: confirmLoading ? null : onCancel,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ZSpacing.s3,
            vertical: ZSpacing.s2,
          ),
          child: Text(
            effectiveCancelText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
            style: ZTextStyles.section.copyWith(
              color: t.cancelTextColor,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ),
    );

    Widget actions;
    if (!showCancel) {
      actions = confirmBtn;
    } else if (buttonLayout == ZDialogButtonLayout.stacked) {
      actions = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          confirmBtn,
          SizedBox(
            height: t.dividerWidth,
            child: ColoredBox(color: t.dividerColor),
          ),
          cancelBtn,
        ],
      );
    } else {
      actions = IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: cancelBtn),
            SizedBox(
              width: t.dividerWidth,
              child: ColoredBox(color: t.dividerColor),
            ),
            Expanded(child: confirmBtn),
          ],
        ),
      );
    }

    return AnimatedPadding(
      padding: mq.viewInsets,
      duration: ZMotion.duration(context, (m) => m.fast),
      curve: ZMotion.curve(context, (m) => m.effects),
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: effectiveWidth,
              minWidth: math.min(260.0, effectiveWidth),
              maxHeight: effectiveMaxHeight,
            ),
            child: Material(
              color: t.bg,
              elevation: 0,
              surfaceTintColor: Colors.transparent,
              borderRadius: BorderRadius.circular(t.radius),
              clipBehavior: Clip.antiAlias,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Flexible(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(
                        horizontal: t.paddingH,
                        vertical: t.paddingV,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          if (icon != null) ...[
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: danger ? t.dangerIconBg : t.iconBg,
                                shape: BoxShape.circle,
                              ),
                              child: SizedBox(
                                width: t.iconContainerSize,
                                height: t.iconContainerSize,
                                child: Center(
                                  child: IconTheme(
                                    data: IconThemeData(
                                      size: t.iconSize,
                                      color: danger
                                          ? t.dangerIconColor
                                          : t.iconColor,
                                    ),
                                    child: icon!,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: ZSpacing.s3),
                          ],
                          if (title != null && title!.isNotEmpty)
                            Text(
                              title!,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textHeightBehavior:
                                  ZTextStyles.defaultTextHeightBehavior,
                              style: ZTextStyles.section.copyWith(
                                color: t.titleColor,
                              ),
                            ),
                          if (title != null && title!.isNotEmpty && hasBody)
                            const SizedBox(height: ZSpacing.s2),
                          if (message != null && message!.isNotEmpty)
                            Text(
                              message!,
                              textAlign: TextAlign.center,
                              textHeightBehavior:
                                  ZTextStyles.defaultTextHeightBehavior,
                              style: ZTextStyles.body.copyWith(
                                color: t.messageColor,
                              ),
                            ),
                          if (content != null) ...[
                            if (message != null && message!.isNotEmpty)
                              const SizedBox(height: ZSpacing.s3),
                            content!,
                          ],
                          if (hasError) ...[
                            if ((message != null && message!.isNotEmpty) ||
                                content != null)
                              const SizedBox(height: ZSpacing.s2),
                            Semantics(
                              liveRegion: true,
                              child: Text(
                                errorText!,
                                key: errorTextKey,
                                textAlign: TextAlign.center,
                                textHeightBehavior:
                                    ZTextStyles.defaultTextHeightBehavior,
                                style: ZTextStyles.caption.copyWith(
                                  color: t.dangerTextColor,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    height: t.dividerWidth,
                    child: ColoredBox(color: t.dividerColor),
                  ),
                  actions,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ZDialogConfirmHost extends StatefulWidget {
  const _ZDialogConfirmHost({
    this.title,
    this.message,
    this.content,
    this.icon,
    this.confirmText,
    this.cancelText,
    this.danger = false,
    this.buttonLayout = ZDialogButtonLayout.horizontal,
    this.onBeforeConfirm,
    this.onConfirmError,
  });

  final String? title;
  final String? message;
  final Widget? content;
  final Widget? icon;
  final String? confirmText;
  final String? cancelText;
  final bool danger;
  final ZDialogButtonLayout buttonLayout;
  final Future<bool> Function()? onBeforeConfirm;
  final String? Function(Object error, StackTrace stackTrace)? onConfirmError;

  @override
  State<_ZDialogConfirmHost> createState() => _ZDialogConfirmHostState();
}

class _ZDialogConfirmHostState extends State<_ZDialogConfirmHost> {
  bool _loading = false;
  String? _errorText;

  String _defaultConfirmErrorText(BuildContext context) {
    return context.zL10n.localeName.startsWith('en')
        ? 'Operation failed, please try again'
        : '操作失败，请重试';
  }

  Future<void> _handleConfirm() async {
    if (_loading) return;
    final guard = widget.onBeforeConfirm;
    if (guard == null) {
      Navigator.of(context).pop(true);
      return;
    }

    setState(() {
      _loading = true;
      _errorText = null;
    });
    var shouldClose = false;
    String? nextError;
    try {
      shouldClose = await guard();
    } catch (error, stackTrace) {
      final onConfirmError = widget.onConfirmError;
      if (onConfirmError != null) {
        final message = onConfirmError(error, stackTrace);
        nextError = (message != null && message.isNotEmpty) ? message : null;
      } else if (mounted) {
        nextError = _defaultConfirmErrorText(context);
      }
    } finally {
      if (mounted && !shouldClose) {
        setState(() {
          _loading = false;
          _errorText = nextError;
        });
      }
    }
    if (mounted && shouldClose) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_loading,
      child: ZDialog(
        title: widget.title,
        message: widget.message,
        content: widget.content,
        errorText: _errorText,
        icon: widget.icon,
        confirmText: widget.confirmText,
        cancelText: widget.cancelText,
        danger: widget.danger,
        confirmLoading: _loading,
        buttonLayout: widget.buttonLayout,
        onCancel: _loading ? null : () => Navigator.of(context).pop(false),
        onConfirm: _handleConfirm,
      ),
    );
  }
}

class _ZDialogRoute<T> extends PopupRoute<T> {
  _ZDialogRoute({
    required this.fallbackTokens,
    required this.barrierDismissible,
    required this.barrierLabel,
    required this.builder,
  });

  final ZTokens fallbackTokens;
  final WidgetBuilder builder;

  @override
  final bool barrierDismissible;

  @override
  final String? barrierLabel;

  @override
  Color? get barrierColor => fallbackTokens.dialog.scrim;

  @override
  Duration get transitionDuration => fallbackTokens.motion.fast;

  @override
  Duration get reverseTransitionDuration => fallbackTokens.motion.exitFast;

  static final Animatable<double> _scaleTween =
      Tween<double>(begin: 0.94, end: 1.0);

  CurvedAnimation? _curvedAnimation;
  Animation<double>? _scaleAnimation;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return Builder(builder: builder);
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final enterCurve = ZMotion.curve(context, (m) => m.enter);
    final exitCurve = ZMotion.curve(context, (m) => m.exit);
    if (_curvedAnimation?.parent != animation) {
      _curvedAnimation?.dispose();
      _curvedAnimation = CurvedAnimation(
        parent: animation,
        curve: enterCurve,
        reverseCurve: exitCurve,
      );
      _scaleAnimation = _scaleTween.animate(_curvedAnimation!);
    } else {
      _curvedAnimation!
        ..curve = enterCurve
        ..reverseCurve = exitCurve;
    }
    if (ZMotion.isReduced(context)) {
      return FadeTransition(
        opacity: _curvedAnimation!,
        child: child,
      );
    }
    return FadeTransition(
      opacity: _curvedAnimation!,
      child: ScaleTransition(
        scale: _scaleAnimation!,
        child: child,
      ),
    );
  }

  @override
  void dispose() {
    _curvedAnimation?.dispose();
    _curvedAnimation = null;
    _scaleAnimation = null;
    super.dispose();
  }
}
