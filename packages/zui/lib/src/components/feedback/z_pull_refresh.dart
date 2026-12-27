import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../core/l10n/z_locale_controller.dart';
import '../../core/theme/theme.dart';

/// 下拉刷新状态。
enum ZPullRefreshState { idle, pulling, armed, refreshing, success, error }

/// 跨端通用下拉刷新容器。
/// 基于原型实测定案：同时兼容 iOS [BouncingScrollPhysics]（`ScrollUpdateNotification` 负像素）
/// 与 Android / 鸿蒙 ohos / Web [ClampingScrollPhysics]（`OverscrollNotification` 负超滚），
/// 并通过 `dragDetails != null` 守护避免回弹帧误清零下拉距离。
/// 仅引用组件层 tokens（`context.zTokens.pullRefresh`）。
class ZPullRefresh extends StatefulWidget {
  const ZPullRefresh({
    super.key,
    required this.child,
    required this.onRefresh,
    this.triggerDistance = 60,
    this.maxPullDistance = 100,
    this.disabled = false,
    this.pullingText,
    this.loosingText,
    this.loadingText,
    this.successText,
    this.errorText,
    this.successDuration = const Duration(milliseconds: 500),
    this.headerBuilder,
  });

  final Widget child;
  final Future<void> Function() onRefresh;
  final double triggerDistance;
  final double maxPullDistance;
  final bool disabled;
  final String? pullingText;
  final String? loosingText;
  final String? loadingText;
  final String? successText;
  final String? errorText;
  final Duration successDuration;
  final Widget Function(
    BuildContext context,
    ZPullRefreshState state,
    double progress,
  )? headerBuilder;

  static const Key headerKey = ValueKey<String>('z_pull_refresh_header');

  @override
  State<ZPullRefresh> createState() => _ZPullRefreshState();
}

class _ZPullRefreshState extends State<ZPullRefresh> {
  ZPullRefreshState _state = ZPullRefreshState.idle;
  double _pullDistance = 0;
  double _rawPullDistance = 0;
  bool _isDragging = false;
  Timer? _resetTimer;

  @override
  void dispose() {
    _resetTimer?.cancel();
    super.dispose();
  }

  void _updatePull(double rawDistance) {
    _rawPullDistance = math.max(0.0, rawDistance);
    final double damped;
    if (_rawPullDistance <= widget.triggerDistance) {
      damped = _rawPullDistance;
    } else {
      final extra =
          math.max(0.0, widget.maxPullDistance - widget.triggerDistance);
      damped = widget.triggerDistance +
          ZMotion.rubberBand(_rawPullDistance - widget.triggerDistance, extra);
    }
    final clamped = damped.clamp(0.0, widget.maxPullDistance).toDouble();
    final nextState = clamped >= widget.triggerDistance
        ? ZPullRefreshState.armed
        : (clamped > 0 ? ZPullRefreshState.pulling : ZPullRefreshState.idle);
    if (clamped != _pullDistance || nextState != _state) {
      setState(() {
        _pullDistance = clamped;
        _state = nextState;
      });
    }
  }

  Future<void> _triggerRefresh() async {
    _resetTimer?.cancel();
    setState(() {
      _state = ZPullRefreshState.refreshing;
      _pullDistance = widget.triggerDistance;
      _rawPullDistance = widget.triggerDistance;
    });
    try {
      await widget.onRefresh();
      if (!mounted) return;
      setState(() => _state = ZPullRefreshState.success);
    } catch (_) {
      if (!mounted) return;
      setState(() => _state = ZPullRefreshState.error);
    }
    _resetTimer = Timer(widget.successDuration, () {
      if (!mounted) return;
      setState(() {
        _state = ZPullRefreshState.idle;
        _pullDistance = 0;
        _rawPullDistance = 0;
      });
    });
  }

  void _handleRelease() {
    _isDragging = false;
    if (_state == ZPullRefreshState.armed) {
      unawaited(_triggerRefresh());
    } else if (_pullDistance > 0 || _rawPullDistance > 0) {
      setState(() {
        _pullDistance = 0;
        _rawPullDistance = 0;
        _state = ZPullRefreshState.idle;
      });
    }
  }

