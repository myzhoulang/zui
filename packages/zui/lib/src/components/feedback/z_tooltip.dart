import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import '../../internal/z_anchored_overlay.dart';

export '../../internal/z_anchored_overlay.dart' show ZOverlayPlacement;

/// [ZTooltip] 控制器。
class ZTooltipController extends ChangeNotifier {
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

/// 基于 [ZAnchoredOverlay] 的轻量文字提示气泡。
///
/// 支持点击或长按触发、自动关闭定时器及滚动自动收起。
class ZTooltip extends StatefulWidget {
  const ZTooltip({
    super.key,
    required this.child,
    this.message,
    this.content,
    this.placement = ZOverlayPlacement.top,
    this.dark = true,
    this.showArrow = true,
    this.triggerOnLongPress = false,
    this.autoDismissDuration,
    this.maxWidth = 240.0,
    this.offset = 8.0,
    this.controller,
    this.onDismissed,
  }) : assert(
          message != null || content != null,
          'ZTooltip requires either message or content.',
        );

  final Widget child;
  final String? message;
  final Widget? content;
  final ZOverlayPlacement placement;
  final bool dark;
  final bool showArrow;
  final bool triggerOnLongPress;
  final Duration? autoDismissDuration;
  final double maxWidth;
  final double offset;
  final ZTooltipController? controller;
  final VoidCallback? onDismissed;

  static const Key triggerKey = ValueKey<String>('z_tooltip_trigger');
  static const Key contentKey = ValueKey<String>('z_tooltip_content');

  @override
  State<ZTooltip> createState() => _ZTooltipState();
}

class _ZTooltipState extends State<ZTooltip> {
  final ZAnchoredOverlayController _overlayController =
      ZAnchoredOverlayController();
  ZTooltipController? _internalController;
  Timer? _autoDismissTimer;
  bool _syncing = false;

  ZTooltipController get _effectiveController =>
      widget.controller ?? (_internalController ??= ZTooltipController());

  @override
  void initState() {
    super.initState();
    _effectiveController.addListener(_handleControllerChanged);
    if (_effectiveController.isShowing) {
      _overlayController.show();
      _scheduleAutoDismiss();
    }
  }

  @override
  void didUpdateWidget(ZTooltip oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldController = oldWidget.controller ?? _internalController;
    final newController = widget.controller ?? _internalController;
    if (oldController != newController) {
      oldController?.removeListener(_handleControllerChanged);
      final target = _effectiveController;
      target.addListener(_handleControllerChanged);
      _syncOverlayFromController(target);
    } else if (oldWidget.autoDismissDuration != widget.autoDismissDuration &&
        _effectiveController.isShowing) {
      _scheduleAutoDismiss();
    }
  }

  @override
  void dispose() {
    _cancelAutoDismiss();
    (widget.controller ?? _internalController)
        ?.removeListener(_handleControllerChanged);
    _internalController?.dispose();
    _overlayController.dispose();
    super.dispose();
  }

  void _cancelAutoDismiss() {
    _autoDismissTimer?.cancel();
    _autoDismissTimer = null;
  }

  void _scheduleAutoDismiss() {
    _cancelAutoDismiss();
    final duration = widget.autoDismissDuration;
    if (duration == null) return;
    _autoDismissTimer = Timer(duration, () {
      if (!mounted) return;
      _close(notifyDismissed: true);
    });
  }

  void _handleControllerChanged() {
    if (_syncing || !mounted) return;
    _syncOverlayFromController(_effectiveController);
  }

  void _syncOverlayFromController(ZTooltipController controller) {
    if (controller.isShowing) {
      _overlayController.show();
      _scheduleAutoDismiss();
    } else {
      _cancelAutoDismiss();
      _overlayController.hide();
    }
  }

  void _close({bool notifyDismissed = false}) {
    _cancelAutoDismiss();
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
    _cancelAutoDismiss();
    _syncing = true;
    try {
      _effectiveController.hide();
    } finally {
      _syncing = false;
    }
    widget.onDismissed?.call();
  }

  void _handleTrigger() {
    final controller = _effectiveController;
    if (controller.isShowing) {
      _close(notifyDismissed: true);
    } else {
      controller.show();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ZAnchoredOverlay(
      controller: _overlayController,
      placement: widget.placement,
      offset: widget.offset,
      viewportMargin: const EdgeInsets.all(ZSpacing.s2),
      scrollBehavior: ZOverlayScrollBehavior.dismiss,
      onDismissed: _handleOverlayDismissed,
      overlayBuilder: (overlayContext, metrics) {
        final t = overlayContext.zTokens;
        final isDarkSurface = t.brightness == Brightness.dark;
        final bgColor = widget.dark
            ? (isDarkSurface
                ? Color.lerp(t.surface, ZTokens.pureLight, 0.12)!
                : t.textPrimary)
            : t.surface;
        final fgColor = widget.dark
            ? (isDarkSurface ? t.textPrimary : t.surface)
            : t.textPrimary;
        final borderColor =
            widget.dark ? (isDarkSurface ? t.border : bgColor) : t.border;
        final shadowColor = ZTokens.pureDark.withValues(
          alpha: isDarkSurface ? 0.40 : 0.10,
        );

        final effectiveMaxWidth = math.min(widget.maxWidth, metrics.maxWidth);

        final bubble = ConstrainedBox(
          constraints: BoxConstraints(maxWidth: effectiveMaxWidth),
          child: DecoratedBox(
            key: ZTooltip.contentKey,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: const BorderRadius.all(Radius.circular(ZRadius.sm)),
              border: Border.all(color: borderColor, width: 0.5),
              boxShadow: [
                BoxShadow(
                  color: shadowColor,
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: ZSpacing.s3,
                vertical: ZSpacing.s2,
              ),
              child: widget.content ??
                  Text(
                    widget.message!,
                    textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                    style: ZTextStyles.caption.copyWith(color: fgColor),
                  ),
            ),
          ),
        );

        if (!widget.showArrow) {
          return bubble;
        }

        return CustomPaint(
          painter: _ZTooltipArrowPainter(
            metrics: metrics,
            offset: widget.offset,
            color: bgColor,
            borderColor: borderColor,
          ),
          child: bubble,
        );
      },
      child: GestureDetector(
        key: ZTooltip.triggerKey,
        behavior: HitTestBehavior.opaque,
        onTap: widget.triggerOnLongPress ? null : _handleTrigger,
        onLongPress: widget.triggerOnLongPress ? _handleTrigger : null,
        child: widget.child,
      ),
    );
  }
}

class _ZTooltipArrowPainter extends CustomPainter {
  const _ZTooltipArrowPainter({
    required this.metrics,
    required this.offset,
    required this.color,
    required this.borderColor,
  });

  final ZAnchoredOverlayMetrics metrics;
  final double offset;
  final Color color;
  final Color borderColor;

  static const double _arrowBase = 10.0;
  static const double _arrowHeight = 5.0;
  static const double _cornerGuard = 10.0;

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

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = borderColor
        ..strokeWidth = 0.5
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_ZTooltipArrowPainter oldDelegate) {
    return metrics.anchorRect != oldDelegate.metrics.anchorRect ||
        metrics.overlaySize != oldDelegate.metrics.overlaySize ||
        metrics.safeInsets != oldDelegate.metrics.safeInsets ||
        metrics.resolvedPlacement != oldDelegate.metrics.resolvedPlacement ||
        offset != oldDelegate.offset ||
        color != oldDelegate.color ||
        borderColor != oldDelegate.borderColor;
  }
}
