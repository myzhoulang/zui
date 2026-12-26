import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

/// 倒计时当前分解后的不可变时间快照。
@immutable
class ZCountDownTime {
  const ZCountDownTime({
    required this.total,
  });

  final Duration total;

  int get _clampedMs => total.isNegative ? 0 : total.inMilliseconds;

  int get days => _clampedMs ~/ Duration.millisecondsPerDay;
  int get hours =>
      (_clampedMs % Duration.millisecondsPerDay) ~/
      Duration.millisecondsPerHour;
  int get minutes =>
      (_clampedMs % Duration.millisecondsPerHour) ~/
      Duration.millisecondsPerMinute;
  int get seconds =>
      (_clampedMs % Duration.millisecondsPerMinute) ~/
      Duration.millisecondsPerSecond;
  int get milliseconds => _clampedMs % 1000;
}

/// 倒计时展示格式。
enum ZCountDownFormat { dhms, hms, ms, seconds }

/// 倒计时视觉形态。
enum ZCountDownVariant { plain, block }

/// 倒计时语义色调。
enum ZCountDownTone { primary, danger, neutral }

enum _ZCountDownAction { start, pause, reset }

/// 倒计时控制器，支持启动、暂停与重置。
class ZCountDownController extends ChangeNotifier {
  _ZCountDownAction? _pendingAction;
  Duration? _pendingDuration;
  bool _isRunning = false;

  /// 当前是否正在倒计时。
  bool get isRunning => _isRunning;

  void _setRunning(bool value) {
    _isRunning = value;
  }

  /// 开始或继续倒计时。
  void start() {
    _pendingAction = _ZCountDownAction.start;
    _pendingDuration = null;
    notifyListeners();
  }

  /// 暂停倒计时。
  void pause() {
    _pendingAction = _ZCountDownAction.pause;
    _pendingDuration = null;
    notifyListeners();
  }

  /// 重置倒计时（可传入新时长 [duration]）。
  void reset([Duration? duration]) {
    _pendingAction = _ZCountDownAction.reset;
    _pendingDuration = duration;
    notifyListeners();
  }
}

/// 通用倒计时原语：直连冻结 [ZTokens]，基于 [Timer.periodic]（非 Ticker）实现，
/// 归零、暂停或卸载时立即释放定时器。
class ZCountDown extends StatefulWidget {
  const ZCountDown({
    super.key,
    required this.duration,
    this.format = ZCountDownFormat.hms,
    this.variant = ZCountDownVariant.plain,
    this.tone = ZCountDownTone.primary,
    this.autoStart = true,
    this.millisecond = false,
    this.controller,
    this.builder,
    this.onChange,
    this.onFinish,
    this.semanticLabel,
  });

  final Duration duration;
  final ZCountDownFormat format;
  final ZCountDownVariant variant;
  final ZCountDownTone tone;
  final bool autoStart;
  final bool millisecond;
  final ZCountDownController? controller;
  final Widget Function(BuildContext context, ZCountDownTime time)? builder;
  final ValueChanged<ZCountDownTime>? onChange;
  final VoidCallback? onFinish;
  final String? semanticLabel;

  @override
  State<ZCountDown> createState() => _ZCountDownState();
}

class _ZCountDownState extends State<ZCountDown> {
  Timer? _timer;
  late Duration _remaining;
  bool _finishedNotified = false;

  Duration get _tickInterval => widget.millisecond
      ? const Duration(milliseconds: 50)
      : const Duration(seconds: 1);

  @override
  void initState() {
    super.initState();
    _remaining = widget.duration.isNegative ? Duration.zero : widget.duration;
    widget.controller?.addListener(_handleControllerAction);
    if (widget.autoStart && _remaining > Duration.zero) {
      _startTimer();
    } else {
      widget.controller?._setRunning(false);
    }
  }

