import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import '../../core/theme/theme.dart';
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

  @override
  State<ZSideBar> createState() => _ZSideBarState();
}

class _ZSideBarState extends State<ZSideBar>
    with SingleTickerProviderStateMixin {
  static const double _indicatorHeight = 20.0;

  final GlobalKey _stackKey = GlobalKey();
  final Map<int, GlobalKey> _itemKeys = <int, GlobalKey>{};

  ScrollController? _attachedExternalController;
  AnimationController? _indicatorController;
  double _scrollOffset = 0.0;
  double? _indicatorContentTop;
  double _targetContentTop = 0.0;
  double? _lastMaxWidth;
  TextScaler? _lastTextScaler;
  bool _usingEstimate = true;
  bool _hasMeasuredInitial = false;
  bool _measureScheduled = false;
  bool _pendingAnimate = false;

  GlobalKey _keyForItem(int index) =>
      _itemKeys.putIfAbsent(index, GlobalKey.new);

  double _estimateContentTop(int index) =>
      index * widget.itemMinHeight +
      (widget.itemMinHeight - _indicatorHeight) / 2;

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
    _indicatorContentTop = _targetContentTop;
    _scheduleMeasure(animate: false);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = ZMotion.isReduced(context);
    if (reduced &&
        _indicatorController != null &&
        _indicatorController!.isAnimating) {
      _indicatorController!.stop();
      _indicatorContentTop = _targetContentTop;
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
    _indicatorController
      ?..removeListener(_handleIndicatorTick)
      ..removeStatusListener(_handleIndicatorStatus)
      ..dispose();
    super.dispose();
  }

  AnimationController _ensureIndicatorController() {
    return _indicatorController ??= AnimationController.unbounded(vsync: this)
      ..addListener(_handleIndicatorTick)
      ..addStatusListener(_handleIndicatorStatus);
  }

  void _handleExternalScroll() {
    if (!mounted) return;
    final external = widget.scrollController;
    if (external == null || external.positions.length != 1) return;
    final next = external.offset;
    if (next != _scrollOffset) {
      setState(() => _scrollOffset = next);
      if (_usingEstimate) {
        _scheduleMeasure(animate: false);
      }
    }
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification.depth != 0 || !mounted) return false;
    final next = notification.metrics.pixels;
    if (next != _scrollOffset) {
      setState(() => _scrollOffset = next);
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

  void _handleIndicatorTick() {
    final controller = _indicatorController;
    if (controller == null || !mounted) return;
    setState(() => _indicatorContentTop = controller.value);
  }

  void _handleIndicatorStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed &&
        mounted &&
        _indicatorContentTop != _targetContentTop) {
      setState(() => _indicatorContentTop = _targetContentTop);
    }
  }

  double? _measureItemContentTop(int index, double scrollOffset) {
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
    return offset.dy +
        (itemBox.size.height - _indicatorHeight) / 2 +
        scrollOffset;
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
          _measureItemContentTop(widget.activeIndex, effectiveOffset);
      _usingEstimate = measured == null;
      final target = measured ?? _estimateContentTop(widget.activeIndex);
      final from = _indicatorContentTop ?? target;
      _hasMeasuredInitial = true;
      _targetContentTop = target;

      if (!shouldAnimate ||
          ZMotion.isReduced(context) ||
          (from - target).abs() < 0.5) {
        _indicatorController?.stop();
        if (_indicatorContentTop != target || offsetChanged) {
          setState(() => _indicatorContentTop = target);
        }
        return;
      }

      if (offsetChanged) {
        setState(() {});
      }
      final controller = _ensureIndicatorController()..stop();
      controller.animateWith(
        SpringSimulation(
          ZMotion.of(context).fastSpatial,
          from,
          target,
          0.0,
          tolerance: ZMotion.pixelTolerance,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final pressedBg = Color.lerp(t.bgPage, t.textPrimary, 0.05)!;
    final indicatorTop =
        (_indicatorContentTop ?? _estimateContentTop(widget.activeIndex)) -
            _scrollOffset;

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
                            final normalBg = selected ? t.surface : t.bgPage;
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
                                    normalColor: normalBg,
                                    pressedColor:
                                        selected ? normalBg : pressedBg,
                                    minHeight: widget.itemMinHeight,
                                    excludeSemantics: true,
                                    onTap: () {
                                      if (item.disabled || selected) return;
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
                    top: indicatorTop,
                    child: IgnorePointer(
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
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
