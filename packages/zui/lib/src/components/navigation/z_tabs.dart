import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import '../../internal/z_focus_traversal.dart';
import '../../internal/z_motion_primitives.dart';
import '../../internal/z_pressable.dart';

/// 选项卡样式类型（对齐 Vant Tabs `type`）。
enum ZTabsType { line, card }

/// 选项卡排列方向：横向（默认）或竖向侧边栏。
enum ZTabsDirection { horizontal, vertical }

/// 横向选项卡对齐方式：
/// - [even] 等宽分布（默认）
/// - [shrink] 收缩靠左排列（Vant `shrink`）
/// - [spaceBetween] 两端对齐（设计稿「单程 / 往返 / 多程」形态）
enum ZTabsAlignment { even, shrink, spaceBetween }

/// 单个选项卡定义（对齐 Vant `van-tab`）。
class ZTabPane {
  const ZTabPane({
    required this.title,
    this.name,
    this.content,
    this.builder,
    this.titleBuilder,
    this.icon,
    this.disabled = false,
    this.dot = false,
    this.badge,
  });

  final String title;
  final String? name;
  final Widget? content;
  final WidgetBuilder? builder;
  final Widget Function(BuildContext context, bool active)? titleBuilder;
  final Widget? icon;
  final bool disabled;
  final bool dot;
  final String? badge;
}

/// 选项卡组件：基于当前设计稿（加粗深色激活标题 + 品牌色圆角胶囊下划线）
/// 并完整对齐 Vant 4 Tabs 能力，额外支持竖向排列与滚动自动高亮（`scrollspy`）。
/// 仅引用组件层 tokens（`context.zTokens.tabs`）。
class ZTabs extends StatefulWidget {
  const ZTabs({
    super.key,
    required this.tabs,
    this.activeIndex,
    this.activeName,
    this.initialIndex = 0,
    this.initialName,
    this.type = ZTabsType.line,
    this.direction = ZTabsDirection.horizontal,
    this.alignment = ZTabsAlignment.even,
    this.shrink = false,
    this.border = false,
    this.ellipsis = true,
    this.swipeThreshold = 5,
    this.color,
    this.background,
    this.titleActiveColor,
    this.titleInactiveColor,
    this.lineWidth,
    this.lineHeight,
    this.verticalNavWidth,
    this.contentHeight,
    this.navLeft,
    this.navRight,
    this.duration,
    this.animated = false,
    this.swipeable = false,
    this.lazyRender = true,
    this.sticky = false,
    this.scrollspy = false,
    this.scrollspyOffset = 0,
    this.scrollController,
    this.onChange,
    this.onClickTab,
    this.onDisabledTap,
    this.beforeChange,
  });

  final List<ZTabPane> tabs;
  final int? activeIndex;
  final String? activeName;
  final int initialIndex;
  final String? initialName;
  final ZTabsType type;
  final ZTabsDirection direction;
  final ZTabsAlignment alignment;
  final bool shrink;
  final bool border;
  final bool ellipsis;
  final int swipeThreshold;
  final Color? color;
  final Color? background;
  final Color? titleActiveColor;
  final Color? titleInactiveColor;
  final double? lineWidth;
  final double? lineHeight;
  final double? verticalNavWidth;
  final double? contentHeight;
  final Widget? navLeft;
  final Widget? navRight;
  final Duration? duration;
  final bool animated;
  final bool swipeable;
  final bool lazyRender;
  final bool sticky;
  final bool scrollspy;
  final double scrollspyOffset;
  final ScrollController? scrollController;
  final ValueChanged<int>? onChange;
  final void Function(int index, String? name, String title)? onClickTab;
  final void Function(int index, String? name, String title)? onDisabledTap;
  final FutureOr<bool> Function(int targetIndex, String? targetName)?
      beforeChange;

  /// 测试辅助：横向 `line` 指示条键。
  @visibleForTesting
  static const Key indicatorKey = ValueKey<String>('z_tabs_indicator');

  @override
  State<ZTabs> createState() => _ZTabsState();
}

class _ZTabsState extends State<ZTabs> with SingleTickerProviderStateMixin {
  static const Curve _leadingCurve = Interval(
    0.0,
    0.65,
    curve: Curves.easeOutCubic,
  );
  static const Curve _trailingCurve = Interval(
    0.25,
    1.0,
    curve: Curves.easeInOutCubic,
  );

  late int _activeIndex;
  late Set<int> _renderedIndices;
  late List<GlobalKey> _tabKeys;
  late List<GlobalKey> _sectionKeys;
  final GlobalKey _navRowKey = GlobalKey();
  final GlobalKey _viewportKey = GlobalKey();

