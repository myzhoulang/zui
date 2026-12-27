import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import '../../core/l10n/z_locale_controller.dart';
import '../../core/theme/theme.dart';

/// [ZFloatingPanel] 控制器。
class ZFloatingPanelController extends ChangeNotifier {
  double _height = 0;
  int _anchorIndex = 0;
  void Function(double height)? _onAnimateToHeight;
  void Function(int index)? _onAnimateToAnchor;

  /// 当前面板高度。
  double get height => _height;

  /// 当前吸附的锚点索引。
  int get anchorIndex => _anchorIndex;

  void _attach({
    required void Function(double height) onAnimateToHeight,
    required void Function(int index) onAnimateToAnchor,
  }) {
    _onAnimateToHeight = onAnimateToHeight;
    _onAnimateToAnchor = onAnimateToAnchor;
  }

  void _detach() {
    _onAnimateToHeight = null;
    _onAnimateToAnchor = null;
  }

  void _syncState({
    required double height,
    required int anchorIndex,
    bool notify = false,
  }) {
    final changed = _height != height || _anchorIndex != anchorIndex;
    _height = height;
    _anchorIndex = anchorIndex;
    if (notify && changed) {
      notifyListeners();
    }
  }

  /// 动画调整面板到指定高度。
  void animateToHeight(double height) {
    _onAnimateToHeight?.call(height);
  }

  /// 动画吸附到指定锚点索引。
  void animateToAnchor(int index) {
    _onAnimateToAnchor?.call(index);
  }
}

/// 可拖拽多锚点浮动面板（契合地图叫车、列表联动等场景）。
class ZFloatingPanel extends StatefulWidget {
  const ZFloatingPanel({
    super.key,
    required this.child,
    this.anchors,
    this.initialAnchorIndex = 0,
    this.controller,
    this.header,
    this.showDragHandle = true,
    this.contentDraggable = true,
    this.useSafeArea = true,
    this.onHeightChanged,
    this.onAnchorChanged,
  });

  final Widget child;
  final List<double>? anchors;
  final int initialAnchorIndex;
  final ZFloatingPanelController? controller;
  final Widget? header;
  final bool showDragHandle;
  final bool contentDraggable;
  final bool useSafeArea;
  final ValueChanged<double>? onHeightChanged;
  final ValueChanged<int>? onAnchorChanged;

  static const Key rootKey = ValueKey<String>('z_floating_panel_root');
  static const Key handleKey = ValueKey<String>('z_floating_panel_handle');
  static const Key contentKey = ValueKey<String>('z_floating_panel_content');

  /// 测试辅助：返回当前持有的懒加载 [AnimationController]（首次动画前为 null）。
  @visibleForTesting
  static AnimationController? debugAnimationControllerOf(
    State<ZFloatingPanel> state,
  ) {
    return (state as _ZFloatingPanelState)._animationController;
  }

  @override
  State<ZFloatingPanel> createState() => _ZFloatingPanelState();
}

