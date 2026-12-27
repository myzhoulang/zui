import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/z_motion.dart';

/// 锚定浮层的首选展开方位。
enum ZOverlayPlacement {
  bottom,
  bottomStart,
  bottomEnd,
  top,
  topStart,
  topEnd,
  left,
  right,
}

/// 锚定浮层的进出场过渡模式。
enum ZOverlayTransition {
  /// 无动画，立即显隐。
  none,

  /// 锚点感知缩放与轻微位移淡入（适用于 Popover / Tooltip）。
  anchoredPop,

  /// 沿展开方向裁切展开与淡入（适用于 DropdownMenu）。
  dropdownReveal,
}

/// 浮层展开期间父级 [Scrollable] 滚动时的联动策略。
enum ZOverlayScrollBehavior {
  /// 跟随锚点重新测量并移动。
  follow,

  /// 滚动时立即收起浮层并触发关闭回调。
  dismiss,

  /// 不响应滚动变化。
  none,
}

/// [ZAnchoredOverlay] 的控制器，封装底层 [OverlayPortalController]。
///
/// 支持在组件挂载前/卸载后安全重复调用 [show]、[hide] 与 [toggle]。
class ZAnchoredOverlayController extends ChangeNotifier {
  final OverlayPortalController _portalController = OverlayPortalController();
  bool _isShowing = false;
  bool _attached = false;

  /// 当前浮层是否处于显示状态。
  bool get isShowing => _isShowing;

  void _attach() {
    _attached = true;
  }

  void _detach() {
    if (_attached && _portalController.isShowing) {
      _portalController.hide();
    }
    _attached = false;
  }

  /// 显示浮层；已显示时为空操作。
  void show() {
    if (_isShowing) return;
    _isShowing = true;
    notifyListeners();
  }

  /// 隐藏浮层；已隐藏时为空操作。
  void hide() {
    if (!_isShowing) return;
    _isShowing = false;
    notifyListeners();
  }

  /// 切换浮层显隐状态。
  void toggle() {
    if (_isShowing) {
      hide();
    } else {
      show();
    }
  }

  @override
  void dispose() {
    if (_attached && _portalController.isShowing) {
      _portalController.hide();
    }
    _attached = false;
    _isShowing = false;
    super.dispose();
  }
}

/// 传给浮层内容与遮罩构建器的当前几何测量快照。
@immutable
class ZAnchoredOverlayMetrics {
  const ZAnchoredOverlayMetrics({
    required this.anchorRect,
    required this.overlaySize,
    required this.safeInsets,
    required this.resolvedPlacement,
    required this.maxWidth,
    required this.maxHeight,
  });

  final Rect anchorRect;
  final Size overlaySize;
  final EdgeInsets safeInsets;
  final ZOverlayPlacement resolvedPlacement;
  final double maxWidth;
  final double maxHeight;
}

