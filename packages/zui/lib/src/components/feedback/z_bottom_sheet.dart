import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import '../../../l10n/generated/z_localizations.dart';
import '../../core/l10n/z_locale_controller.dart';
import '../../core/theme/theme.dart';
import '../../internal/z_pressable.dart';

/// 底部弹窗操作项定义（用于 [ZBottomSheet.showActions]）。
class ZBottomSheetAction<T> {
  const ZBottomSheetAction({
    required this.label,
    this.value,
    this.subtitle,
    this.icon,
    this.danger = false,
    this.disabled = false,
    this.loading = false,
    this.onTap,
  });

  final String label;
  final T? value;
  final String? subtitle;
  final Widget? icon;
  final bool danger;
  final bool disabled;
  final bool loading;
  final VoidCallback? onTap;
}

/// 跨端自研底部弹窗容器：
/// - 绕开 Material `showModalBottomSheet` 的平台主题差异（surfaceTint / 默认 9/16 高度限制）
/// - 在 iOS / Android / HarmonyOS 上统一 `ZRadius.lg` 顶部圆角、拖动手柄、遮罩与下拉关闭手势
/// - 智能单一来源底部 inset：键盘弹出时紧贴键盘（无双倍留白），收起时自动适配底部安全区
/// 仅引用组件层 tokens（`context.zTokens.bottomSheet`）。
class ZBottomSheet extends StatelessWidget {
  const ZBottomSheet({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.footer,
    this.leading,
    this.cancelText,
    this.confirmText,
    this.showDragHandle = true,
    this.showCloseButton = true,
    this.showHeaderDivider = false,
    this.useSafeArea = true,
    this.onCancel,
    this.onConfirm,
    this.onClose,
  });

  final Widget child;
  final String? title;
  final String? subtitle;
  final Widget? footer;
  final Widget? leading;
  final String? cancelText;
  final String? confirmText;
  final bool showDragHandle;
  final bool showCloseButton;
  final bool showHeaderDivider;
  final bool useSafeArea;
  final VoidCallback? onCancel;
  final VoidCallback? onConfirm;
  final VoidCallback? onClose;

  static const Key closeButtonKey =
      ValueKey<String>('z_bottom_sheet_close_button');
  static const Key cancelButtonKey =
      ValueKey<String>('z_bottom_sheet_cancel_button');
  static const Key confirmButtonKey =
      ValueKey<String>('z_bottom_sheet_confirm_button');

  /// 弹出自定义内容的底部弹窗。
  static Future<T?> show<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    String? title,
    String? subtitle,
    Widget? footer,
    Widget? leading,
    String? cancelText,
    String? confirmText,
    VoidCallback? onCancel,
    VoidCallback? onConfirm,
    bool showDragHandle = true,
    bool showCloseButton = true,
    bool showHeaderDivider = false,
    bool barrierDismissible = true,
    bool enableDrag = true,
    bool useSafeArea = true,
    bool useRootNavigator = false,
    double? maxHeightFactor,
  }) {
    return showZBottomSheet<T>(
      context: context,
      builder: builder,
      title: title,
      subtitle: subtitle,
      footer: footer,
      leading: leading,
      cancelText: cancelText,
      confirmText: confirmText,
      onCancel: onCancel,
      onConfirm: onConfirm,
      showDragHandle: showDragHandle,
      showCloseButton: showCloseButton,
      showHeaderDivider: showHeaderDivider,
      barrierDismissible: barrierDismissible,
      enableDrag: enableDrag,
      useSafeArea: useSafeArea,
      useRootNavigator: useRootNavigator,
      maxHeightFactor: maxHeightFactor,
    );
  }

  /// 弹出操作菜单底部弹窗（对齐 Vant ActionSheet / AntD Mobile ActionSheet）。
  static Future<T?> showActions<T>({
    required BuildContext context,
    required List<ZBottomSheetAction<T>> actions,
    String? title,
    String? subtitle,
    String? cancelText,
    bool showCancel = true,
    bool barrierDismissible = true,
    bool enableDrag = true,
    bool useSafeArea = true,
    bool useRootNavigator = false,
  }) {
    final effectiveCancelText = cancelText ?? context.zL10n.actionCancel;
    return showZBottomSheet<T>(
      context: context,
      title: title,
      subtitle: subtitle,
      showCloseButton: false,
      barrierDismissible: barrierDismissible,
      enableDrag: enableDrag,
      useSafeArea: useSafeArea,
      useRootNavigator: useRootNavigator,
      builder: (sheetContext) {
        final t = sheetContext.zTokens.bottomSheet;
        return SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < actions.length; i++) ...[
                if (i > 0)
                  SizedBox(
                    height: 1,
                    child: ColoredBox(color: t.dividerColor),
                  ),
                _ZBottomSheetActionTile<T>(
                  action: actions[i],
                  onSelected: () {
                    final action = actions[i];
                    if (action.disabled || action.loading) return;
                    action.onTap?.call();
                    Navigator.of(sheetContext).pop<T>(action.value);
                  },
                ),
              ],
            ],
          ),
        );
      },
      footer: showCancel
          ? Builder(
              builder: (footerContext) {
                final t = footerContext.zTokens.bottomSheet;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: t.cancelGapHeight,
                      child: ColoredBox(color: t.cancelGapBg),
                    ),
                    ZPressable(
                      key: cancelButtonKey,
                      normalColor: t.bg,
                      pressedColor: t.actionPressedBg,
                      minHeight: t.actionMinHeight,
                      onTap: () => Navigator.of(footerContext).maybePop(),
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: t.paddingH,
                            vertical: t.paddingV,
                          ),
                          child: Text(
                            effectiveCancelText,
                            textHeightBehavior:
                                ZTextStyles.defaultTextHeightBehavior,
                            style: ZTextStyles.section.copyWith(
                              color: t.cancelTextColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            )
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return _ZBottomSheetScaffold(
      title: title,
      subtitle: subtitle,
      footer: footer,
      leading: leading,
      cancelText: cancelText,
      confirmText: confirmText,
      showDragHandle: showDragHandle,
      showCloseButton: showCloseButton,
      showHeaderDivider: showHeaderDivider,
      useSafeArea: useSafeArea,
      onCancel: onCancel,
      onConfirm: onConfirm,
      onClose: onClose,
      child: child,
    );
  }
}