  bool _handleNotification(ScrollNotification notification) {
    if (widget.disabled ||
        _state == ZPullRefreshState.refreshing ||
        _state == ZPullRefreshState.success ||
        _state == ZPullRefreshState.error) {
      return false;
    }

    if (notification is ScrollStartNotification &&
        notification.dragDetails != null) {
      _isDragging = true;
    } else if (notification is ScrollUpdateNotification) {
      if (notification.dragDetails != null) {
        _isDragging = true;
        if (notification.metrics.pixels < 0) {
          _updatePull(-notification.metrics.pixels);
        } else if (_pullDistance > 0 && notification.metrics.pixels > 0) {
          _updatePull(0);
        }
      } else if (_isDragging) {
        _handleRelease();
      }
    } else if (notification is OverscrollNotification &&
        notification.dragDetails != null &&
        notification.overscroll < 0) {
      _isDragging = true;
      _updatePull(_rawPullDistance - notification.overscroll);
    } else if (notification is ScrollEndNotification) {
      if (_isDragging || _pullDistance > 0) {
        _handleRelease();
      }
    }
    return false;
  }

  Widget _buildDefaultHeader(BuildContext context) {
    final t = context.zTokens.pullRefresh;
    final l10n = context.zL10n;
    final progress = (_pullDistance / widget.triggerDistance).clamp(0.0, 1.0);

    final (IconData? icon, String text, Color color) = switch (_state) {
      ZPullRefreshState.pulling => (
          Icons.arrow_downward_rounded,
          widget.pullingText ?? l10n.pullRefreshPulling,
          t.textColor,
        ),
      ZPullRefreshState.armed => (
          Icons.arrow_downward_rounded,
          widget.loosingText ?? l10n.pullRefreshLoosing,
          t.indicatorColor,
        ),
      ZPullRefreshState.refreshing => (
          null,
          widget.loadingText ?? l10n.pullRefreshLoading,
          t.indicatorColor,
        ),
      ZPullRefreshState.success => (
          Icons.check_circle_outline_rounded,
          widget.successText ?? l10n.pullRefreshSuccess,
          t.successColor,
        ),
      ZPullRefreshState.error => (
          Icons.error_outline_rounded,
          widget.errorText ?? l10n.pullRefreshError,
          t.errorColor,
        ),
      ZPullRefreshState.idle => (
          null,
          '',
          t.textColor,
        ),
    };

    if (_state == ZPullRefreshState.idle) {
      return const SizedBox.shrink();
    }

    return Semantics(
      liveRegion: _state == ZPullRefreshState.refreshing ||
          _state == ZPullRefreshState.success ||
          _state == ZPullRefreshState.error,
      label: text,
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_state == ZPullRefreshState.refreshing)
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: color,
                ),
              )
            else if (icon != null)
              Transform.scale(
                scale: 0.7 + 0.3 * progress,
                child: (_state == ZPullRefreshState.pulling ||
                        _state == ZPullRefreshState.armed)
                    ? AnimatedRotation(
                        turns: _state == ZPullRefreshState.armed ? 0.5 : 0.0,
                        duration: ZMotion.resolve(context, ZMotion.fast),
                        curve: ZMotion.standardCurve,
                        child: Icon(icon, size: 16, color: color),
                      )
                    : Icon(icon, size: 16, color: color),
              ),
            const SizedBox(width: ZSpacing.s2),
            Text(
              text,
              textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
              style: ZTextStyles.caption.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.pullRefresh;
    final headerH = _pullDistance.clamp(0.0, t.headerHeight);
    final progress = (_pullDistance / widget.triggerDistance).clamp(0.0, 1.0);

    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(
        dragDevices: const {
          PointerDeviceKind.touch,
          PointerDeviceKind.mouse,
          PointerDeviceKind.trackpad,
          PointerDeviceKind.stylus,
        },
      ),
      child: ClipRect(
        child: Stack(
          children: [
            Positioned.fill(
              child: Transform.translate(
                offset: Offset(0, headerH),
                child: NotificationListener<ScrollNotification>(
                  onNotification: _handleNotification,
                  child: widget.child,
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: AnimatedContainer(
                key: ZPullRefresh.headerKey,
                duration: _state == ZPullRefreshState.pulling ||
                        _state == ZPullRefreshState.armed
                    ? Duration.zero
                    : ZMotion.resolve(context, ZMotion.fast),
                curve: ZMotion.standardCurve,
                height: headerH,
                width: double.infinity,
                color: t.bg,
                clipBehavior: Clip.hardEdge,
                child: headerH > 0
                    ? (widget.headerBuilder != null
                        ? widget.headerBuilder!(context, _state, progress)
                        : _buildDefaultHeader(context))
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
