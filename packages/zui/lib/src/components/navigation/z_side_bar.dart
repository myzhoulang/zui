import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import '../../core/theme/theme.dart';
import '../../internal/z_motion_primitives.dart';
import '../../internal/z_pressable.dart';
import '../basic/z_badge.dart';

/// [ZSideBar] 单项数据模型。
class ZSideBarItem {
  const ZSideBarItem({
    required this.label,
    this.icon,
    this.badgeCount,
    this.badgeDot = false,
    this.badgeText,
    this.disabled = false,
    this.semanticLabel,
  });

  final String label;
  final Widget? icon;
  final int? badgeCount;
  final bool badgeDot;
  final String? badgeText;
  final bool disabled;
  final String? semanticLabel;
}

/// 垂直分类侧边导航栏（适配商城/差旅筛选/设置分区等左侧菜单）。
class ZSideBar extends StatefulWidget {
  const ZSideBar({
    super.key,
    required this.items,
    required this.activeIndex,
    required this.onChanged,
    this.width = 92.0,
    this.itemMinHeight = 52.0,
    this.scrollController,
    this.itemBuilder,
  }) : assert(items.length > 0, 'ZSideBar requires at least 1 item.');

  final List<ZSideBarItem> items;
  final int activeIndex;
  final ValueChanged<int> onChanged;
  final double width;
  final double itemMinHeight;
  final ScrollController? scrollController;
  final Widget Function(
    BuildContext context,
    int index,
    ZSideBarItem item,
    bool selected,
  )? itemBuilder;

  static Key itemKey(int index) => ValueKey<String>('z_side_bar_item_$index');
  static Key indicatorKey(int index) =>
      ValueKey<String>('z_side_bar_indicator_$index');

  /// 测试辅助：共享滑动白底背景层键。
  @visibleForTesting
  static const Key pillKey = ValueKey<String>('z_side_bar_pill');

  @override
  State<ZSideBar> createState() => _ZSideBarState();
}

class _ZSideBarPillState {
  const _ZSideBarPillState({
    required this.top,
    required this.height,
    required this.scrollOffset,
  });

  final double top;
  final double height;
  final double scrollOffset;

  _ZSideBarPillState copyWith({
    double? top,
    double? height,
    double? scrollOffset,
  }) =>
      _ZSideBarPillState(
        top: top ?? this.top,
        height: height ?? this.height,
        scrollOffset: scrollOffset ?? this.scrollOffset,
      );
}

class _ZSideBarState extends State<ZSideBar> with TickerProviderStateMixin {
  static const double _indicatorHeight = 20.0;

  final GlobalKey _stackKey = GlobalKey();
  final Map<int, GlobalKey> _itemKeys = <int, GlobalKey>{};

  ScrollController? _attachedExternalController;
  AnimationController? _topController;
  AnimationController? _heightController;
  late final ValueNotifier<_ZSideBarPillState> _pillState;

  double _scrollOffset = 0.0;
  double _targetContentTop = 0.0;
  double _targetHeight = 0.0;
  double? _lastMaxWidth;
  TextScaler? _lastTextScaler;
  bool _usingEstimate = true;
  bool _hasMeasuredInitial = false;
  bool _measureScheduled = false;
  bool _pendingAnimate = false;

  GlobalKey _keyForItem(int index) =>
      _itemKeys.putIfAbsent(index, GlobalKey.new);

  double _estimateContentTop(int index) => index * widget.itemMinHeight;

  double _estimateHeight() => widget.itemMinHeight;

  double? _readActiveScrollOffset() {
    final external = widget.scrollController;
    if (external != null && external.positions.length == 1) {
      return external.offset;
    }
    final primary = PrimaryScrollController.maybeOf(context);
    if (external == null && primary != null && primary.positions.length == 1) {
      return primary.offset;
    }
    return null;
  }

  void _syncControllerListener() {
    final next = widget.scrollController;
    if (identical(_attachedExternalController, next)) return;
    _attachedExternalController?.removeListener(_handleExternalScroll);
    _attachedExternalController = next;
    _attachedExternalController?.addListener(_handleExternalScroll);
  }

