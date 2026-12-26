import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import '../../internal/z_anchored_overlay.dart';
import '../../internal/z_pressable.dart';

export '../../internal/z_anchored_overlay.dart' show ZOverlayPlacement;

/// [ZPopover] 视觉主题。
enum ZPopoverTheme {
  light,
  dark,
}

/// [ZPopover] 内置动作项定义。
class ZPopoverAction {
  const ZPopoverAction({
    required this.text,
    this.icon,
    this.disabled = false,
    this.onTap,
  });

  final String text;
  final Widget? icon;
  final bool disabled;
  final VoidCallback? onTap;
}

/// [ZPopover] 控制器。
class ZPopoverController extends ChangeNotifier {
  bool _isShowing = false;

  bool get isShowing => _isShowing;

  void show() {
    if (_isShowing) return;
    _isShowing = true;
    notifyListeners();
  }

  void hide() {
    if (!_isShowing) return;
    _isShowing = false;
    notifyListeners();
  }

  void toggle() {
    if (_isShowing) {
      hide();
    } else {
      show();
    }
  }
}

/// 基于 [ZAnchoredOverlay] 的锚定气泡弹出框。
///
/// 支持内置动作列表 [actions] 或自定义 [contentBuilder] 插槽，
/// 提供浅色/深色主题、自动翻转防溢出与方向箭头。
class ZPopover extends StatefulWidget {
  const ZPopover({
    super.key,
    required this.child,
    this.actions,
    this.contentBuilder,
    this.controller,
    this.placement = ZOverlayPlacement.bottom,
    this.theme = ZPopoverTheme.light,
    this.showArrow = true,
    this.dismissOnTapOutside = true,
    this.triggerOnTap = true,
    this.offset = 8.0,
    this.onSelect,
    this.onDismissed,
  }) : assert(
          actions != null || contentBuilder != null,
          'ZPopover requires either actions or contentBuilder.',
        );

  final Widget child;
  final List<ZPopoverAction>? actions;
  final Widget Function(BuildContext context, VoidCallback close)?
      contentBuilder;
  final ZPopoverController? controller;
  final ZOverlayPlacement placement;
  final ZPopoverTheme theme;
  final bool showArrow;
  final bool dismissOnTapOutside;
  final bool triggerOnTap;
  final double offset;
  final ValueChanged<int>? onSelect;
  final VoidCallback? onDismissed;

  static const Key triggerKey = ValueKey<String>('z_popover_trigger');
  static const Key contentKey = ValueKey<String>('z_popover_content');
  static Key actionKey(int index) =>
      ValueKey<String>('z_popover_action_$index');

  @override
  State<ZPopover> createState() => _ZPopoverState();
}

class _ZPopoverState extends State<ZPopover> {
  final ZAnchoredOverlayController _overlayController =
      ZAnchoredOverlayController();
  ZPopoverController? _internalController;
  bool _syncing = false;

  ZPopoverController get _effectiveController =>
      widget.controller ?? (_internalController ??= ZPopoverController());

  @override
  void initState() {
    super.initState();
    _effectiveController.addListener(_handleControllerChanged);
    if (_effectiveController.isShowing) {
      _overlayController.show();
    }
  }

  @override
  void didUpdateWidget(ZPopover oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldController = oldWidget.controller ?? _internalController;
    final newController = widget.controller ?? _internalController;
    if (oldController != newController) {
      oldController?.removeListener(_handleControllerChanged);
      final target = _effectiveController;
      target.addListener(_handleControllerChanged);
      _syncOverlayFromController(target);
    }
  }

  @override
  void dispose() {
    (widget.controller ?? _internalController)
        ?.removeListener(_handleControllerChanged);
    _internalController?.dispose();
    _overlayController.dispose();
    super.dispose();
  }

  void _handleControllerChanged() {
    if (_syncing || !mounted) return;
    _syncOverlayFromController(_effectiveController);
  }

  void _syncOverlayFromController(ZPopoverController controller) {
    if (controller.isShowing) {
      _overlayController.show();
    } else {
      _overlayController.hide();
    }
  }

  void _close({bool notifyDismissed = false}) {
    final wasShowing =
        _overlayController.isShowing || _effectiveController.isShowing;
    _syncing = true;
    try {
      _overlayController.hide();
      _effectiveController.hide();
    } finally {
      _syncing = false;
    }
    if (notifyDismissed && wasShowing) {
      widget.onDismissed?.call();
    }
  }

  void _handleOverlayDismissed() {
    if (_syncing) return;
    _syncing = true;
    try {
      _effectiveController.hide();
    } finally {
      _syncing = false;
    }
    widget.onDismissed?.call();
  }