/// 浮层与锚点之间的方位碰撞求解器：当首选方向空间不足且对侧空间更大时自动翻转。
@visibleForTesting
ZOverlayPlacement resolveAnchoredPlacement({
  required ZOverlayPlacement preferred,
  required Rect anchorRect,
  required Size overlaySize,
  required EdgeInsets safeInsets,
  required double offset,
  required bool allowFlip,
  double minPreferredExtent = 80.0,
}) {
  if (!allowFlip) return preferred;

  final availBottom =
      (overlaySize.height - safeInsets.bottom - anchorRect.bottom - offset)
          .clamp(0.0, overlaySize.height);
  final availTop =
      (anchorRect.top - safeInsets.top - offset).clamp(0.0, overlaySize.height);
  final availRight =
      (overlaySize.width - safeInsets.right - anchorRect.right - offset)
          .clamp(0.0, overlaySize.width);
  final availLeft = (anchorRect.left - safeInsets.left - offset)
      .clamp(0.0, overlaySize.width);

  return switch (preferred) {
    ZOverlayPlacement.bottom =>
      (availBottom < minPreferredExtent && availTop > availBottom)
          ? ZOverlayPlacement.top
          : preferred,
    ZOverlayPlacement.bottomStart =>
      (availBottom < minPreferredExtent && availTop > availBottom)
          ? ZOverlayPlacement.topStart
          : preferred,
    ZOverlayPlacement.bottomEnd =>
      (availBottom < minPreferredExtent && availTop > availBottom)
          ? ZOverlayPlacement.topEnd
          : preferred,
    ZOverlayPlacement.top =>
      (availTop < minPreferredExtent && availBottom > availTop)
          ? ZOverlayPlacement.bottom
          : preferred,
    ZOverlayPlacement.topStart =>
      (availTop < minPreferredExtent && availBottom > availTop)
          ? ZOverlayPlacement.bottomStart
          : preferred,
    ZOverlayPlacement.topEnd =>
      (availTop < minPreferredExtent && availBottom > availTop)
          ? ZOverlayPlacement.bottomEnd
          : preferred,
    ZOverlayPlacement.left =>
      (availLeft < minPreferredExtent && availRight > availLeft)
          ? ZOverlayPlacement.right
          : preferred,
    ZOverlayPlacement.right =>
      (availRight < minPreferredExtent && availLeft > availRight)
          ? ZOverlayPlacement.left
          : preferred,
  };
}

bool _isVerticalPlacement(ZOverlayPlacement placement) {
  return switch (placement) {
    ZOverlayPlacement.bottom ||
    ZOverlayPlacement.bottomStart ||
    ZOverlayPlacement.bottomEnd ||
    ZOverlayPlacement.top ||
    ZOverlayPlacement.topStart ||
    ZOverlayPlacement.topEnd =>
      true,
    ZOverlayPlacement.left || ZOverlayPlacement.right => false,
  };
}

Size _computeAvailableExtent({
  required ZOverlayPlacement placement,
  required Rect anchorRect,
  required Size overlaySize,
  required EdgeInsets safeInsets,
  required double offset,
  required bool matchAnchorWidth,
}) {
  final safeWidth =
      math.max(0.0, overlaySize.width - safeInsets.left - safeInsets.right);
  final safeHeight =
      math.max(0.0, overlaySize.height - safeInsets.top - safeInsets.bottom);

  if (_isVerticalPlacement(placement)) {
    final maxWidth =
        matchAnchorWidth ? anchorRect.width.clamp(0.0, safeWidth) : safeWidth;
    final isBottom = placement == ZOverlayPlacement.bottom ||
        placement == ZOverlayPlacement.bottomStart ||
        placement == ZOverlayPlacement.bottomEnd;
    final maxHeight = isBottom
        ? (overlaySize.height - safeInsets.bottom - anchorRect.bottom - offset)
            .clamp(0.0, safeHeight)
        : (anchorRect.top - safeInsets.top - offset).clamp(0.0, safeHeight);
    return Size(maxWidth, maxHeight);
  }

  final maxWidth = placement == ZOverlayPlacement.right
      ? (overlaySize.width - safeInsets.right - anchorRect.right - offset)
          .clamp(0.0, safeWidth)
      : (anchorRect.left - safeInsets.left - offset).clamp(0.0, safeWidth);
  return Size(maxWidth, safeHeight);
}

class _ZAnchoredOverlayLayoutDelegate extends SingleChildLayoutDelegate {
  const _ZAnchoredOverlayLayoutDelegate({
    required this.anchorRect,
    required this.safeInsets,
    required this.placement,
    required this.offset,
    required this.matchAnchorWidth,
    required this.maxWidth,
    required this.maxHeight,
  });

