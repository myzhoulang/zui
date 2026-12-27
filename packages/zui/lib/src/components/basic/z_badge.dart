import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

/// 徽标色调。
enum ZBadgeTone { danger, primary, warning, success, neutral }

/// 跨端通用徽标 / 红点组件（可独立使用或包裹图标/文字右上角叠加）。
/// 仅引用组件层 tokens（`context.zTokens.badge`）。
class ZBadge extends StatefulWidget {
  const ZBadge({
    super.key,
    this.count,
    this.content,
    this.dot = false,
    this.max = 99,
    this.showZero = false,
    this.visible = true,
    this.tone = ZBadgeTone.danger,
    this.offset = Offset.zero,
    this.child,
    this.semanticLabel,
  });

  /// 红点快捷构造。
  const ZBadge.dot({
    super.key,
    this.visible = true,
    this.tone = ZBadgeTone.danger,
    this.offset = Offset.zero,
    this.child,
    this.semanticLabel,
  })  : count = null,
        content = null,
        dot = true,
        max = 99,
        showZero = false;

  final int? count;
  final String? content;
  final bool dot;
  final int max;
  final bool showZero;
  final bool visible;
  final ZBadgeTone tone;
  final Offset offset;
  final Widget? child;
  final String? semanticLabel;

  @override
  State<ZBadge> createState() => _ZBadgeState();
}

enum _ZBadgeAnimMode { none, show, hide, pulse, roll }

class _ZBadgeState extends State<ZBadge> with SingleTickerProviderStateMixin {
  static final Animatable<double> _pulseTween = TweenSequence<double>([
    TweenSequenceItem(tween: Tween<double>(begin: 1.0, end: 1.15), weight: 45),
    TweenSequenceItem(tween: Tween<double>(begin: 1.15, end: 1.0), weight: 55),
  ]);

  AnimationController? _controller;
  _ZBadgeAnimMode _mode = _ZBadgeAnimMode.none;
  bool _isVisuallyShown = false;
  String? _cachedText;
  String? _previousText;
  int _rollDirection = 1;
  bool _cachedDot = false;

  bool _isCountMode(ZBadge w) =>
      !w.dot && (w.content == null || w.content!.isEmpty) && w.count != null;

  String? _resolveText(ZBadge w) {
    if (w.dot) return null;
    if (w.content != null && w.content!.isNotEmpty) return w.content;
    if (w.count == null) return null;
    if (w.count == 0 && !w.showZero) return null;
    if (w.count! < 0) return null;
    return w.count! > w.max ? '${w.max}+' : '${w.count}';
  }

  bool _shouldShow(ZBadge w, String? text) =>
      w.visible && (w.dot || text != null);

  @override
  void initState() {
    super.initState();
    final text = _resolveText(widget);
    _isVisuallyShown = _shouldShow(widget, text);
    if (_isVisuallyShown) {
      _cachedText = text;
      _cachedDot = widget.dot;
    }
  }

  AnimationController _ensureController() {
    return _controller ??= AnimationController(
      vsync: this,
      duration: ZMotion.duration(context, (m) => m.fast),
      reverseDuration: ZMotion.duration(context, (m) => m.exitFast),
    )..addStatusListener(_handleStatus);
  }