  void _handleTriggerTap() {
    if (!widget.triggerOnTap) return;
    final controller = _effectiveController;
    if (controller.isShowing) {
      _close(notifyDismissed: true);
    } else {
      controller.show();
    }
  }

  void _handleSelectAction(int index, ZPopoverAction action) {
    if (action.disabled) return;
    _close();
    action.onTap?.call();
    widget.onSelect?.call(index);
  }

  @override
  Widget build(BuildContext context) {
    final trigger = widget.triggerOnTap
        ? GestureDetector(
            key: ZPopover.triggerKey,
            behavior: HitTestBehavior.opaque,
            onTap: _handleTriggerTap,
            child: widget.child,
          )
        : KeyedSubtree(
            key: ZPopover.triggerKey,
            child: widget.child,
          );

    return ZAnchoredOverlay(
      controller: _overlayController,
      placement: widget.placement,
      offset: widget.offset,
      viewportMargin: const EdgeInsets.all(ZSpacing.s2),
      dismissOnTapOutside: widget.dismissOnTapOutside,
      onDismissed: _handleOverlayDismissed,
      overlayBuilder: (overlayContext, metrics) {
        final t = overlayContext.zTokens;
        final isDarkSurface = t.brightness == Brightness.dark;
        final isDarkPopover = widget.theme == ZPopoverTheme.dark;

        final bgColor = isDarkPopover
            ? (isDarkSurface
                ? Color.lerp(t.surface, ZTokens.pureLight, 0.12)!
                : t.textPrimary)
            : t.surface;
        final fgColor = isDarkPopover
            ? (isDarkSurface ? t.textPrimary : t.surface)
            : t.textPrimary;
        final borderColor =
            isDarkPopover ? (isDarkSurface ? t.border : bgColor) : t.border;
        final dividerColor =
            isDarkPopover ? fgColor.withValues(alpha: 0.16) : t.border;
        final pressedColor = Color.lerp(bgColor, fgColor, 0.10)!;
        final disabledColor =
            isDarkPopover ? fgColor.withValues(alpha: 0.38) : t.disabledText;
        final shadowColor = ZTokens.pureDark.withValues(
          alpha: isDarkSurface ? 0.45 : 0.12,
        );

        final Widget body;
        if (widget.contentBuilder != null) {
          body = widget.contentBuilder!(overlayContext, () => _close());
        } else {
          final actions = widget.actions!;
          body = IntrinsicWidth(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < actions.length; i++) ...[
                  if (i > 0)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: ZSpacing.s3,
                      ),
                      child: SizedBox(
                        height: 0.5,
                        child: ColoredBox(color: dividerColor),
                      ),
                    ),
                  ZPressable(
                    key: ZPopover.actionKey(i),
                    disabled: actions[i].disabled,
                    normalColor: bgColor,
                    pressedColor: pressedColor,
                    borderRadius: BorderRadius.vertical(
                      top: i == 0
                          ? const Radius.circular(ZRadius.md)
                          : Radius.zero,
                      bottom: i == actions.length - 1
                          ? const Radius.circular(ZRadius.md)
                          : Radius.zero,
                    ),
                    onTap: () => _handleSelectAction(i, actions[i]),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: ZSpacing.s4,
                        vertical: ZSpacing.s3,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (actions[i].icon != null) ...[
                            IconTheme(
                              data: IconThemeData(
                                size: 18,
                                color: actions[i].disabled
                                    ? disabledColor
                                    : fgColor,
                              ),
                              child: actions[i].icon!,
                            ),
                            const SizedBox(width: ZSpacing.s2),
                          ],
                          Flexible(
                            child: Text(
                              actions[i].text,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textHeightBehavior:
                                  ZTextStyles.defaultTextHeightBehavior,
                              style: ZTextStyles.body.copyWith(
                                color: actions[i].disabled
                                    ? disabledColor
                                    : fgColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        }

        final bubble = Material(
          key: ZPopover.contentKey,
          color: bgColor,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: const BorderRadius.all(Radius.circular(ZRadius.md)),
            side: BorderSide(color: borderColor, width: 0.5),
          ),
          clipBehavior: Clip.antiAlias,
          child: body,
        );

        final decoratedBubble = DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.circular(ZRadius.md)),
            boxShadow: [
              BoxShadow(
                color: shadowColor,
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: bubble,
        );

        if (!widget.showArrow) {
          return decoratedBubble;
        }

        return CustomPaint(
          painter: _ZBubbleArrowPainter(
            metrics: metrics,
            offset: widget.offset,
            color: bgColor,
            borderColor: borderColor,
          ),
          child: decoratedBubble,
        );
      },
      child: trigger,
    );
  }
}

class _ZBubbleArrowPainter extends CustomPainter {
  const _ZBubbleArrowPainter({
    required this.metrics,
    required this.offset,
    required this.color,
    required this.borderColor,
  });

  final ZAnchoredOverlayMetrics metrics;
  final double offset;
  final Color color;
  final Color borderColor;

  static const double _arrowBase = 12.0;
  static const double _arrowHeight = 6.0;
  static const double _cornerGuard = 14.0;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = metrics.anchorRect;
    final overlaySize = metrics.overlaySize;
    final safe = metrics.safeInsets;
    final placement = metrics.resolvedPlacement;

    final double rawX;
    final double rawY;
    switch (placement) {
      case ZOverlayPlacement.bottom:
        rawX = rect.center.dx - size.width / 2;
        rawY = rect.bottom + offset;
      case ZOverlayPlacement.bottomStart:
        rawX = rect.left;
        rawY = rect.bottom + offset;
      case ZOverlayPlacement.bottomEnd:
        rawX = rect.right - size.width;
        rawY = rect.bottom + offset;
      case ZOverlayPlacement.top:
        rawX = rect.center.dx - size.width / 2;
        rawY = rect.top - offset - size.height;
      case ZOverlayPlacement.topStart:
        rawX = rect.left;
        rawY = rect.top - offset - size.height;
      case ZOverlayPlacement.topEnd:
        rawX = rect.right - size.width;
        rawY = rect.top - offset - size.height;
      case ZOverlayPlacement.left:
        rawX = rect.left - offset - size.width;
        rawY = rect.center.dy - size.height / 2;
      case ZOverlayPlacement.right:
        rawX = rect.right + offset;
        rawY = rect.center.dy - size.height / 2;
    }

    final minX = safe.left;
    final maxX = math.max(minX, overlaySize.width - safe.right - size.width);
    final minY = safe.top;
    final maxY = math.max(minY, overlaySize.height - safe.bottom - size.height);
    final bubbleLeft = rawX.clamp(minX, maxX);
    final bubbleTop = rawY.clamp(minY, maxY);

    final path = Path();
    const half = _arrowBase / 2;

    switch (placement) {
      case ZOverlayPlacement.bottom:
      case ZOverlayPlacement.bottomStart:
      case ZOverlayPlacement.bottomEnd:
        final cx = (rect.center.dx - bubbleLeft)
            .clamp(
              _cornerGuard,
              math.max(_cornerGuard, size.width - _cornerGuard),
            )
            .toDouble();
        path
          ..moveTo(cx - half, 0.5)
          ..lineTo(cx, -_arrowHeight)
          ..lineTo(cx + half, 0.5);
      case ZOverlayPlacement.top:
      case ZOverlayPlacement.topStart:
      case ZOverlayPlacement.topEnd:
        final cx = (rect.center.dx - bubbleLeft)
            .clamp(
              _cornerGuard,
              math.max(_cornerGuard, size.width - _cornerGuard),
            )
            .toDouble();
        path
          ..moveTo(cx - half, size.height - 0.5)
          ..lineTo(cx, size.height + _arrowHeight)
          ..lineTo(cx + half, size.height - 0.5);
      case ZOverlayPlacement.left:
        final cy = (rect.center.dy - bubbleTop)
            .clamp(
              _cornerGuard,
              math.max(_cornerGuard, size.height - _cornerGuard),
            )
            .toDouble();
        path
          ..moveTo(size.width - 0.5, cy - half)
          ..lineTo(size.width + _arrowHeight, cy)
          ..lineTo(size.width - 0.5, cy + half);
      case ZOverlayPlacement.right:
        final cy = (rect.center.dy - bubbleTop)
            .clamp(
              _cornerGuard,
              math.max(_cornerGuard, size.height - _cornerGuard),
            )
            .toDouble();
        path
          ..moveTo(0.5, cy - half)
          ..lineTo(-_arrowHeight, cy)
          ..lineTo(0.5, cy + half);
    }

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..color = borderColor
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke;

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, strokePaint);
  }

  @override
  bool shouldRepaint(_ZBubbleArrowPainter oldDelegate) {
    return metrics.anchorRect != oldDelegate.metrics.anchorRect ||
        metrics.overlaySize != oldDelegate.metrics.overlaySize ||
        metrics.safeInsets != oldDelegate.metrics.safeInsets ||
        metrics.resolvedPlacement != oldDelegate.metrics.resolvedPlacement ||
        offset != oldDelegate.offset ||
        color != oldDelegate.color ||
        borderColor != oldDelegate.borderColor;
  }
}