  final Rect anchorRect;
  final EdgeInsets safeInsets;
  final ZOverlayPlacement placement;
  final double offset;
  final bool matchAnchorWidth;
  final double maxWidth;
  final double maxHeight;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final boundedWidth = maxWidth.clamp(0.0, constraints.maxWidth);
    final boundedHeight = maxHeight.clamp(0.0, constraints.maxHeight);
    if (matchAnchorWidth && _isVerticalPlacement(placement)) {
      return BoxConstraints(
        minWidth: boundedWidth,
        maxWidth: boundedWidth,
        minHeight: 0,
        maxHeight: boundedHeight,
      );
    }
    return BoxConstraints(
      maxWidth: boundedWidth,
      maxHeight: boundedHeight,
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final double rawX;
    final double rawY;

    switch (placement) {
      case ZOverlayPlacement.bottom:
        rawX = anchorRect.center.dx - childSize.width / 2;
        rawY = anchorRect.bottom + offset;
      case ZOverlayPlacement.bottomStart:
        rawX = anchorRect.left;
        rawY = anchorRect.bottom + offset;
      case ZOverlayPlacement.bottomEnd:
        rawX = anchorRect.right - childSize.width;
        rawY = anchorRect.bottom + offset;
      case ZOverlayPlacement.top:
        rawX = anchorRect.center.dx - childSize.width / 2;
        rawY = anchorRect.top - offset - childSize.height;
      case ZOverlayPlacement.topStart:
        rawX = anchorRect.left;
        rawY = anchorRect.top - offset - childSize.height;
      case ZOverlayPlacement.topEnd:
        rawX = anchorRect.right - childSize.width;
        rawY = anchorRect.top - offset - childSize.height;
      case ZOverlayPlacement.left:
        rawX = anchorRect.left - offset - childSize.width;
        rawY = anchorRect.center.dy - childSize.height / 2;
      case ZOverlayPlacement.right:
        rawX = anchorRect.right + offset;
        rawY = anchorRect.center.dy - childSize.height / 2;
    }

    final minX = safeInsets.left;
    final maxX =
        math.max(minX, size.width - safeInsets.right - childSize.width);
    final minY = safeInsets.top;
    final maxY =
        math.max(minY, size.height - safeInsets.bottom - childSize.height);

    return Offset(
      rawX.clamp(minX, maxX),
      rawY.clamp(minY, maxY),
    );
  }

  @override
  bool shouldRelayout(_ZAnchoredOverlayLayoutDelegate oldDelegate) {
    return anchorRect != oldDelegate.anchorRect ||
        safeInsets != oldDelegate.safeInsets ||
        placement != oldDelegate.placement ||
        offset != oldDelegate.offset ||
        matchAnchorWidth != oldDelegate.matchAnchorWidth ||
        maxWidth != oldDelegate.maxWidth ||
        maxHeight != oldDelegate.maxHeight;
  }
}

/// 基于 [OverlayPortal] 与 [CustomSingleChildLayout] 的库内统一锚定浮层原语。
///
/// 支持：
/// - 四边自动翻转（flip）与安全区防溢出平移（shift）；
/// - 软键盘 `viewInsets.bottom` 避让；
/// - 父级 `Scrollable` 滚动跟随 / 自动收起；
/// - `Escape` 键与点击外部关闭；
/// - 精确的 `MediaQuery.*Of` 订阅，避免无关属性变动触发整棵树重建。
class ZAnchoredOverlay extends StatefulWidget {
  const ZAnchoredOverlay({
    super.key,
    required this.controller,
    required this.child,
    required this.overlayBuilder,
    this.scrimBuilder,
    this.placement = ZOverlayPlacement.bottomStart,
    this.transition = ZOverlayTransition.anchoredPop,
    this.allowFlip = true,
    this.matchAnchorWidth = false,
    this.offset = 0.0,
    this.viewportMargin = EdgeInsets.zero,
    this.scrollBehavior = ZOverlayScrollBehavior.follow,
    this.avoidKeyboard = true,
    this.dismissOnEsc = true,
    this.dismissOnTapOutside = true,
    this.minPreferredExtent = 80.0,
    this.onDismissed,
  });