  void _handleStatus(AnimationStatus status) {
    if (!mounted) return;
    if (_mode == _ZBadgeAnimMode.hide && status == AnimationStatus.dismissed) {
      setState(() {
        _isVisuallyShown = false;
        _previousText = null;
        _mode = _ZBadgeAnimMode.none;
      });
    } else if ((_mode == _ZBadgeAnimMode.show ||
            _mode == _ZBadgeAnimMode.pulse ||
            _mode == _ZBadgeAnimMode.roll) &&
        status == AnimationStatus.completed) {
      setState(() {
        _previousText = null;
        _mode = _ZBadgeAnimMode.none;
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ZMotion.isReduced(context) &&
        _controller != null &&
        _controller!.isAnimating) {
      final text = _resolveText(widget);
      final showNow = _shouldShow(widget, text);
      _controller!.stop();
      _mode = _ZBadgeAnimMode.none;
      _previousText = null;
      _isVisuallyShown = showNow;
      if (showNow) {
        _cachedText = text;
        _cachedDot = widget.dot;
      }
    }
  }

  @override
  void didUpdateWidget(ZBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldText = _resolveText(oldWidget);
    final newText = _resolveText(widget);
    final wasShown = _shouldShow(oldWidget, oldText);
    final isNowShown = _shouldShow(widget, newText);
    final reduced = ZMotion.isReduced(context);
    final enterDur = ZMotion.duration(context, (m) => m.fast);
    final exitDur = ZMotion.duration(context, (m) => m.exitFast);

    if (!wasShown && isNowShown) {
      _cachedText = newText;
      _previousText = null;
      _cachedDot = widget.dot;
      _isVisuallyShown = true;
      if (reduced || enterDur <= Duration.zero) {
        _controller?.stop();
        _mode = _ZBadgeAnimMode.none;
      } else {
        _mode = _ZBadgeAnimMode.show;
        final controller = _ensureController()
          ..duration = enterDur
          ..reverseDuration = exitDur;
        controller.forward(from: 0.0);
      }
    } else if (wasShown && !isNowShown) {
      _previousText = null;
      if (reduced || exitDur <= Duration.zero) {
        _controller?.stop();
        _mode = _ZBadgeAnimMode.none;
        _isVisuallyShown = false;
      } else {
        _mode = _ZBadgeAnimMode.hide;
        final controller = _ensureController()
          ..duration = enterDur
          ..reverseDuration = exitDur;
        controller.reverse(from: 1.0);
      }
    } else if (wasShown && isNowShown) {
      _cachedText = newText;
      _cachedDot = widget.dot;
      if (oldText != newText && !reduced && enterDur > Duration.zero) {
        if (_isCountMode(oldWidget) &&
            _isCountMode(widget) &&
            oldWidget.count != widget.count) {
          _previousText = oldText;
          _rollDirection = widget.count! > oldWidget.count! ? 1 : -1;
          _mode = _ZBadgeAnimMode.roll;
        } else {
          _previousText = null;
          _mode = _ZBadgeAnimMode.pulse;
        }
        final controller = _ensureController()
          ..duration = enterDur
          ..reverseDuration = exitDur;
        controller.forward(from: 0.0);
      }
    }
  }

  @override
  void dispose() {
    _controller
      ?..removeStatusListener(_handleStatus)
      ..dispose();
    super.dispose();
  }

  (Color, Color) _colors(ZBadgeTokens t) {
    return switch (widget.tone) {
      ZBadgeTone.danger => (t.dangerBg, t.dangerText),
      ZBadgeTone.primary => (t.primaryBg, t.primaryText),
      ZBadgeTone.warning => (t.warningBg, t.warningText),
      ZBadgeTone.success => (t.successBg, t.successText),
      ZBadgeTone.neutral => (t.neutralBg, t.neutralText),
    };
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.badge;
    if (!_isVisuallyShown) {
      return widget.child ?? const SizedBox.shrink();
    }

    final useDot = _mode == _ZBadgeAnimMode.hide ? _cachedDot : widget.dot;
    final text = _mode == _ZBadgeAnimMode.hide
        ? _cachedText
        : (_resolveText(widget) ?? _cachedText);
    if (!useDot && text == null) {
      return widget.child ?? const SizedBox.shrink();
    }

    final (bg, fg) = _colors(t);
    final textStyle = ZTextStyles.tag.copyWith(
      color: fg,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final controller = _controller;
    final isRolling = _mode == _ZBadgeAnimMode.roll &&
        controller != null &&
        _previousText != null &&
        !ZMotion.isReduced(context);

    final Widget badgeWidget = useDot
        ? Container(
            width: t.dotSize,
            height: t.dotSize,
            decoration: BoxDecoration(
              color: bg,
              shape: BoxShape.circle,
              border: widget.child != null
                  ? Border.all(color: t.borderColor, width: 1)
                  : null,
            ),
          )
        : Container(
            constraints: BoxConstraints(
              minWidth: t.minHeight,
              minHeight: t.minHeight,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 5),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(t.radius),
              border: widget.child != null
                  ? Border.all(color: t.borderColor, width: 1)
                  : null,
            ),
            child: isRolling
                ? ClipRect(
                    child: AnimatedBuilder(
                      animation: controller,
                      builder: (context, _) {
                        final enterT = ZMotion.curve(context, (m) => m.enter)
                            .transform(controller.value);
                        final exitT = ZMotion.curve(context, (m) => m.exit)
                            .transform(controller.value);
                        return Stack(
                          alignment: Alignment.center,
                          children: [
                            Positioned.fill(
                              child: Center(
                                child: FractionalTranslation(
                                  translation: Offset(
                                    0,
                                    -1.0 * _rollDirection * exitT,
                                  ),
                                  child: Opacity(
                                    opacity: (1.0 - exitT).clamp(0.0, 1.0),
                                    child: Text(
                                      _previousText!,
                                      maxLines: 1,
                                      softWrap: false,
                                      textHeightBehavior:
                                          ZTextStyles.defaultTextHeightBehavior,
                                      style: textStyle,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            FractionalTranslation(
                              translation: Offset(
                                0,
                                1.0 * _rollDirection * (1.0 - enterT),
                              ),
                              child: Opacity(
                                opacity: enterT.clamp(0.0, 1.0),
                                child: Text(
                                  text!,
                                  maxLines: 1,
                                  softWrap: false,
                                  textHeightBehavior:
                                      ZTextStyles.defaultTextHeightBehavior,
                                  style: textStyle,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  )
                : Text(
                    text!,
                    maxLines: 1,
                    softWrap: false,
                    textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                    style: textStyle,
                  ),
          );

    Widget semanticBadge = Semantics(
      label: widget.semanticLabel ?? (useDot ? null : text),
      child: badgeWidget,
    );

    if (controller != null &&
        _mode != _ZBadgeAnimMode.none &&
        _mode != _ZBadgeAnimMode.roll &&
        !ZMotion.isReduced(context)) {
      semanticBadge = AnimatedBuilder(
        animation: controller,
        child: semanticBadge,
        builder: (context, child) {
          final v = controller.value;
          if (_mode == _ZBadgeAnimMode.pulse) {
            return Transform.scale(
              scale: _pulseTween.transform(v),
              child: child,
            );
          }
          final curved = _mode == _ZBadgeAnimMode.hide
              ? ZMotion.curve(context, (m) => m.exit).flipped.transform(v)
              : ZMotion.curve(context, (m) => m.enter).transform(v);
          return Opacity(
            opacity: curved.clamp(0.0, 1.0),
            child: Transform.scale(
              scale: 0.5 + 0.5 * curved,
              child: child,
            ),
          );
        },
      );
    }

    if (widget.child == null) return semanticBadge;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        widget.child!,
        Positioned(
          top: (useDot ? -2.0 : -6.0) + widget.offset.dy,
          right: (useDot ? -2.0 : -8.0) + widget.offset.dx,
          child: IgnorePointer(child: semanticBadge),
        ),
      ],
    );
  }
}