  @override
  void initState() {
    super.initState();
    _syncControllerListener();
    _targetContentTop = _estimateContentTop(widget.activeIndex);
    _targetHeight = _estimateHeight();
    _pillState = ValueNotifier<_ZSideBarPillState>(
      _ZSideBarPillState(
        top: _targetContentTop,
        height: _targetHeight,
        scrollOffset: _scrollOffset,
      ),
    );
    _scheduleMeasure(animate: false);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = ZMotion.isReduced(context);
    if (reduced) {
      final topAnimating = _topController?.isAnimating == true;
      final heightAnimating = _heightController?.isAnimating == true;
      if (topAnimating || heightAnimating) {
        _topController?.stop();
        _heightController?.stop();
        _pillState.value = _pillState.value.copyWith(
          top: _targetContentTop,
          height: _targetHeight,
          scrollOffset: _scrollOffset,
        );
      }
    }
    final scaler = MediaQuery.textScalerOf(context);
    if (_lastTextScaler != null && _lastTextScaler != scaler) {
      _lastTextScaler = scaler;
      if (_hasMeasuredInitial) {
        _scheduleMeasure(animate: false);
      }
    } else {
      _lastTextScaler = scaler;
    }
  }

  @override
  void didUpdateWidget(ZSideBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollController != widget.scrollController) {
      _syncControllerListener();
      final offset = _readActiveScrollOffset();
      if (offset != null) {
        _scrollOffset = offset;
        _pillState.value = _pillState.value.copyWith(scrollOffset: offset);
      }
      _scheduleMeasure(animate: false);
    }
    if (oldWidget.items.length != widget.items.length) {
      _itemKeys.removeWhere((k, _) => k >= widget.items.length);
    }
    if (oldWidget.activeIndex != widget.activeIndex) {
      _scheduleMeasure(animate: _hasMeasuredInitial);
    } else if (oldWidget.items.length != widget.items.length ||
        oldWidget.itemMinHeight != widget.itemMinHeight) {
      _scheduleMeasure(animate: false);
    }
  }

  @override
  void dispose() {
    _attachedExternalController?.removeListener(_handleExternalScroll);
    _attachedExternalController = null;
    _topController
      ?..removeListener(_handleTopTick)
      ..removeStatusListener(_handleTopStatus)
      ..dispose();
    _heightController
      ?..removeListener(_handleHeightTick)
      ..removeStatusListener(_handleHeightStatus)
      ..dispose();
    _pillState.dispose();
    super.dispose();
  }

  AnimationController _ensureTopController() {
    return _topController ??= AnimationController.unbounded(vsync: this)
      ..addListener(_handleTopTick)
      ..addStatusListener(_handleTopStatus);
  }

  AnimationController _ensureHeightController() {
    return _heightController ??= AnimationController.unbounded(vsync: this)
      ..addListener(_handleHeightTick)
      ..addStatusListener(_handleHeightStatus);
  }

  void _handleExternalScroll() {
    if (!mounted) return;
    final external = widget.scrollController;
    if (external == null || external.positions.length != 1) return;
    final next = external.offset;
    if (next != _scrollOffset) {
      _scrollOffset = next;
      _pillState.value = _pillState.value.copyWith(scrollOffset: next);
      if (_usingEstimate) {
        _scheduleMeasure(animate: false);
      }
    }
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification.depth != 0 || !mounted) return false;
    final next = notification.metrics.pixels;
    if (next != _scrollOffset) {
      _scrollOffset = next;
      _pillState.value = _pillState.value.copyWith(scrollOffset: next);
    }
    if (_usingEstimate) {
      _scheduleMeasure(animate: false);
    }
    return false;
  }

  bool _handleScrollMetricsNotification(
    ScrollMetricsNotification notification,
  ) {
    if (notification.depth != 0 || !mounted) return false;
    if (notification.metrics.pixels != _scrollOffset || _usingEstimate) {
      _scheduleMeasure(animate: false);
    }
    return false;
  }

  bool _handleSizeChanged(SizeChangedLayoutNotification notification) {
    if (!mounted) return false;
    _scheduleMeasure(animate: false);
    return false;
  }

  void _handleTopTick() {
    final controller = _topController;
    if (controller == null || !mounted) return;
    _pillState.value = _pillState.value.copyWith(top: controller.value);
  }

  void _handleTopStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed &&
        mounted &&
        _pillState.value.top != _targetContentTop) {
      _pillState.value = _pillState.value.copyWith(top: _targetContentTop);
    }
  }

  void _handleHeightTick() {
    final controller = _heightController;
    if (controller == null || !mounted) return;
    _pillState.value = _pillState.value.copyWith(height: controller.value);
  }

  void _handleHeightStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed &&
        mounted &&
        _pillState.value.height != _targetHeight) {
      _pillState.value = _pillState.value.copyWith(height: _targetHeight);
    }
  }

  ({double top, double height})? _measureItemContentRect(
    int index,
    double scrollOffset,
  ) {
    final itemBox =
        _itemKeys[index]?.currentContext?.findRenderObject() as RenderBox?;
    final stackBox = _stackKey.currentContext?.findRenderObject() as RenderBox?;
    if (itemBox == null ||
        stackBox == null ||
        !itemBox.hasSize ||
        !stackBox.hasSize ||
        !itemBox.attached ||
        !stackBox.attached) {
      return null;
    }
    final offset = itemBox.localToGlobal(Offset.zero, ancestor: stackBox);
    return (
      top: offset.dy + scrollOffset,
      height: itemBox.size.height,
    );
  }

  void _scheduleMeasure({required bool animate}) {
    _pendingAnimate = _pendingAnimate || animate;
    if (_measureScheduled) return;
    _measureScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measureScheduled = false;
      final shouldAnimate = _pendingAnimate;
      _pendingAnimate = false;
      if (!mounted) return;

      final liveOffset = _readActiveScrollOffset();
      final effectiveOffset = liveOffset ?? _scrollOffset;
      final offsetChanged = effectiveOffset != _scrollOffset;
      if (offsetChanged) {
        _scrollOffset = effectiveOffset;
      }

      final measured =
          _measureItemContentRect(widget.activeIndex, effectiveOffset);
      _usingEstimate = measured == null;
      final targetTop =
          measured?.top ?? _estimateContentTop(widget.activeIndex);
      final targetHeight = measured?.height ?? _estimateHeight();

      final current = _pillState.value;
      final fromTop = current.top;
      final fromHeight = current.height;
      _hasMeasuredInitial = true;
      _targetContentTop = targetTop;
      _targetHeight = targetHeight;

      final topDelta = (fromTop - targetTop).abs();
      final heightDelta = (fromHeight - targetHeight).abs();

      if (!shouldAnimate ||
          ZMotion.isReduced(context) ||
          (topDelta < 0.5 && heightDelta < 0.5)) {
        _topController?.stop();
        _heightController?.stop();
        if (current.top != targetTop ||
            current.height != targetHeight ||
            offsetChanged) {
          _pillState.value = _ZSideBarPillState(
            top: targetTop,
            height: targetHeight,
            scrollOffset: effectiveOffset,
          );
        }
        return;
      }

      if (offsetChanged) {
        _pillState.value = current.copyWith(scrollOffset: effectiveOffset);
      }

      final spring = ZMotion.of(context).fastSpatial;
      if (topDelta >= 0.5) {
        final topVelocity = _topController?.isAnimating == true
            ? _topController!.velocity
            : 0.0;
        final topController = _ensureTopController()..stop();
        topController.animateWith(
          SpringSimulation(
            spring,
            fromTop,
            targetTop,
            topVelocity,
            tolerance: ZMotion.pixelTolerance,
          ),
        );
      } else {
        _topController?.stop();
        _pillState.value = _pillState.value.copyWith(top: targetTop);
      }

      if (heightDelta >= 0.5) {
        final heightVelocity = _heightController?.isAnimating == true
            ? _heightController!.velocity
            : 0.0;
        final heightController = _ensureHeightController()..stop();
        heightController.animateWith(
          SpringSimulation(
            spring,
            fromHeight,
            targetHeight,
            heightVelocity,
            tolerance: ZMotion.pixelTolerance,
          ),
        );
      } else {
        _heightController?.stop();
        _pillState.value = _pillState.value.copyWith(height: targetHeight);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final pressedBg = Color.lerp(t.bgPage, t.textPrimary, 0.05)!;

    return ColoredBox(
      color: t.bgPage,
      child: SizedBox(
        width: widget.width,
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (_lastMaxWidth != null &&
                _lastMaxWidth != constraints.maxWidth) {
              _scheduleMeasure(animate: false);
            }
            _lastMaxWidth = constraints.maxWidth;

            return ClipRect(
              child: Stack(
                key: _stackKey,
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    child: IgnorePointer(
                      child: ValueListenableBuilder<_ZSideBarPillState>(
                        valueListenable: _pillState,
                        builder: (context, pill, _) {
                          final safeHeight = math.max(0.0, pill.height);
                          return Transform.translate(
                            offset: Offset(0, pill.top - pill.scrollOffset),
                            child: SizedBox(
                              key: ZSideBar.pillKey,
                              height: safeHeight,
                              child: DecoratedBox(
                                decoration: BoxDecoration(color: t.surface),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  NotificationListener<SizeChangedLayoutNotification>(
                    onNotification: _handleSizeChanged,
                    child: NotificationListener<ScrollMetricsNotification>(
                      onNotification: _handleScrollMetricsNotification,
                      child: NotificationListener<ScrollNotification>(
                        onNotification: _handleScrollNotification,
                        child: ListView.builder(
                          controller: widget.scrollController,
                          padding: EdgeInsets.zero,
                          itemCount: widget.items.length,
                          itemBuilder: (itemContext, index) {
                            final item = widget.items[index];
                            final selected = index == widget.activeIndex;
                            final textColor = item.disabled
                                ? t.disabledText
                                : (selected ? t.textPrimary : t.textSecondary);

                            final hasBadge = item.badgeDot ||
                                (item.badgeText != null &&
                                    item.badgeText!.isNotEmpty) ||
                                (item.badgeCount != null &&
                                    item.badgeCount! > 0);

                            Widget content;
                            if (widget.itemBuilder != null) {
                              content = widget.itemBuilder!(
                                itemContext,
                                index,
                                item,
                                selected,
                              );
                            } else {
                              final textWidget = Text(
                                item.label,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                textHeightBehavior:
                                    ZTextStyles.defaultTextHeightBehavior,
                                style: ZTextStyles.body.copyWith(
                                  color: textColor,
                                  fontWeight: selected
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                ),
                              );

                              final labelWithBadge = hasBadge
                                  ? ZBadge(
                                      count: item.badgeCount,
                                      content: item.badgeText,
                                      dot: item.badgeDot,
                                      offset: const Offset(4, -2),
                                      child: textWidget,
                                    )
                                  : textWidget;

                              content = Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: ZSpacing.s2,
                                  vertical: ZSpacing.s3,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    if (item.icon != null) ...[
                                      IconTheme(
                                        data: IconThemeData(
                                          size: 18,
                                          color: textColor,
                                        ),
                                        child: item.icon!,
                                      ),
                                      const SizedBox(height: ZSpacing.s1),
                                    ],
                                    labelWithBadge,
                                  ],
                                ),
                              );
                            }

                            return SizeChangedLayoutNotifier(
                              child: KeyedSubtree(
                                key: _keyForItem(index),
                                child: Semantics(
                                  selected: selected,
                                  enabled: !item.disabled,
                                  label: item.semanticLabel ?? item.label,
                                  child: ZPressable(
                                    key: ZSideBar.itemKey(index),
                                    disabled: item.disabled,
                                    normalColor: Colors.transparent,
                                    pressedColor: selected
                                        ? Colors.transparent
                                        : pressedBg,
                                    minHeight: widget.itemMinHeight,
                                    excludeSemantics: true,
                                    onTap: () {
                                      if (item.disabled || selected) return;
                                      ZHaptics.selectionClick(context);
                                      widget.onChanged(index);
                                    },
                                    child: Center(child: content),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    top: 0,
                    child: IgnorePointer(
                      child: ValueListenableBuilder<_ZSideBarPillState>(
                        valueListenable: _pillState,
                        builder: (context, pill, child) {
                          final safeHeight = math.max(0.0, pill.height);
                          final indicatorTop = pill.top +
                              (safeHeight - _indicatorHeight) / 2 -
                              pill.scrollOffset;
                          return Transform.translate(
                            offset: Offset(0, indicatorTop),
                            child: child,
                          );
                        },
                        child: DecoratedBox(
                          key: ZSideBar.indicatorKey(widget.activeIndex),
                          decoration: BoxDecoration(
                            color: t.primary,
                            borderRadius: const BorderRadius.horizontal(
                              right: Radius.circular(ZRadius.pill),
                            ),
                          ),
                          child: const SizedBox(
                            width: 3,
                            height: _indicatorHeight,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