  final ZAnchoredOverlayController controller;
  final Widget child;
  final Widget Function(
    BuildContext context,
    ZAnchoredOverlayMetrics metrics,
  ) overlayBuilder;
  final Widget Function(
    BuildContext context,
    ZAnchoredOverlayMetrics metrics,
    VoidCallback dismiss,
  )? scrimBuilder;
  final ZOverlayPlacement placement;
  final ZOverlayTransition transition;
  final bool allowFlip;
  final bool matchAnchorWidth;
  final double offset;
  final EdgeInsets viewportMargin;
  final ZOverlayScrollBehavior scrollBehavior;
  final bool avoidKeyboard;
  final bool dismissOnEsc;
  final bool dismissOnTapOutside;
  final double minPreferredExtent;
  final VoidCallback? onDismissed;

  /// 测试辅助：返回指定 [ZAnchoredOverlay] 当前持有的懒加载过渡控制器（首次显示前为 null）。
  @visibleForTesting
  static AnimationController? debugTransitionControllerOf(
    State<ZAnchoredOverlay> state,
  ) {
    return (state as _ZAnchoredOverlayState)._transitionController;
  }

  @override
  State<ZAnchoredOverlay> createState() => _ZAnchoredOverlayState();
}

class _ZAnchoredOverlayState extends State<ZAnchoredOverlay>
    with SingleTickerProviderStateMixin {
  final GlobalKey _anchorKey = GlobalKey();
  final FocusNode _overlayFocusNode = FocusNode();

  AnimationController? _transitionController;
  CurvedAnimation? _curvedAnimation;
  Curve? _lastEnterCurve;
  Curve? _lastExitCurve;

  Rect? _anchorRect;
  Size? _lastOverlaySize;
  bool _remeasureScheduled = false;
  ScrollPosition? _scrollPosition;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_handleControllerChanged);
    widget.controller._attach();
    if (widget.controller.isShowing) {
      if (!widget.controller._portalController.isShowing) {
        widget.controller._portalController.show();
      }
      _onOverlayShown();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.controller.isShowing) {
      _syncScrollSubscription();
    }
  }

  @override
  void didUpdateWidget(ZAnchoredOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_handleControllerChanged);
      oldWidget.controller._detach();
      widget.controller.addListener(_handleControllerChanged);
      widget.controller._attach();
      if (widget.controller.isShowing) {
        _startShow();
      } else {
        _disposeTransitionImmediately();
        _onOverlayHidden();
      }
    } else if (oldWidget.scrollBehavior != widget.scrollBehavior) {
      if (widget.controller.isShowing) {
        _syncScrollSubscription();
      } else {
        _detachScrollListener();
      }
    }
  }

  @override
  void dispose() {
    _detachScrollListener();
    widget.controller.removeListener(_handleControllerChanged);
    widget.controller._detach();
    _curvedAnimation?.dispose();
    _curvedAnimation = null;
    _transitionController?.removeStatusListener(_handleTransitionStatus);
    _transitionController?.dispose();
    _transitionController = null;
    _overlayFocusNode.dispose();
    super.dispose();
  }

  void _disposeTransitionImmediately() {
    _curvedAnimation?.dispose();
    _curvedAnimation = null;
    _transitionController?.stop();
    if (widget.controller._portalController.isShowing) {
      widget.controller._portalController.hide();
    }
    if (_transitionController != null) {
      _transitionController!.value = 0.0;
    }
  }

  void _handleTransitionStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed && !widget.controller.isShowing) {
      if (widget.controller._portalController.isShowing) {
        widget.controller._portalController.hide();
      }
      _onOverlayHidden();
      if (mounted) {
        setState(() {});
      }
    }
  }

  Duration _resolveEnterDuration(BuildContext context, ZMotionScheme motion) {
    return switch (widget.transition) {
      ZOverlayTransition.none => Duration.zero,
      ZOverlayTransition.anchoredPop => ZMotion.resolve(context, motion.fast),
      ZOverlayTransition.dropdownReveal =>
        ZMotion.resolve(context, motion.normal),
    };
  }

  Duration _resolveExitDuration(BuildContext context, ZMotionScheme motion) {
    if (widget.transition == ZOverlayTransition.none) {
      return Duration.zero;
    }
    return ZMotion.resolve(context, motion.exitFast);
  }

  CurvedAnimation _ensureCurvedAnimation(ZMotionScheme motion) {
    final controller = _transitionController!;
    if (_curvedAnimation == null ||
        _curvedAnimation!.parent != controller ||
        _lastEnterCurve != motion.enter ||
        _lastExitCurve != motion.exit) {
      _curvedAnimation?.dispose();
      _lastEnterCurve = motion.enter;
      _lastExitCurve = motion.exit;
      _curvedAnimation = CurvedAnimation(
        parent: controller,
        curve: motion.enter,
        reverseCurve: motion.exit,
      );
    }
    return _curvedAnimation!;
  }

  void _startShow() {
    final motion = ZMotion.of(context);
    final enterDuration = _resolveEnterDuration(context, motion);
    final exitDuration = _resolveExitDuration(context, motion);

    if (!widget.controller._portalController.isShowing) {
      widget.controller._portalController.show();
    }
    _onOverlayShown();

    if (enterDuration == Duration.zero) {
      if (_transitionController != null) {
        _transitionController!
          ..duration = Duration.zero
          ..reverseDuration = Duration.zero
          ..value = 1.0;
      }
      return;
    }

    final controller = _transitionController ??= AnimationController(
      vsync: this,
      duration: enterDuration,
      reverseDuration: exitDuration,
    )..addStatusListener(_handleTransitionStatus);

    controller
      ..duration = enterDuration
      ..reverseDuration = exitDuration;
    controller.forward();
  }

  void _startHide() {
    final motion = ZMotion.of(context);
    final exitDuration = _resolveExitDuration(context, motion);

    if (widget.transition == ZOverlayTransition.none ||
        _transitionController == null ||
        ZMotion.isReduced(context) ||
        exitDuration == Duration.zero) {
      if (widget.controller._portalController.isShowing) {
        widget.controller._portalController.hide();
      }
      if (_transitionController != null) {
        _transitionController!.value = 0.0;
      }
      _onOverlayHidden();
      return;
    }

    _transitionController!.reverseDuration = exitDuration;
    _transitionController!.reverse();
  }

  void _handleControllerChanged() {
    if (!mounted) return;
    if (widget.controller.isShowing) {
      _startShow();
    } else {
      _startHide();
    }
    setState(() {});
  }

  void _onOverlayShown() {
    _measureAnchor();
    _syncScrollSubscription();
    _scheduleRemeasureAnchor();
    if (widget.dismissOnEsc) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.controller.isShowing) {
          _overlayFocusNode.requestFocus();
        }
      });
    }
  }

  void _onOverlayHidden() {
    _lastOverlaySize = null;
    _detachScrollListener();
  }

  void _dismiss() {
    if (!widget.controller.isShowing) return;
    widget.controller.hide();
    widget.onDismissed?.call();
  }

  void _syncScrollSubscription() {
    final target = widget.scrollBehavior == ZOverlayScrollBehavior.none
        ? null
        : Scrollable.maybeOf(context)?.position;
    if (_scrollPosition == target) return;
    _detachScrollListener();
    _scrollPosition = target;
    _scrollPosition?.addListener(_handleScroll);
  }

  void _detachScrollListener() {
    _scrollPosition?.removeListener(_handleScroll);
    _scrollPosition = null;
  }

  void _handleScroll() {
    if (!mounted || !widget.controller.isShowing) return;
    switch (widget.scrollBehavior) {
      case ZOverlayScrollBehavior.follow:
        _scheduleRemeasureAnchor();
      case ZOverlayScrollBehavior.dismiss:
        _dismiss();
      case ZOverlayScrollBehavior.none:
        break;
    }
  }

  void _measureAnchor() {
    final box = _anchorKey.currentContext?.findRenderObject() as RenderBox?;
    if (box != null && box.hasSize && box.attached) {
      final overlayRender =
          Overlay.maybeOf(context)?.context.findRenderObject();
      final origin = box.localToGlobal(
        Offset.zero,
        ancestor: overlayRender,
      );
      _anchorRect = origin & box.size;
    }
  }

  void _scheduleRemeasureAnchor() {
    if (_remeasureScheduled || !widget.controller.isShowing) return;
    _remeasureScheduled = true;
    WidgetsBinding.instance.scheduleFrame();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _remeasureScheduled = false;
      if (!mounted || !widget.controller.isShowing) return;
      final prev = _anchorRect;
      _measureAnchor();
      if (_anchorRect != prev) {
        setState(() {});
      }
    });
  }

  Alignment _originAlignmentFor(ZOverlayPlacement placement) {
    return switch (placement) {
      ZOverlayPlacement.bottom => Alignment.topCenter,
      ZOverlayPlacement.bottomStart => Alignment.topLeft,
      ZOverlayPlacement.bottomEnd => Alignment.topRight,
      ZOverlayPlacement.top => Alignment.bottomCenter,
      ZOverlayPlacement.topStart => Alignment.bottomLeft,
      ZOverlayPlacement.topEnd => Alignment.bottomRight,
      ZOverlayPlacement.left => Alignment.centerRight,
      ZOverlayPlacement.right => Alignment.centerLeft,
    };
  }

  Offset _slideOffsetFor(ZOverlayPlacement placement) {
    return switch (placement) {
      ZOverlayPlacement.bottom ||
      ZOverlayPlacement.bottomStart ||
      ZOverlayPlacement.bottomEnd =>
        const Offset(0, -4),
      ZOverlayPlacement.top ||
      ZOverlayPlacement.topStart ||
      ZOverlayPlacement.topEnd =>
        const Offset(0, 4),
      ZOverlayPlacement.left => const Offset(4, 0),
      ZOverlayPlacement.right => const Offset(-4, 0),
    };
  }

  Widget _wrapOverlayTransition(
    BuildContext context,
    Widget child,
    ZOverlayPlacement resolvedPlacement,
    ZMotionScheme motion,
  ) {
    if (_transitionController == null ||
        widget.transition == ZOverlayTransition.none ||
        ZMotion.isReduced(context)) {
      return child;
    }

    final curved = _ensureCurvedAnimation(motion);
    return switch (widget.transition) {
      ZOverlayTransition.none => child,
      ZOverlayTransition.anchoredPop => FadeTransition(
          opacity: curved,
          child: AnimatedBuilder(
            animation: curved,
            child: child,
            builder: (context, inner) {
              final t = curved.value;
              final origin = _originAlignmentFor(resolvedPlacement);
              final slideStart = _slideOffsetFor(resolvedPlacement);
              return Transform.translate(
                offset: slideStart * (1.0 - t),
                child: Transform.scale(
                  scale: 0.92 + 0.08 * t,
                  alignment: origin,
                  child: inner,
                ),
              );
            },
          ),
        ),
      ZOverlayTransition.dropdownReveal => FadeTransition(
          opacity: curved,
          child: AnimatedBuilder(
            animation: curved,
            child: child,
            builder: (context, inner) {
              final isTop = resolvedPlacement == ZOverlayPlacement.top ||
                  resolvedPlacement == ZOverlayPlacement.topStart ||
                  resolvedPlacement == ZOverlayPlacement.topEnd;
              return ClipRect(
                child: Align(
                  alignment:
                      isTop ? Alignment.bottomCenter : Alignment.topCenter,
                  heightFactor: curved.value.clamp(0.0, 1.0),
                  child: inner,
                ),
              );
            },
          ),
        ),
    };
  }

  Widget _buildOverlay(BuildContext overlayContext) {
    final isTransitioning = _transitionController?.isAnimating ?? false;
    if (!widget.controller.isShowing && !isTransitioning) {
      return const SizedBox.shrink();
    }

    final motion = ZMotion.of(overlayContext);
    final mqSize = MediaQuery.sizeOf(overlayContext);
    final mqPadding = MediaQuery.paddingOf(overlayContext);
    final mqViewInsets = widget.avoidKeyboard
        ? MediaQuery.viewInsetsOf(overlayContext)
        : EdgeInsets.zero;

    final safeInsets = EdgeInsets.fromLTRB(
      mqPadding.left + widget.viewportMargin.left,
      mqPadding.top + widget.viewportMargin.top,
      mqPadding.right + widget.viewportMargin.right,
      math.max(mqPadding.bottom, mqViewInsets.bottom) +
          widget.viewportMargin.bottom,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final overlayWidth =
            (constraints.hasBoundedWidth && constraints.maxWidth > 0)
                ? constraints.maxWidth
                : mqSize.width;
        final overlayHeight =
            (constraints.hasBoundedHeight && constraints.maxHeight > 0)
                ? constraints.maxHeight
                : mqSize.height;
        final overlaySize = Size(overlayWidth, overlayHeight);

        if (_lastOverlaySize != overlaySize) {
          _lastOverlaySize = overlaySize;
          _scheduleRemeasureAnchor();
        }

        final rect = _anchorRect ??
            Rect.fromLTWH(
              safeInsets.left,
              safeInsets.top,
              overlayWidth,
              0,
            );

        final resolvedPlacement = resolveAnchoredPlacement(
          preferred: widget.placement,
          anchorRect: rect,
          overlaySize: overlaySize,
          safeInsets: safeInsets,
          offset: widget.offset,
          allowFlip: widget.allowFlip,
          minPreferredExtent: widget.minPreferredExtent,
        );

        final extent = _computeAvailableExtent(
          placement: resolvedPlacement,
          anchorRect: rect,
          overlaySize: overlaySize,
          safeInsets: safeInsets,
          offset: widget.offset,
          matchAnchorWidth: widget.matchAnchorWidth,
        );

        final metrics = ZAnchoredOverlayMetrics(
          anchorRect: rect,
          overlaySize: overlaySize,
          safeInsets: safeInsets,
          resolvedPlacement: resolvedPlacement,
          maxWidth: extent.width,
          maxHeight: extent.height,
        );

        final scrimChild = widget.scrimBuilder != null
            ? (_transitionController != null &&
                    widget.transition != ZOverlayTransition.none &&
                    !ZMotion.isReduced(context)
                ? Positioned.fill(
                    child: FadeTransition(
                      opacity: _ensureCurvedAnimation(motion),
                      child: Stack(
                        children: [
                          widget.scrimBuilder!(context, metrics, _dismiss),
                        ],
                      ),
                    ),
                  )
                : widget.scrimBuilder!(context, metrics, _dismiss))
            : (widget.dismissOnTapOutside
                ? Positioned.fill(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _dismiss,
                      child: const SizedBox.expand(),
                    ),
                  )
                : null);

        final overlayContent = _wrapOverlayTransition(
          context,
          widget.overlayBuilder(context, metrics),
          resolvedPlacement,
          motion,
        );

        final stack = IgnorePointer(
          ignoring: !widget.controller.isShowing,
          child: Stack(
            children: [
              if (scrimChild != null) scrimChild,
              CustomSingleChildLayout(
                delegate: _ZAnchoredOverlayLayoutDelegate(
                  anchorRect: rect,
                  safeInsets: safeInsets,
                  placement: resolvedPlacement,
                  offset: widget.offset,
                  matchAnchorWidth: widget.matchAnchorWidth,
                  maxWidth: extent.width,
                  maxHeight: extent.height,
                ),
                child: overlayContent,
              ),
            ],
          ),
        );

        if (!widget.dismissOnEsc) {
          return stack;
        }

        return CallbackShortcuts(
          bindings: <ShortcutActivator, VoidCallback>{
            const SingleActivator(LogicalKeyboardKey.escape): _dismiss,
          },
          child: Focus(
            focusNode: _overlayFocusNode,
            autofocus: true,
            child: stack,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return OverlayPortal(
      controller: widget.controller._portalController,
      overlayChildBuilder: _buildOverlay,
      child: NotificationListener<SizeChangedLayoutNotification>(
        onNotification: (_) {
          _scheduleRemeasureAnchor();
          return false;
        },
        child: SizeChangedLayoutNotifier(
          key: _anchorKey,
          child: widget.child,
        ),
      ),
    );
  }
}