  final ScrollController _navScrollController = ScrollController();
  PageController? _pageController;
  ScrollController? _ownedScrollController;
  AnimationController? _indicatorController;

  bool _isProgrammaticScroll = false;
  int _changeToken = 0;
  int _scrollToken = 0;
  bool _pageSwitchingFromTap = false;

  double? _fromLeft;
  double? _fromRight;
  double? _targetLeft;
  double? _targetRight;
  bool _movingRight = true;
  double? _lastNavWidth;
  bool _measureScheduled = false;
  bool _pendingAnimate = false;

  Duration _effectiveDuration(BuildContext context) => widget.duration != null
      ? ZMotion.resolve(context, widget.duration!)
      : ZMotion.duration(context, (m) => m.normal);

  ({double left, double right})? _currentIndicatorBounds() {
    final targetLeft = _targetLeft;
    final targetRight = _targetRight;
    if (targetLeft == null || targetRight == null) return null;
    final controller = _indicatorController;
    final fromLeft = _fromLeft;
    final fromRight = _fromRight;
    if (controller == null ||
        fromLeft == null ||
        fromRight == null ||
        (!controller.isAnimating && controller.value >= 1.0)) {
      return (left: targetLeft, right: targetRight);
    }
    final t = controller.value.clamp(0.0, 1.0);
    final leadT = _leadingCurve.transform(t);
    final trailT = _trailingCurve.transform(t);
    final double left;
    final double right;
    if (_movingRight) {
      left = fromLeft + (targetLeft - fromLeft) * trailT;
      right = fromRight + (targetRight - fromRight) * leadT;
    } else {
      left = fromLeft + (targetLeft - fromLeft) * leadT;
      right = fromRight + (targetRight - fromRight) * trailT;
    }
    return (left: left, right: math.max(left, right));
  }

  ScrollController get _contentScrollController {
    if (widget.scrollController != null) return widget.scrollController!;
    _ownedScrollController ??= ScrollController();
    return _ownedScrollController!;
  }

  bool get _isControlled =>
      widget.activeIndex != null || widget.activeName != null;

  bool get _isHorizontalScrollable =>
      widget.direction == ZTabsDirection.horizontal &&
      (widget.tabs.length > widget.swipeThreshold ||
          _effectiveAlignment == ZTabsAlignment.shrink);

  ZTabsAlignment get _effectiveAlignment =>
      widget.shrink ? ZTabsAlignment.shrink : widget.alignment;

  bool get _usePageView =>
      widget.swipeable &&
      !widget.scrollspy &&
      widget.direction == ZTabsDirection.horizontal;