/// 顶层函数门面，与 [showZToast] 命名风格保持一致。
Future<T?> showZBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  String? title,
  String? subtitle,
  Widget? footer,
  Widget? leading,
  String? cancelText,
  String? confirmText,
  VoidCallback? onCancel,
  VoidCallback? onConfirm,
  bool showDragHandle = true,
  bool showCloseButton = true,
  bool showHeaderDivider = false,
  bool barrierDismissible = true,
  bool enableDrag = true,
  bool useSafeArea = true,
  bool useRootNavigator = false,
  double? maxHeightFactor,
}) {
  final tokens = context.zTokens;
  final closeLabel = context.zL10n.actionClose;
  return Navigator.of(context, rootNavigator: useRootNavigator).push<T>(
    _ZBottomSheetRoute<T>(
      builder: builder,
      fallbackTokens: tokens,
      closeSemanticLabel: closeLabel,
      title: title,
      subtitle: subtitle,
      footer: footer,
      leading: leading,
      cancelText: cancelText,
      confirmText: confirmText,
      onCancel: onCancel,
      onConfirm: onConfirm,
      showDragHandle: showDragHandle,
      showCloseButton: showCloseButton,
      showHeaderDivider: showHeaderDivider,
      barrierDismissible: barrierDismissible,
      enableDrag: enableDrag,
      useSafeArea: useSafeArea,
      maxHeightFactor: maxHeightFactor,
    ),
  );
}

class _ZBottomSheetScaffold extends StatelessWidget {
  const _ZBottomSheetScaffold({
    required this.child,
    this.title,
    this.subtitle,
    this.footer,
    this.leading,
    this.cancelText,
    this.confirmText,
    this.showDragHandle = true,
    this.showCloseButton = true,
    this.showHeaderDivider = false,
    this.useSafeArea = true,
    this.onCancel,
    this.onConfirm,
    this.onClose,
    this.headerGestureBuilder,
    this.removeContentTopPadding = false,
  });

  final Widget child;
  final String? title;
  final String? subtitle;
  final Widget? footer;
  final Widget? leading;
  final String? cancelText;
  final String? confirmText;
  final bool showDragHandle;
  final bool showCloseButton;
  final bool showHeaderDivider;
  final bool useSafeArea;
  final VoidCallback? onCancel;
  final VoidCallback? onConfirm;
  final VoidCallback? onClose;
  final Widget Function(Widget header)? headerGestureBuilder;
  final bool removeContentTopPadding;

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.bottomSheet;
    final l10n = context.zL10n;
    final mq = MediaQuery.of(context);
    // 键盘弹出时紧贴键盘顶部，避免与 viewPadding.bottom 叠加产生双倍留白；
    // 键盘收起时尊重 iOS / HarmonyOS 底部安全区指示条。
    final bottomInset = mq.viewInsets.bottom > 0
        ? mq.viewInsets.bottom
        : (useSafeArea ? mq.viewPadding.bottom : 0.0);