  @override
  void didUpdateWidget(ZCountDown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_handleControllerAction);
      widget.controller?.addListener(_handleControllerAction);
      widget.controller?._setRunning(_timer?.isActive ?? false);
    }
    if (oldWidget.duration != widget.duration) {
      _resetInternal(widget.duration, startAfter: widget.autoStart);
    } else if (oldWidget.millisecond != widget.millisecond &&
        (_timer?.isActive ?? false)) {
      _stopTimer();
      _startTimer();
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_handleControllerAction);
    _stopTimer();
    super.dispose();
  }

  void _handleControllerAction() {
    final controller = widget.controller;
    if (controller == null) return;
    final action = controller._pendingAction;
    final overrideDuration = controller._pendingDuration;
    controller._pendingAction = null;
    controller._pendingDuration = null;

    switch (action) {
      case _ZCountDownAction.start:
        if (_remaining > Duration.zero) {
          _startTimer();
        }
      case _ZCountDownAction.pause:
        _stopTimer();
      case _ZCountDownAction.reset:
        _resetInternal(
          overrideDuration ?? widget.duration,
          startAfter: widget.autoStart,
        );
      case null:
        break;
    }
  }

  void _startTimer() {
    if (_timer?.isActive ?? false) return;
    if (_remaining <= Duration.zero) {
      widget.controller?._setRunning(false);
      return;
    }
    _finishedNotified = false;
    widget.controller?._setRunning(true);
    _timer = Timer.periodic(_tickInterval, (_) => _onTick());
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
    widget.controller?._setRunning(false);
  }

  void _resetInternal(Duration target, {required bool startAfter}) {
    _stopTimer();
    final safeTarget = target.isNegative ? Duration.zero : target;
    _finishedNotified = false;
    if (mounted) {
      setState(() => _remaining = safeTarget);
    } else {
      _remaining = safeTarget;
    }
    if (startAfter && safeTarget > Duration.zero) {
      _startTimer();
    }
  }

  void _onTick() {
    if (!mounted) {
      _stopTimer();
      return;
    }
    final next = _remaining - _tickInterval;
    if (next <= Duration.zero) {
      _stopTimer();
      setState(() => _remaining = Duration.zero);
      const time = ZCountDownTime(total: Duration.zero);
      widget.onChange?.call(time);
      if (!_finishedNotified) {
        _finishedNotified = true;
        widget.onFinish?.call();
      }
      return;
    }
    setState(() => _remaining = next);
    widget.onChange?.call(ZCountDownTime(total: next));
  }

  String _pad2(int value) => value.toString().padLeft(2, '0');

  List<String> _segments(ZCountDownTime time) {
    final base = switch (widget.format) {
      ZCountDownFormat.dhms => [
          _pad2(time.days),
          _pad2(time.hours),
          _pad2(time.minutes),
          _pad2(time.seconds),
        ],
      ZCountDownFormat.hms => [
          _pad2(time.days * 24 + time.hours),
          _pad2(time.minutes),
          _pad2(time.seconds),
        ],
      ZCountDownFormat.ms => [
          _pad2((time.days * 24 + time.hours) * 60 + time.minutes),
          _pad2(time.seconds),
        ],
      ZCountDownFormat.seconds => [
          _pad2(time.total.isNegative ? 0 : time.total.inSeconds),
        ],
    };
    if (widget.millisecond) {
      base.add(_pad2(time.milliseconds ~/ 10));
    }
    return base;
  }

  (Color bg, Color fg) _resolveColors(ZTokens t) {
    Color readable(Color accent) {
      final isDark = t.brightness == Brightness.dark;
      final lum = accent.computeLuminance();
      if (!isDark && lum > 0.45) {
        return Color.lerp(accent, t.textPrimary, 0.55)!;
      }
      if (isDark && lum < 0.12) {
        return Color.lerp(accent, t.textPrimary, 0.55)!;
      }
      return accent;
    }

    return switch (widget.tone) {
      ZCountDownTone.primary => (t.primarySoft, readable(t.primary)),
      ZCountDownTone.danger => (t.dangerSoft, readable(t.danger)),
      ZCountDownTone.neutral => (t.bgPage, t.textPrimary),
    };
  }

  @override
  Widget build(BuildContext context) {
    final time = ZCountDownTime(total: _remaining);
    if (widget.builder != null) {
      return Semantics(
        label: widget.semanticLabel,
        liveRegion: true,
        child: widget.builder!(context, time),
      );
    }

    final t = context.zTokens;
    final (bg, fg) = _resolveColors(t);
    final segments = _segments(time);
    final textStyle = ZTextStyles.body.copyWith(
      color: fg,
      fontWeight: FontWeight.w600,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    if (widget.variant == ZCountDownVariant.plain) {
      final suffix =
          widget.format == ZCountDownFormat.seconds && !widget.millisecond
              ? 's'
              : '';
      return Semantics(
        label: widget.semanticLabel,
        child: Text(
          '${segments.join(':')}$suffix',
          textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
          style: textStyle,
        ),
      );
    }

    return Semantics(
      label: widget.semanticLabel,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < segments.length; i++) ...[
            DecoratedBox(
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(ZRadius.sm),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: ZSpacing.s2,
                  vertical: 2,
                ),
                child: Text(
                  segments[i],
                  textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                  style: textStyle,
                ),
              ),
            ),
            if (i < segments.length - 1)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Text(
                  ':',
                  textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                  style: textStyle.copyWith(color: t.textTertiary),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