class _ZFloatingPanelState extends State<ZFloatingPanel>
    with SingleTickerProviderStateMixin {
  AnimationController? _animationController;
  double? _currentHeight;
  double _targetHeight = 0;
  double _rawDragHeight = 0;
  double _lastMaxHeight = 0;
  int _anchorIndex = 0;
  int _dragStartAnchorIndex = 0;
  List<double> _resolvedAnchors = const [100.0];

  @override
  void initState() {
    super.initState();
    _anchorIndex = widget.initialAnchorIndex;
    _attachController(widget.controller);
  }

  @override
  void didUpdateWidget(ZFloatingPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?._detach();
      _attachController(widget.controller);
    }
  }

  @override
  void dispose() {
    widget.controller?._detach();
    _animationController
      ?..removeListener(_handleAnimationTick)
      ..removeStatusListener(_handleAnimationStatus)
      ..dispose();
    super.dispose();
  }

  AnimationController _ensureController() {
    return _animationController ??= AnimationController.unbounded(vsync: this)
      ..addListener(_handleAnimationTick)
      ..addStatusListener(_handleAnimationStatus);
  }

  void _attachController(ZFloatingPanelController? controller) {
    controller?._attach(
      onAnimateToHeight: _animateToHeight,
      onAnimateToAnchor: _animateToAnchor,
    );
  }

  void _handleAnimationTick() {
    final controller = _animationController;
    if (controller == null || !mounted) return;
    final next = _lastMaxHeight > 0
        ? controller.value
            .clamp(math.min(48.0, _lastMaxHeight), _lastMaxHeight)
            .toDouble()
        : controller.value;
    setState(() {
      _currentHeight = next;
    });
    widget.controller?._syncState(
      height: next,
      anchorIndex: _anchorIndex,
      notify: true,
    );
    widget.onHeightChanged?.call(next);
  }

  void _handleAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted) {
      setState(() => _currentHeight = _targetHeight);
      widget.controller?._syncState(
        height: _targetHeight,
        anchorIndex: _anchorIndex,
        notify: true,
      );
      widget.onHeightChanged?.call(_targetHeight);
    }
  }

  List<double> _computeAnchors(double maxHeight) {
    final raw = (widget.anchors != null && widget.anchors!.isNotEmpty)
        ? widget.anchors!
        : <double>[100.0, maxHeight * 0.45, maxHeight * 0.75];

    final sorted = raw
        .map<double>(
          (h) => h.clamp(math.min(48.0, maxHeight), maxHeight).toDouble(),
        )
        .toSet()
        .toList()
      ..sort();
    if (sorted.isEmpty) {
      return <double>[maxHeight];
    }
    return sorted;
  }

  int _nearestAnchorIndex(double height) {
    var bestIndex = 0;
    var bestDiff = (height - _resolvedAnchors[0]).abs();
    for (var i = 1; i < _resolvedAnchors.length; i++) {
      final diff = (height - _resolvedAnchors[i]).abs();
      if (diff < bestDiff) {
        bestDiff = diff;
        bestIndex = i;
      }
    }
    return bestIndex;
  }

  void _animateToHeight(
    double targetHeight, {
    int? targetAnchorIndex,
    double velocity = 0.0,
  }) {
    final minH = _resolvedAnchors.first;
    final maxH = _resolvedAnchors.last;
    final clamped = targetHeight.clamp(minH, maxH).toDouble();
    final nextAnchor = targetAnchorIndex ?? _nearestAnchorIndex(clamped);
    final anchorChanged = nextAnchor != _anchorIndex;
    _anchorIndex = nextAnchor;
    _targetHeight = clamped;

    final start = _currentHeight ?? clamped;
    if (ZMotion.isReduced(context) || (start - clamped).abs() < 0.5) {
      _animationController?.stop();
      setState(() => _currentHeight = clamped);
      widget.controller?._syncState(
        height: clamped,
        anchorIndex: _anchorIndex,
        notify: true,
      );
      widget.onHeightChanged?.call(clamped);
      if (anchorChanged) {
        widget.onAnchorChanged?.call(_anchorIndex);
      }
      return;
    }

    final controller = _ensureController()..stop();
    controller.animateWith(
      SpringSimulation(
        ZMotion.of(context).defaultSpatial,
        start,
        clamped,
        velocity.clamp(-2500.0, 2500.0),
        tolerance: ZMotion.pixelTolerance,
      ),
    );
    if (anchorChanged) {
      widget.onAnchorChanged?.call(_anchorIndex);
    }
  }

  void _animateToAnchor(int index, {double velocity = 0.0}) {
    if (_resolvedAnchors.isEmpty) return;
    final clampedIndex = index.clamp(0, _resolvedAnchors.length - 1);
    _animateToHeight(
      _resolvedAnchors[clampedIndex],
      targetAnchorIndex: clampedIndex,
      velocity: velocity,
    );
  }

  void _handleDragStart(DragStartDetails details) {
    _animationController?.stop();
    _dragStartAnchorIndex = _anchorIndex;
    _rawDragHeight = _currentHeight ?? _resolvedAnchors.first;
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    final minH = _resolvedAnchors.first;
    final maxH = _resolvedAnchors.last;
    _rawDragHeight -= details.delta.dy;
    double next;
    if (_rawDragHeight < minH) {
      next = minH -
          ZMotion.rubberBand(
            minH - _rawDragHeight,
            math.max(minH * 0.5, 60.0),
          );
    } else if (_rawDragHeight > maxH) {
      next = maxH +
          ZMotion.rubberBand(
            _rawDragHeight - maxH,
            math.max(_lastMaxHeight - maxH, 60.0),
          );
    } else {
      next = _rawDragHeight;
    }
    if (_lastMaxHeight > 0) {
      next = next
          .clamp(math.min(48.0, _lastMaxHeight), _lastMaxHeight)
          .toDouble();
    }
    if (next == _currentHeight) return;
    setState(() => _currentHeight = next);
    widget.controller?._syncState(
      height: next,
      anchorIndex: _anchorIndex,
      notify: true,
    );
    widget.onHeightChanged?.call(next);
  }

  void _handleDragEnd(DragEndDetails details) {
    final vy = details.primaryVelocity ?? 0.0;
    final current = _currentHeight ?? _resolvedAnchors.first;
    final int targetIndex;
    if (vy < -300) {
      targetIndex = math.min(
        _resolvedAnchors.length - 1,
        _dragStartAnchorIndex + 1,
      );
    } else if (vy > 300) {
      targetIndex = math.max(0, _dragStartAnchorIndex - 1);
    } else {
      targetIndex = _nearestAnchorIndex(current);
    }
    _animateToAnchor(targetIndex, velocity: -vy);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final l10n = context.zL10n;
    final bottomInset =
        widget.useSafeArea ? MediaQuery.paddingOf(context).bottom : 0.0;
    final shadowColor = ZTokens.pureDark.withValues(
      alpha: t.brightness == Brightness.dark ? 0.45 : 0.10,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxHeight = constraints.hasBoundedHeight
            ? constraints.maxHeight
            : MediaQuery.sizeOf(context).height * 0.75;
        _lastMaxHeight = maxHeight;
        final anchors = _computeAnchors(maxHeight);
        _resolvedAnchors = anchors;

        final safeInitialIndex =
            widget.initialAnchorIndex.clamp(0, anchors.length - 1);
        final height = (_currentHeight ?? anchors[safeInitialIndex])
            .clamp(math.min(48.0, maxHeight), maxHeight)
            .toDouble();
        if (_currentHeight == null) {
          _anchorIndex = safeInitialIndex;
          _currentHeight = height;
          widget.controller?._syncState(
            height: height,
            anchorIndex: _anchorIndex,
          );
        }

        final headerArea = GestureDetector(
          key: ZFloatingPanel.handleKey,
          behavior: HitTestBehavior.opaque,
          onVerticalDragStart: _handleDragStart,
          onVerticalDragUpdate: _handleDragUpdate,
          onVerticalDragEnd: _handleDragEnd,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.showDragHandle)
                Semantics(
                  label: l10n.floatingPanelDragHandleSemantic,
                  child: Padding(
                    padding: const EdgeInsets.only(
                      top: ZSpacing.s2,
                      bottom: ZSpacing.s2,
                    ),
                    child: Center(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: t.textPlaceholder,
                          borderRadius: const BorderRadius.all(
                            Radius.circular(ZRadius.pill),
                          ),
                        ),
                        child: const SizedBox(width: 36, height: 4),
                      ),
                    ),
                  ),
                ),
              if (widget.header != null) widget.header!,
            ],
          ),
        );

        Widget content = Expanded(
          key: ZFloatingPanel.contentKey,
          child: Padding(
            padding: EdgeInsets.only(bottom: bottomInset),
            child: widget.child,
          ),
        );

        if (widget.contentDraggable) {
          content = Expanded(
            key: ZFloatingPanel.contentKey,
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onVerticalDragStart: _handleDragStart,
              onVerticalDragUpdate: _handleDragUpdate,
              onVerticalDragEnd: _handleDragEnd,
              child: Padding(
                padding: EdgeInsets.only(bottom: bottomInset),
                child: widget.child,
              ),
            ),
          );
        }

        return Align(
          alignment: Alignment.bottomCenter,
          child: SizedBox(
            key: ZFloatingPanel.rootKey,
            width: double.infinity,
            height: height,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(ZRadius.lg),
                ),
                border: Border(
                  top: BorderSide(color: t.border, width: 0.5),
                ),
                boxShadow: [
                  BoxShadow(
                    color: shadowColor,
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(ZRadius.lg),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    headerArea,
                    content,
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