  @override
  void initState() {
    super.initState();
    _activeIndex = _resolveInitialIndex();
    _initKeys();
    _renderedIndices = (widget.lazyRender && !widget.scrollspy)
        ? {_activeIndex}
        : Set<int>.from(List.generate(widget.tabs.length, (i) => i));
    if (_usePageView) {
      _pageController = PageController(initialPage: _activeIndex);
    }
    if (widget.scrollspy) {
      _contentScrollController.addListener(_onContentScroll);
    }
    _scheduleIndicatorMeasure(animate: false);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ZMotion.isReduced(context) &&
        _indicatorController != null &&
        _indicatorController!.isAnimating) {
      _indicatorController!.stop();
      _indicatorController!.value = 1.0;
      _fromLeft = _targetLeft;
      _fromRight = _targetRight;
    }
  }

  @override
  void didUpdateWidget(ZTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    var layoutChanged = false;
    var activeChanged = false;
    if (widget.tabs.length != oldWidget.tabs.length) {
      layoutChanged = true;
      _initKeys();
      _activeIndex = _clampIndex(_activeIndex);
      if (!widget.lazyRender || widget.scrollspy) {
        _renderedIndices =
            Set<int>.from(List.generate(widget.tabs.length, (i) => i));
      } else {
        _renderedIndices = _renderedIndices
            .where((i) => i < widget.tabs.length)
            .toSet()
          ..add(_activeIndex);
      }
    }

    if (widget.activeName != oldWidget.activeName ||
        widget.activeIndex != oldWidget.activeIndex) {
      final resolved = _resolveControlledIndex();
      if (resolved != null && resolved != _activeIndex) {
        activeChanged = true;
        _activeIndex = resolved;
        _renderedIndices.add(_activeIndex);
        _syncControllersAfterSwitch(_activeIndex, animate: true);
        if (widget.scrollspy) {
          unawaited(_scrollToSection(_activeIndex));
        }
      }
    }

    if (widget.scrollController != oldWidget.scrollController) {
      oldWidget.scrollController?.removeListener(_onContentScroll);
      if (widget.scrollspy) {
        _contentScrollController.addListener(_onContentScroll);
      }
    } else if (widget.scrollspy != oldWidget.scrollspy) {
      if (widget.scrollspy) {
        _contentScrollController.addListener(_onContentScroll);
        _renderedIndices =
            Set<int>.from(List.generate(widget.tabs.length, (i) => i));
      } else {
        _contentScrollController.removeListener(_onContentScroll);
      }
    }

    if (_usePageView && _pageController == null) {
      _pageController = PageController(initialPage: _activeIndex);
    } else if (!_usePageView && _pageController != null) {
      _pageController!.dispose();
      _pageController = null;
    }

    if (layoutChanged || !activeChanged) {
      _scheduleIndicatorMeasure(animate: activeChanged && !layoutChanged);
    }
  }

  @override
  void dispose() {
    widget.scrollController?.removeListener(_onContentScroll);
    _ownedScrollController?.removeListener(_onContentScroll);
    _ownedScrollController?.dispose();
    _navScrollController.dispose();
    _pageController?.dispose();
    _indicatorController?.dispose();
    super.dispose();
  }

  void _initKeys() {
    _tabKeys = List.generate(widget.tabs.length, (_) => GlobalKey());
    _sectionKeys = List.generate(widget.tabs.length, (_) => GlobalKey());
  }

  int _clampIndex(int index) {
    if (widget.tabs.isEmpty) return 0;
    return index.clamp(0, widget.tabs.length - 1);
  }

  int _resolveInitialIndex() {
    final controlled = _resolveControlledIndex();
    if (controlled != null) return controlled;
    int candidate;
    if (widget.initialName != null) {
      final idx = widget.tabs.indexWhere((e) => e.name == widget.initialName);
      candidate = idx >= 0 ? idx : _clampIndex(widget.initialIndex);
    } else {
      candidate = _clampIndex(widget.initialIndex);
    }
    if (widget.tabs.isNotEmpty && widget.tabs[candidate].disabled) {
      final firstEnabled = widget.tabs.indexWhere((e) => !e.disabled);
      if (firstEnabled >= 0) return firstEnabled;
    }
    return candidate;
  }

  int? _resolveControlledIndex() {
    if (widget.activeName != null) {
      final idx = widget.tabs.indexWhere((e) => e.name == widget.activeName);
      if (idx >= 0) return idx;
    }
    if (widget.activeIndex != null) {
      return _clampIndex(widget.activeIndex!);
    }
    return null;
  }

  void _scheduleIndicatorMeasure({required bool animate}) {
    _pendingAnimate = _pendingAnimate || animate;
    if (_measureScheduled) return;
    _measureScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measureScheduled = false;
      final shouldAnimate = _pendingAnimate;
      _pendingAnimate = false;
      if (!mounted) return;
      _measureIndicator(animate: shouldAnimate);
    });
  }

  void _measureIndicator({required bool animate}) {
    if (widget.direction != ZTabsDirection.horizontal ||
        widget.type != ZTabsType.line ||
        widget.tabs.isEmpty) {
      return;
    }
    final tabBox =
        _tabKeys[_activeIndex].currentContext?.findRenderObject() as RenderBox?;
    final rowBox = _navRowKey.currentContext?.findRenderObject() as RenderBox?;
    if (tabBox == null ||
        rowBox == null ||
        !tabBox.attached ||
        !rowBox.attached) {
      return;
    }
    final topLeft = tabBox.localToGlobal(Offset.zero, ancestor: rowBox);
    final desiredWidth = widget.lineWidth ?? context.zTokens.tabs.lineWidth;
    final nextLeft = topLeft.dx + (tabBox.size.width - desiredWidth) / 2;
    final nextRight = nextLeft + desiredWidth;

    final current = _currentIndicatorBounds();
    if (current == null) {
      setState(() {
        _fromLeft = nextLeft;
        _fromRight = nextRight;
        _targetLeft = nextLeft;
        _targetRight = nextRight;
      });
      return;
    }

    final targetUnchanged = (_targetLeft! - nextLeft).abs() < 0.5 &&
        (_targetRight! - nextRight).abs() < 0.5;
    final deltaLeft = (current.left - nextLeft).abs();
    final deltaRight = (current.right - nextRight).abs();
    if (targetUnchanged && deltaLeft < 0.5 && deltaRight < 0.5) {
      return;
    }

    final effectiveDur = _effectiveDuration(context);
    if (!animate ||
        effectiveDur <= Duration.zero ||
        (deltaLeft < 0.5 && deltaRight < 0.5)) {
      _indicatorController?.stop();
      _indicatorController?.value = 1.0;
      setState(() {
        _fromLeft = nextLeft;
        _fromRight = nextRight;
        _targetLeft = nextLeft;
        _targetRight = nextRight;
      });
      return;
    }

    final created = _indicatorController == null;
    final controller = _indicatorController ??= AnimationController(
      vsync: this,
      duration: effectiveDur,
    );
    _fromLeft = current.left;
    _fromRight = current.right;
    _targetLeft = nextLeft;
    _targetRight = nextRight;
    _movingRight = (nextLeft + nextRight) >= (current.left + current.right);
    controller
      ..duration = effectiveDur
      ..forward(from: 0.0);
    if (created) {
      setState(() {});
    }
  }

  void _scrollTabIntoView(int index) {
    final ctx = _tabKeys[index].currentContext;
    if (ctx == null) return;
    final effectiveDur = _effectiveDuration(context);
    unawaited(
      Scrollable.ensureVisible(
        ctx,
        alignment: 0.5,
        duration: effectiveDur,
        curve: ZMotion.curve(context, (m) => m.effects),
      ),
    );
  }

  void _syncControllersAfterSwitch(int index, {required bool animate}) {
    _scheduleIndicatorMeasure(animate: animate);
    if (_isHorizontalScrollable ||
        widget.direction == ZTabsDirection.vertical) {
      _scrollTabIntoView(index);
    }
    if (_usePageView &&
        _pageController != null &&
        _pageController!.hasClients &&
        _pageController!.page?.round() != index) {
      _pageSwitchingFromTap = true;
      final effectiveDur = _effectiveDuration(context);
      if (animate && effectiveDur > Duration.zero) {
        unawaited(
          _pageController!
              .animateToPage(
                index,
                duration: effectiveDur,
                curve: ZMotion.curve(context, (m) => m.effects),
              )
              .whenComplete(() => _pageSwitchingFromTap = false),
        );
      } else {
        _pageController!.jumpToPage(index);
        _pageSwitchingFromTap = false;
      }
    }
  }

  Future<void> _handleTabTap(int index) async {
    final tab = widget.tabs[index];
    if (tab.disabled) {
      widget.onDisabledTap?.call(index, tab.name, tab.title);
      return;
    }
    widget.onClickTab?.call(index, tab.name, tab.title);

    if (index == _activeIndex) {
      if (widget.scrollspy) {
        await _scrollToSection(index);
      }
      return;
    }

    final token = ++_changeToken;
    if (widget.beforeChange != null) {
      final allowed = await widget.beforeChange!(index, tab.name);
      if (!mounted || token != _changeToken || !allowed) return;
    }

    ZHaptics.selectionClick(context);

    if (!_isControlled) {
      setState(() {
        _activeIndex = index;
        _renderedIndices.add(index);
      });
      widget.onChange?.call(index);
      _syncControllersAfterSwitch(index, animate: true);
      if (widget.scrollspy) {
        await _scrollToSection(index);
      }
      return;
    }

    widget.onChange?.call(index);
  }

  Future<void> _handlePageChanged(int index) async {
    if (_pageSwitchingFromTap || index == _activeIndex) return;
    final tab = widget.tabs[index];
    if (tab.disabled) {
      _pageSwitchingFromTap = true;
      final controller = _pageController;
      if (controller != null) {
        final effectiveDur = _effectiveDuration(context);
        if (effectiveDur > Duration.zero) {
          unawaited(
            controller
                .animateToPage(
                  _activeIndex,
                  duration: effectiveDur,
                  curve: ZMotion.curve(context, (m) => m.effects),
                )
                .whenComplete(() => _pageSwitchingFromTap = false),
          );
        } else {
          controller.jumpToPage(_activeIndex);
          _pageSwitchingFromTap = false;
        }
      }
      widget.onDisabledTap?.call(index, tab.name, tab.title);
      return;
    }

    final token = ++_changeToken;
    if (widget.beforeChange != null) {
      final allowed = await widget.beforeChange!(index, tab.name);
      if (!mounted || token != _changeToken) return;
      if (!allowed) {
        _pageSwitchingFromTap = true;
        final controller = _pageController;
        if (controller != null) {
          final effectiveDur = _effectiveDuration(context);
          if (effectiveDur > Duration.zero) {
            unawaited(
              controller
                  .animateToPage(
                    _activeIndex,
                    duration: effectiveDur,
                    curve: ZMotion.curve(context, (m) => m.effects),
                  )
                  .whenComplete(() => _pageSwitchingFromTap = false),
            );
          } else {
            controller.jumpToPage(_activeIndex);
            _pageSwitchingFromTap = false;
          }
        }
        return;
      }
    }

    ZHaptics.selectionClick(context);

    if (!_isControlled) {
      setState(() {
        _activeIndex = index;
        _renderedIndices.add(index);
      });
    }
    _scheduleIndicatorMeasure(animate: true);
    if (_isHorizontalScrollable) {
      _scrollTabIntoView(index);
    }
    widget.onChange?.call(index);
  }

  Future<void> _scrollToSection(int index) async {
    final controller = _contentScrollController;
    final sectionBox =
        _sectionKeys[index].currentContext?.findRenderObject() as RenderBox?;
    final viewportBox =
        _viewportKey.currentContext?.findRenderObject() as RenderBox?;
    if (!controller.hasClients || sectionBox == null || viewportBox == null) {
      return;
    }
    final deltaY =
        sectionBox.localToGlobal(Offset.zero, ancestor: viewportBox).dy;
    final rawTarget = controller.offset + deltaY - widget.scrollspyOffset;
    final target = rawTarget.clamp(0.0, controller.position.maxScrollExtent);

    final token = ++_scrollToken;
    _isProgrammaticScroll = true;
    try {
      final effectiveDur = _effectiveDuration(context);
      if (effectiveDur > Duration.zero) {
        await controller.animateTo(
          target,
          duration: effectiveDur,
          curve: ZMotion.curve(context, (m) => m.effects),
        );
      } else {
        controller.jumpTo(target);
      }
    } finally {
      if (token == _scrollToken) {
        _isProgrammaticScroll = false;
      }
    }
  }

  void _onContentScroll() {
    if (!widget.scrollspy || _isProgrammaticScroll || widget.tabs.isEmpty) {
      return;
    }
    final controller = _contentScrollController;
    if (!controller.hasClients) return;

    var nextIndex = _activeIndex;
    final pos = controller.position;
    if (pos.maxScrollExtent > 0 && pos.pixels >= pos.maxScrollExtent - 2) {
      for (var i = widget.tabs.length - 1; i >= 0; i--) {
        if (!widget.tabs[i].disabled) {
          nextIndex = i;
          break;
        }
      }
    } else {
      final viewportBox =
          _viewportKey.currentContext?.findRenderObject() as RenderBox?;
      if (viewportBox == null || !viewportBox.attached) return;
      final threshold = widget.scrollspyOffset + 12.0;

      int? candidate;
      for (var i = 0; i < widget.tabs.length; i++) {
        if (widget.tabs[i].disabled) continue;
        final sectionBox =
            _sectionKeys[i].currentContext?.findRenderObject() as RenderBox?;
        if (sectionBox == null || !sectionBox.attached) continue;
        final sectionTop =
            sectionBox.localToGlobal(Offset.zero, ancestor: viewportBox).dy;
        if (sectionTop <= threshold) {
          candidate = i;
        }
      }
      if (candidate != null) {
        nextIndex = candidate;
      } else {
        for (var i = 0; i < widget.tabs.length; i++) {
          if (!widget.tabs[i].disabled) {
            nextIndex = i;
            break;
          }
        }
      }
    }

    if (nextIndex != _activeIndex) {
      setState(() {
        _activeIndex = nextIndex;
        _renderedIndices.add(nextIndex);
      });
      _scheduleIndicatorMeasure(animate: true);
      _scrollTabIntoView(nextIndex);
      widget.onChange?.call(nextIndex);
    }
  }

  Widget _buildTabLabel(
    BuildContext context,
    ZTabPane tab,
    int index,
    ZTabsTokens t,
  ) {
    final active = index == _activeIndex;
    final isCard = widget.type == ZTabsType.card &&
        widget.direction == ZTabsDirection.horizontal;

    final Color textColor;
    if (tab.disabled) {
      textColor = t.disabledText;
    } else if (isCard) {
      textColor = active
          ? (widget.titleActiveColor ?? t.cardActiveText)
          : (widget.titleInactiveColor ?? widget.color ?? t.cardInactiveText);
    } else {
      textColor = active
          ? (widget.titleActiveColor ?? t.activeText)
          : (widget.titleInactiveColor ?? t.inactiveText);
    }

    final textStyle = ZTextStyles.body.copyWith(
      color: textColor,
      fontWeight: active ? FontWeight.w600 : FontWeight.w400,
    );

    Widget labelContent;
    if (tab.titleBuilder != null) {
      labelContent = DefaultTextStyle.merge(
        style: textStyle,
        child: IconTheme(
          data: IconThemeData(size: 16, color: textColor),
          child: tab.titleBuilder!(context, active),
        ),
      );
    } else {
      final text = Text(
        tab.title,
        maxLines: widget.ellipsis ? 1 : null,
        overflow: widget.ellipsis ? TextOverflow.ellipsis : null,
        textAlign: TextAlign.center,
        textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
        style: textStyle,
      );
      if (tab.icon != null) {
        labelContent = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconTheme(
              data: IconThemeData(size: 16, color: textColor),
              child: tab.icon!,
            ),
            const SizedBox(width: ZSpacing.s1),
            Flexible(child: text),
          ],
        );
      } else {
        labelContent = text;
      }
    }

    if (tab.dot || tab.badge != null) {
      labelContent = Stack(
        clipBehavior: Clip.none,
        children: [
          labelContent,
          Positioned(
            right: tab.badge != null ? -14 : -6,
            top: tab.badge != null ? -6 : -2,
            child: tab.badge != null
                ? Container(
                    constraints: const BoxConstraints(minWidth: 14),
                    height: 14,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: t.badgeBg,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      tab.badge!,
                      style: ZTextStyles.tag.copyWith(
                        color: t.badgeText,
                        fontSize: 9,
                        height: 1,
                      ),
                    ),
                  )
                : Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: t.badgeBg,
                      shape: BoxShape.circle,
                    ),
                  ),
          ),
        ],
      );
    }

    return labelContent;
  }

  Widget _buildPaneContent(BuildContext context, int index) {
    final tab = widget.tabs[index];
    if (!_renderedIndices.contains(index)) {
      return const SizedBox.shrink();
    }
    if (tab.builder != null) {
      return tab.builder!(context);
    }
    return tab.content ?? const SizedBox.shrink();
  }

  bool get _hasAnyContent =>
      widget.tabs.any((tab) => tab.content != null || tab.builder != null);

  int get _preferredEnabledTabIndex {
    if (_activeIndex < 0 ||
        _activeIndex >= widget.tabs.length ||
        widget.tabs[_activeIndex].disabled) {
      return 0;
    }
    var enabledBefore = 0;
    for (var i = 0; i < _activeIndex; i++) {
      if (!widget.tabs[i].disabled) {
        enabledBefore++;
      }
    }
    return enabledBefore;
  }

  Widget _buildHorizontalNav(BuildContext context, ZTabsTokens t) {
    final isCard = widget.type == ZTabsType.card;
    final indicatorColor = widget.color ?? t.indicator;
    final navBg = widget.background ?? t.bg;
    final lineW = widget.lineWidth ?? t.lineWidth;
    final lineH = widget.lineHeight ?? t.lineHeight;

    if (isCard) {
      final cardBorderColor = widget.color ?? t.cardBorder;
      return Container(
        color: navBg,
        padding: const EdgeInsets.symmetric(
          horizontal: ZSpacing.s3,
          vertical: ZSpacing.s1,
        ),
        child: Row(
          children: [
            if (widget.navLeft != null) ...[
              widget.navLeft!,
              const SizedBox(width: ZSpacing.s2),
            ],
            Expanded(
              child: Container(
                height: t.cardHeight,
                foregroundDecoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(t.radius),
                  border: Border.all(color: cardBorderColor),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(t.radius),
                  child: ZCompositeFocusGroup(
                    axis: Axis.horizontal,
                    preferredEnabledIndex: _preferredEnabledTabIndex,
                    child: Row(
                      children: [
                        for (var i = 0; i < widget.tabs.length; i++) ...[
                          if (i > 0)
                            Container(width: 1, color: cardBorderColor),
                          Expanded(
                            child: Semantics(
                              selected: i == _activeIndex,
                              child: ZPressable(
                                key: _tabKeys[i],
                                onTap: () => unawaited(_handleTabTap(i)),
                                canRequestFocus: !widget.tabs[i].disabled,
                                showFocusRing: !widget.tabs[i].disabled,
                                mouseCursor: widget.tabs[i].disabled
                                    ? SystemMouseCursors.forbidden
                                    : SystemMouseCursors.click,
                                normalColor: i == _activeIndex
                                    ? (widget.color ?? t.cardActiveBg)
                                    : t.cardInactiveBg,
                                pressedOpacity:
                                    widget.tabs[i].disabled ? 1.0 : 0.85,
                                child: Container(
                                  alignment: Alignment.center,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: ZSpacing.s2,
                                  ),
                                  child: _buildTabLabel(
                                    context,
                                    widget.tabs[i],
                                    i,
                                    t,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (widget.navRight != null) ...[
              const SizedBox(width: ZSpacing.s2),
              widget.navRight!,
            ],
          ],
        ),
      );
    }

    final align = _effectiveAlignment;
    final scrollable = _isHorizontalScrollable;

    Widget buildTabItem(int i) {
      final active = i == _activeIndex;
      final itemPadding = scrollable || align == ZTabsAlignment.shrink
          ? const EdgeInsets.symmetric(horizontal: ZSpacing.s3)
          : align == ZTabsAlignment.spaceBetween
              ? EdgeInsets.zero
              : const EdgeInsets.symmetric(horizontal: ZSpacing.s1);

      final child = Semantics(
        selected: active,
        child: ZPressable(
          key: _tabKeys[i],
          onTap: () => unawaited(_handleTabTap(i)),
          canRequestFocus: !widget.tabs[i].disabled,
          showFocusRing: !widget.tabs[i].disabled,
          mouseCursor: widget.tabs[i].disabled
              ? SystemMouseCursors.forbidden
              : SystemMouseCursors.click,
          borderRadius: BorderRadius.circular(t.radius),
          pressedOpacity: widget.tabs[i].disabled ? 1.0 : 0.8,
          child: Container(
            height: t.height,
            padding: itemPadding,
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: Center(
                    child: _buildTabLabel(context, widget.tabs[i], i, t),
                  ),
                ),
                if (_targetLeft == null)
                  AnimatedContainer(
                    duration: _effectiveDuration(context),
                    width: active ? lineW : 0,
                    height: lineH,
                    decoration: BoxDecoration(
                      color: active ? indicatorColor : Colors.transparent,
                      borderRadius: BorderRadius.circular(lineH / 2),
                    ),
                  )
                else
                  SizedBox(height: lineH),
              ],
            ),
          ),
        ),
      );
      return (!scrollable && align == ZTabsAlignment.even)
          ? Expanded(child: child)
          : child;
    }

    final tabRow = ZCompositeFocusGroup(
      axis: Axis.horizontal,
      preferredEnabledIndex: _preferredEnabledTabIndex,
      child: Row(
        key: _navRowKey,
        mainAxisSize: scrollable ? MainAxisSize.min : MainAxisSize.max,
        mainAxisAlignment: align == ZTabsAlignment.spaceBetween && !scrollable
            ? MainAxisAlignment.spaceBetween
            : MainAxisAlignment.start,
        children: [
          for (var i = 0; i < widget.tabs.length; i++) buildTabItem(i),
        ],
      ),
    );

    final indicatorController = _indicatorController;
    final hasIndicatorBounds = _targetLeft != null && _targetRight != null;

    final rowWithIndicator = Stack(
      children: [
        tabRow,
        if (hasIndicatorBounds)
          if (indicatorController != null)
            AnimatedBuilder(
              animation: indicatorController,
              builder: (context, child) {
                final bounds = _currentIndicatorBounds()!;
                return Positioned(
                  left: bounds.left,
                  bottom: 0,
                  child: SizedBox(
                    key: ZTabs.indicatorKey,
                    width: bounds.right - bounds.left,
                    height: lineH,
                    child: child,
                  ),
                );
              },
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: indicatorColor,
                  borderRadius: BorderRadius.circular(lineH / 2),
                ),
              ),
            )
          else
            Positioned(
              left: _targetLeft!,
              bottom: 0,
              child: SizedBox(
                key: ZTabs.indicatorKey,
                width: math.max(0.0, _targetRight! - _targetLeft!),
                height: lineH,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: indicatorColor,
                    borderRadius: BorderRadius.circular(lineH / 2),
                  ),
                ),
              ),
            ),
      ],
    );

    final navTrack = LayoutBuilder(
      builder: (context, constraints) {
        if (_lastNavWidth != constraints.maxWidth) {
          _lastNavWidth = constraints.maxWidth;
          _scheduleIndicatorMeasure(animate: false);
        }
        return scrollable
            ? SingleChildScrollView(
                controller: _navScrollController,
                scrollDirection: Axis.horizontal,
                child: rowWithIndicator,
              )
            : rowWithIndicator;
      },
    );

    final navPadding = align == ZTabsAlignment.spaceBetween && !scrollable
        ? const EdgeInsets.symmetric(horizontal: ZSpacing.s4)
        : EdgeInsets.zero;

    return Container(
      height: t.height,
      padding: navPadding,
      decoration: BoxDecoration(
        color: navBg,
        border:
            widget.border ? Border(bottom: BorderSide(color: t.border)) : null,
      ),
      child: Row(
        children: [
          if (widget.navLeft != null) ...[
            widget.navLeft!,
            const SizedBox(width: ZSpacing.s2),
          ],
          Expanded(child: navTrack),
          if (widget.navRight != null) ...[
            const SizedBox(width: ZSpacing.s2),
            widget.navRight!,
          ],
        ],
      ),
    );
  }

  Widget _buildVerticalNav(BuildContext context, ZTabsTokens t) {
    final navWidth = widget.verticalNavWidth ?? t.verticalNavWidth;
    final indicatorColor = widget.color ?? t.indicator;
    final navBg = widget.background ?? t.verticalNavBg;

    return Container(
      width: navWidth,
      decoration: BoxDecoration(
        color: navBg,
        border:
            widget.border ? Border(right: BorderSide(color: t.border)) : null,
      ),
      child: SingleChildScrollView(
        controller: _navScrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.navLeft != null) widget.navLeft!,
            ZCompositeFocusGroup(
              axis: Axis.vertical,
              preferredEnabledIndex: _preferredEnabledTabIndex,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < widget.tabs.length; i++)
                    Semantics(
                      selected: i == _activeIndex,
                      child: ZPressable(
                        key: _tabKeys[i],
                        onTap: () => unawaited(_handleTabTap(i)),
                        canRequestFocus: !widget.tabs[i].disabled,
                        showFocusRing: !widget.tabs[i].disabled,
                        mouseCursor: widget.tabs[i].disabled
                            ? SystemMouseCursors.forbidden
                            : SystemMouseCursors.click,
                        normalColor:
                            i == _activeIndex ? t.verticalActiveBg : navBg,
                        pressedOpacity: widget.tabs[i].disabled ? 1.0 : 0.85,
                        child: AnimatedContainer(
                          duration: _effectiveDuration(context),
                          height: t.verticalItemHeight,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              if (i == _activeIndex)
                                Positioned(
                                  left: 0,
                                  child: Container(
                                    width: t.verticalIndicatorWidth,
                                    height: t.verticalIndicatorHeight,
                                    decoration: BoxDecoration(
                                      color: indicatorColor,
                                      borderRadius: BorderRadius.horizontal(
                                        right: Radius.circular(
                                          t.verticalIndicatorWidth / 2,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: ZSpacing.s2,
                                ),
                                child: _buildTabLabel(
                                  context,
                                  widget.tabs[i],
                                  i,
                                  t,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (widget.navRight != null) widget.navRight!,
          ],
        ),
      ),
    );
  }

  Widget _buildContentArea(BuildContext context, {required bool bounded}) {
    if (widget.scrollspy) {
      return KeyedSubtree(
        key: _viewportKey,
        child: SingleChildScrollView(
          controller: _contentScrollController,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < widget.tabs.length; i++)
                KeyedSubtree(
                  key: _sectionKeys[i],
                  child: _buildPaneContent(context, i),
                ),
            ],
          ),
        ),
      );
    }

    if (_usePageView) {
      return PageView.builder(
        controller: _pageController,
        itemCount: widget.tabs.length,
        onPageChanged: (index) => unawaited(_handlePageChanged(index)),
        itemBuilder: (context, index) => _buildPaneContent(context, index),
      );
    }

    final current = _buildPaneContent(context, _activeIndex);
    if (!widget.animated) {
      return bounded ? SingleChildScrollView(child: current) : current;
    }

    final switched = AnimatedSwitcher(
      duration: _effectiveDuration(context),
      transitionBuilder: (child, animation) {
        return FadeTransition(opacity: animation, child: child);
      },
      child: KeyedSubtree(
        key: ValueKey<String>('pane-$_activeIndex'),
        child: current,
      ),
    );
    return bounded ? SingleChildScrollView(child: switched) : switched;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.tabs.isEmpty) return const SizedBox.shrink();
    final t = context.zTokens.tabs;

    if (widget.direction == ZTabsDirection.vertical) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final hasBoundedHeight = constraints.hasBoundedHeight;
          final effectiveHeight = widget.contentHeight ??
              (hasBoundedHeight ? constraints.maxHeight : 280.0);
          return SizedBox(
            height: effectiveHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildVerticalNav(context, t),
                Expanded(
                  child: ColoredBox(
                    color: t.bg,
                    child: _buildContentArea(context, bounded: true),
                  ),
                ),
              ],
            ),
          );
        },
      );
    }

    final nav = _buildHorizontalNav(context, t);
    if (!_hasAnyContent) return nav;

    final needsFixedContentBox =
        widget.scrollspy || _usePageView || widget.contentHeight != null;

    if (widget.sticky && widget.scrollspy) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final hasBounded = constraints.hasBoundedHeight;
          final body = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              nav,
              Expanded(
                child: _buildContentArea(context, bounded: true),
              ),
            ],
          );
          if (hasBounded && widget.contentHeight == null) return body;
          return SizedBox(
            height: widget.contentHeight ?? 280.0,
            child: body,
          );
        },
      );
    }

    if (!needsFixedContentBox) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          nav,
          _buildContentArea(context, bounded: false),
        ],
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.hasBoundedHeight && widget.contentHeight == null) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              nav,
              Expanded(child: _buildContentArea(context, bounded: true)),
            ],
          );
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            nav,
            SizedBox(
              height: widget.contentHeight ?? 240.0,
              child: _buildContentArea(context, bounded: true),
            ),
          ],
        );
      },
    );
  }
}