    final hasHeader = title != null ||
        subtitle != null ||
        leading != null ||
        cancelText != null ||
        confirmText != null ||
        showCloseButton;

    Widget headerRegion = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showDragHandle)
          Padding(
            padding: const EdgeInsets.only(
              top: ZSpacing.s2,
              bottom: ZSpacing.s1,
            ),
            child: Center(
              child: Container(
                width: t.handleWidth,
                height: t.handleHeight,
                decoration: BoxDecoration(
                  color: t.handleColor,
                  borderRadius: BorderRadius.circular(t.handleRadius),
                ),
              ),
            ),
          ),
        if (hasHeader)
          ConstrainedBox(
            constraints: BoxConstraints(minHeight: t.headerMinHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: ZSpacing.s2,
                vertical: ZSpacing.s1,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _buildLeadingSlot(context, t),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: ZSpacing.s2,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          if (title != null)
                            Text(
                              title!,
                              maxLines: 2,
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                              textHeightBehavior:
                                  ZTextStyles.defaultTextHeightBehavior,
                              style: ZTextStyles.section.copyWith(
                                color: t.titleColor,
                              ),
                            ),
                          if (subtitle != null) ...[
                            const SizedBox(height: ZSpacing.s1 / 2),
                            Text(
                              subtitle!,
                              maxLines: 2,
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                              textHeightBehavior:
                                  ZTextStyles.defaultTextHeightBehavior,
                              style: ZTextStyles.caption.copyWith(
                                color: t.subtitleColor,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  _buildTrailingSlot(context, t, l10n),
                ],
              ),
            ),
          ),
      ],
    );

    if (headerGestureBuilder != null) {
      headerRegion = headerGestureBuilder!(headerRegion);
    }

    return Material(
      color: t.bg,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      borderRadius: BorderRadius.vertical(top: Radius.circular(t.radius)),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            headerRegion,
            if (hasHeader && showHeaderDivider)
              SizedBox(
                height: 0.5,
                child: ColoredBox(color: t.dividerColor),
              ),
            Flexible(
              child: (removeContentTopPadding || showDragHandle || hasHeader)
                  ? MediaQuery.removePadding(
                      context: context,
                      removeTop: true,
                      child: child,
                    )
                  : child,
            ),
            if (footer != null) footer!,
          ],
        ),
      ),
    );
  }

  Widget _buildLeadingSlot(BuildContext context, ZBottomSheetTokens t) {
    if (leading != null) return leading!;
    if (cancelText != null) {
      return Semantics(
        button: true,
        label: cancelText,
        excludeSemantics: true,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            key: ZBottomSheet.cancelButtonKey,
            behavior: HitTestBehavior.opaque,
            onTap: onCancel ?? () => Navigator.of(context).maybePop(),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: t.minTouchTarget,
                minHeight: t.minTouchTarget,
              ),
              child: Center(
                widthFactor: 1,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: ZSpacing.s2),
                  child: Text(
                    cancelText!,
                    textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                    style: ZTextStyles.body.copyWith(
                      color: t.cancelTextColor,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
    return SizedBox(width: t.minTouchTarget);
  }

  Widget _buildTrailingSlot(
    BuildContext context,
    ZBottomSheetTokens t,
    ZLocalizations l10n,
  ) {
    if (confirmText != null) {
      return Semantics(
        button: true,
        label: confirmText,
        excludeSemantics: true,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            key: ZBottomSheet.confirmButtonKey,
            behavior: HitTestBehavior.opaque,
            onTap: onConfirm ?? () => Navigator.of(context).maybePop(),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: t.minTouchTarget,
                minHeight: t.minTouchTarget,
              ),
              child: Center(
                widthFactor: 1,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: ZSpacing.s2),
                  child: Text(
                    confirmText!,
                    textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                    style: ZTextStyles.body.copyWith(
                      color: t.confirmTextColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    if (showCloseButton) {
      return Semantics(
        button: true,
        label: l10n.actionClose,
        excludeSemantics: true,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            key: ZBottomSheet.closeButtonKey,
            behavior: HitTestBehavior.opaque,
            onTap: onClose ?? () => Navigator.of(context).maybePop(),
            child: SizedBox(
              width: t.minTouchTarget,
              height: t.minTouchTarget,
              child: Center(
                child: Icon(
                  Icons.close,
                  size: 20,
                  color: t.closeIconColor,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return SizedBox(width: t.minTouchTarget);
  }
}

class _ZBottomSheetActionTile<T> extends StatelessWidget {
  const _ZBottomSheetActionTile({
    required this.action,
    required this.onSelected,
  });

  final ZBottomSheetAction<T> action;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.bottomSheet;
    final isInteractive = !action.disabled && !action.loading;
    final textColor = action.disabled
        ? t.actionDisabledColor
        : (action.danger ? t.actionDangerColor : t.actionTextColor);

    return ZPressable(
      disabled: !isInteractive,
      normalColor: t.bg,
      pressedColor: t.actionPressedBg,
      minHeight: t.actionMinHeight,
      onTap: isInteractive ? onSelected : null,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: t.paddingH,
          vertical: t.paddingV,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (action.loading) ...[
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: textColor,
                ),
              ),
              const SizedBox(width: ZSpacing.s2),
            ] else if (action.icon != null) ...[
              IconTheme(
                data: IconThemeData(size: 18, color: textColor),
                child: action.icon!,
              ),
              const SizedBox(width: ZSpacing.s2),
            ],
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    action.label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                    style: ZTextStyles.section.copyWith(
                      color: textColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (action.subtitle != null &&
                      action.subtitle!.isNotEmpty) ...[
                    const SizedBox(height: ZSpacing.s1 / 2),
                    Text(
                      action.subtitle!,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                      style: ZTextStyles.caption.copyWith(
                        color: action.disabled
                            ? t.actionDisabledColor
                            : t.actionSubtitleColor,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ZBottomSheetRoute<T> extends PopupRoute<T> {
  _ZBottomSheetRoute({
    required this.builder,
    required this.fallbackTokens,
    required this.closeSemanticLabel,
    this.title,
    this.subtitle,
    this.footer,
    this.leading,
    this.cancelText,
    this.confirmText,
    this.onCancel,
    this.onConfirm,
    this.showDragHandle = true,
    this.showCloseButton = true,
    this.showHeaderDivider = false,
    this.barrierDismissible = true,
    this.enableDrag = true,
    this.useSafeArea = true,
    this.maxHeightFactor,
  });

  final WidgetBuilder builder;
  final ZTokens fallbackTokens;
  final String closeSemanticLabel;
  final String? title;
  final String? subtitle;
  final Widget? footer;
  final Widget? leading;
  final String? cancelText;
  final String? confirmText;
  final VoidCallback? onCancel;
  final VoidCallback? onConfirm;
  final bool showDragHandle;
  final bool showCloseButton;
  final bool showHeaderDivider;
  final bool enableDrag;
  final bool useSafeArea;
  final double? maxHeightFactor;

  @override
  final bool barrierDismissible;

  @override
  Color? get barrierColor => fallbackTokens.bottomSheet.scrim;

  @override
  String? get barrierLabel => closeSemanticLabel;

  @override
  Duration get transitionDuration => ZMotion.normal;

  @override
  Duration get reverseTransitionDuration => ZMotion.fast;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final t = context.zTokens.bottomSheet;
    final mq = MediaQuery.of(context);
    final usableHeight =
        (mq.size.height - mq.viewPadding.top).clamp(120.0, double.infinity);
    final effectiveFactor = maxHeightFactor ?? t.maxHeightFactor;
    final maxHeight = math.min(
      usableHeight,
      math.max(usableHeight * effectiveFactor, mq.viewInsets.bottom + 180.0),
    );

    final curvedAnimation = CurvedAnimation(
      parent: animation,
      curve: ZMotion.enterCurve,
      reverseCurve: ZMotion.exitCurve,
    );
    final reducedMotion = ZMotion.isReduced(context);

    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: _ZDraggableSheetHost(
          animation: curvedAnimation,
          reducedMotion: reducedMotion,
          enableDrag: enableDrag,
          dismissProgressThreshold: t.dismissProgressThreshold,
          dismissVelocityThreshold: t.dismissVelocityThreshold,
          childBuilder: (context, wrapHeader) => _ZBottomSheetScaffold(
            title: title,
            subtitle: subtitle,
            footer: footer,
            leading: leading,
            cancelText: cancelText,
            confirmText: confirmText,
            showDragHandle: showDragHandle,
            showCloseButton: showCloseButton,
            showHeaderDivider: showHeaderDivider,
            useSafeArea: useSafeArea,
            onCancel: onCancel,
            onConfirm: onConfirm,
            headerGestureBuilder: enableDrag ? wrapHeader : null,
            removeContentTopPadding: true,
            child: Builder(builder: builder),
          ),
        ),
      ),
    );
  }
}

class _ZDraggableSheetHost extends StatefulWidget {
  const _ZDraggableSheetHost({
    required this.animation,
    required this.reducedMotion,
    required this.enableDrag,
    required this.dismissProgressThreshold,
    required this.dismissVelocityThreshold,
    required this.childBuilder,
  });

  final Animation<double> animation;
  final bool reducedMotion;
  final bool enableDrag;
  final double dismissProgressThreshold;
  final double dismissVelocityThreshold;
  final Widget Function(
    BuildContext context,
    Widget Function(Widget header) wrapHeader,
  ) childBuilder;

  @override
  State<_ZDraggableSheetHost> createState() => _ZDraggableSheetHostState();
}

class _ZDraggableSheetHostState extends State<_ZDraggableSheetHost>
    with SingleTickerProviderStateMixin {
  final GlobalKey _sheetKey = GlobalKey();
  AnimationController? _snapController;
  final ValueNotifier<double> _dragOffset = ValueNotifier<double>(0);

  @override
  void dispose() {
    _snapController
      ?..removeListener(_handleSnapTick)
      ..removeStatusListener(_handleSnapStatus)
      ..dispose();
    _dragOffset.dispose();
    super.dispose();
  }

  AnimationController _ensureSnapController() {
    return _snapController ??= AnimationController.unbounded(vsync: this)
      ..addListener(_handleSnapTick)
      ..addStatusListener(_handleSnapStatus);
  }

  void _handleSnapTick() {
    final controller = _snapController;
    if (controller == null || !mounted) return;
    _dragOffset.value = controller.value.clamp(0.0, double.infinity);
  }

  void _handleSnapStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted) {
      _dragOffset.value = 0.0;
    }
  }

  void _handleDragStart(DragStartDetails details) {
    _snapController?.stop();
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    final nextOffset = _dragOffset.value + details.delta.dy;
    _dragOffset.value = nextOffset < 0 ? 0 : nextOffset;
  }

  void _handleDragEnd(DragEndDetails details) {
    final box = _sheetKey.currentContext?.findRenderObject() as RenderBox?;
    final sheetHeight = (box?.size.height ?? 300).clamp(1.0, double.infinity);
    final velocity = details.primaryVelocity ?? 0;
    final currentOffset = _dragOffset.value;

    final shouldDismiss =
        currentOffset > sheetHeight * widget.dismissProgressThreshold ||
            velocity > widget.dismissVelocityThreshold;

    if (shouldDismiss) {
      Navigator.of(context).maybePop();
      return;
    }

    if (ZMotion.isReduced(context) || currentOffset < 0.5) {
      _snapController?.stop();
      _dragOffset.value = 0.0;
      return;
    }

    final controller = _ensureSnapController()..stop();
    controller.animateWith(
      SpringSimulation(
        ZMotion.of(context).defaultSpatial,
        currentOffset,
        0.0,
        velocity.clamp(-2500.0, 2500.0),
        tolerance: ZMotion.pixelTolerance,
      ),
    );
  }

  Widget _wrapHeader(Widget header) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragStart: _handleDragStart,
      onVerticalDragUpdate: _handleDragUpdate,
      onVerticalDragEnd: _handleDragEnd,
      child: header,
    );
  }

  @override
  Widget build(BuildContext context) {
    final sheetBody = ValueListenableBuilder<double>(
      valueListenable: _dragOffset,
      builder: (context, dragOffset, child) {
        return Transform.translate(
          offset: Offset(0, dragOffset),
          child: child,
        );
      },
      child: KeyedSubtree(
        key: _sheetKey,
        child: widget.childBuilder(context, _wrapHeader),
      ),
    );

    if (widget.reducedMotion) {
      return FadeTransition(
        opacity: widget.animation,
        child: sheetBody,
      );
    }

    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 1),
        end: Offset.zero,
      ).animate(widget.animation),
      child: sheetBody,
    );
  }
}
