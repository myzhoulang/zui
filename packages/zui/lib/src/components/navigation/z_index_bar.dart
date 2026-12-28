import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../core/theme/theme.dart';
import '../../internal/z_motion_primitives.dart';
import '../display/z_sticky.dart';

/// 索引栏单个分组配置。
class ZIndexBarSection {
  const ZIndexBarSection({
    required this.index,
    this.title,
    required this.children,
  });

  final String index;
  final String? title;
  final List<Widget> children;
}

/// 通用字母/分组索引栏原语：直连冻结 [ZTokens]，支持吸顶分组头、点击/拖拽定位与气泡提示。
class ZIndexBar extends StatefulWidget {
  const ZIndexBar({
    super.key,
    required this.sections,
    this.headerSlivers = const <Widget>[],
    this.stickyHeaders = true,
    this.headerHeight = 28,
    this.controller,
    this.showSidebar = true,
    this.showBubble = true,
    this.onIndexSelected,
    this.sidebarWidth = 24,
  });

  final List<ZIndexBarSection> sections;
  final List<Widget> headerSlivers;
  final bool stickyHeaders;
  final double headerHeight;
  final ScrollController? controller;
  final bool showSidebar;
  final bool showBubble;
  final ValueChanged<String>? onIndexSelected;
  final double sidebarWidth;

  static Key indexKey(String index) => ValueKey<String>('z_index_bar_$index');
  static const Key bubbleKey = ValueKey<String>('z_index_bar_bubble');

  @override
  State<ZIndexBar> createState() => _ZIndexBarState();
}

class _ZIndexBarState extends State<ZIndexBar>
    with SingleTickerProviderStateMixin {
  static const double _bubbleSize = 56.0;

  final Map<String, GlobalKey> _sectionKeys = <String, GlobalKey>{};
  final GlobalKey _stackKey = GlobalKey();
  final GlobalKey _sidebarKey = GlobalKey();
  final Map<String, GlobalKey> _itemKeys = <String, GlobalKey>{};
  ScrollController? _ownedController;
  AnimationController? _bubbleController;
  Timer? _bubbleTimer;
  String? _activeIndex;
  bool _showingBubble = false;
  bool _isDragging = false;
  double? _bubbleCenterY;

  ScrollController get _effectiveController =>
      widget.controller ?? (_ownedController ??= ScrollController());

  @override
  void initState() {
    super.initState();
    if (widget.sections.isNotEmpty) {
      _activeIndex = widget.sections.first.index;
    }
  }

  @override
  void didUpdateWidget(ZIndexBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != null && _ownedController != null) {
      _ownedController!.dispose();
      _ownedController = null;
    }
    if (widget.sections.isNotEmpty &&
        !widget.sections.any((s) => s.index == _activeIndex)) {
      _activeIndex = widget.sections.first.index;
    }
  }

  @override
  void dispose() {
    _bubbleTimer?.cancel();
    _bubbleTimer = null;
    _bubbleController
      ?..removeStatusListener(_handleBubbleStatus)
      ..dispose();
    _ownedController?.dispose();
    super.dispose();
  }

  AnimationController _ensureBubbleController() {
    return _bubbleController ??= AnimationController(
      vsync: this,
      duration: ZMotion.duration(context, (m) => m.fast),
      reverseDuration: ZMotion.duration(context, (m) => m.exitFast),
    )..addStatusListener(_handleBubbleStatus);
  }

  void _handleBubbleStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed && mounted && _showingBubble) {
      setState(() => _showingBubble = false);
    }
  }

  void _showBubbleNow() {
    if (!widget.showBubble) return;
    final enterDur = ZMotion.duration(context, (m) => m.fast);
    final exitDur = ZMotion.duration(context, (m) => m.exitFast);
    if (ZMotion.isReduced(context) || enterDur <= Duration.zero) {
      _bubbleController?.stop();
      _bubbleController?.value = 1.0;
      return;
    }
    final controller = _ensureBubbleController()
      ..duration = enterDur
      ..reverseDuration = exitDur;
    if (controller.status != AnimationStatus.forward &&
        controller.value < 1.0) {
      controller.forward();
    }
  }

  void _hideBubbleWithAnimation() {
    _bubbleTimer?.cancel();
    _bubbleTimer = null;
    if (!_showingBubble) return;
    final exitDur = ZMotion.duration(context, (m) => m.exitFast);
    if (ZMotion.isReduced(context) || exitDur <= Duration.zero) {
      _bubbleController?.stop();
      _bubbleController?.value = 0.0;
      if (mounted) {
        setState(() => _showingBubble = false);
      }
      return;
    }
    final controller = _bubbleController;
    if (controller == null) {
      if (mounted) {
        setState(() => _showingBubble = false);
      }
      return;
    }
    controller
      ..reverseDuration = exitDur
      ..reverse();
  }

  void _scheduleBubbleHide() {
    _bubbleTimer?.cancel();
    // 停留 500ms + 退场 exitFast(100ms) = 600ms (< 650ms)。
    _bubbleTimer = Timer(const Duration(milliseconds: 500), () {
      if (mounted && !_isDragging) {
        _hideBubbleWithAnimation();
      }
    });
  }

  double? _resolveCenterYForIndex(String index) {
    final stackBox = _stackKey.currentContext?.findRenderObject() as RenderBox?;
    final itemBox =
        _itemKeys[index]?.currentContext?.findRenderObject() as RenderBox?;
    if (stackBox == null ||
        itemBox == null ||
        !stackBox.hasSize ||
        !itemBox.hasSize ||
        !stackBox.attached ||
        !itemBox.attached) {
      return null;
    }
    final topLeft = itemBox.localToGlobal(Offset.zero, ancestor: stackBox);
    return topLeft.dy + itemBox.size.height / 2;
  }

  double? _resolveCenterYForGlobal(Offset globalPosition) {
    final stackBox = _stackKey.currentContext?.findRenderObject() as RenderBox?;
    if (stackBox == null || !stackBox.hasSize || !stackBox.attached) {
      return null;
    }
    return stackBox.globalToLocal(globalPosition).dy;
  }

  void _scrollToSection(String index) {
    final controller = _effectiveController;
    if (!controller.hasClients) return;
    final position = controller.position;
    final ctx = _sectionKeys[index]?.currentContext;
    if (ctx != null) {
      final renderObject = ctx.findRenderObject();
      if (renderObject == null || !renderObject.attached) return;
      final viewport = RenderAbstractViewport.of(renderObject);
      final rawOffset = viewport.getOffsetToReveal(renderObject, 0.0).offset;
      final stickyOffset = widget.stickyHeaders ? widget.headerHeight : 0.0;
      final target = (rawOffset - stickyOffset).clamp(
        0.0,
        position.maxScrollExtent,
      );
      final duration = ZMotion.duration(context, (m) => m.fast);
      if (duration == Duration.zero) {
        controller.jumpTo(target);
      } else {
        unawaited(
          controller.animateTo(
            target,
            duration: duration,
            curve: ZMotion.curve(context, (m) => m.effects),
          ),
        );
      }
      return;
    }

    final secIdx = widget.sections.indexWhere((s) => s.index == index);
    if (secIdx < 0) return;
    final ratio = secIdx / math.max(1, widget.sections.length - 1);
    final estimate = (ratio * position.maxScrollExtent).clamp(
      0.0,
      position.maxScrollExtent,
    );
    controller.jumpTo(estimate);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final resolvedCtx = _sectionKeys[index]?.currentContext;
      if (resolvedCtx == null) return;
      final renderObject = resolvedCtx.findRenderObject();
      if (renderObject == null || !renderObject.attached) return;
      final viewport = RenderAbstractViewport.of(renderObject);
      final rawOffset = viewport.getOffsetToReveal(renderObject, 0.0).offset;
      final stickyOffset = widget.stickyHeaders ? widget.headerHeight : 0.0;
      final target = (rawOffset - stickyOffset).clamp(
        0.0,
        _effectiveController.position.maxScrollExtent,
      );
      _effectiveController.jumpTo(target);
    });
  }

  void _selectIndex(
    String index, {
    bool showBubble = true,
    double? centerY,
    bool autoHide = true,
  }) {
    final indexChanged = _activeIndex != index;
    final resolvedY = centerY ?? _resolveCenterYForIndex(index);
    final shouldShowBubble = widget.showBubble && showBubble;

    if (indexChanged ||
        (shouldShowBubble && !_showingBubble) ||
        (resolvedY != null && resolvedY != _bubbleCenterY)) {
      setState(() {
        _activeIndex = index;
        if (resolvedY != null) {
          _bubbleCenterY = resolvedY;
        }
        if (shouldShowBubble) {
          _showingBubble = true;
        }
      });
    }
    if (indexChanged) {
      ZHaptics.selectionClick(context);
    }
    widget.onIndexSelected?.call(index);
    _scrollToSection(index);

    if (shouldShowBubble) {
      _showBubbleNow();
      if (autoHide) {
        _scheduleBubbleHide();
      } else {
        _bubbleTimer?.cancel();
        _bubbleTimer = null;
      }
    }
  }

  void _handleDrag(Offset globalPosition) {
    if (widget.sections.isEmpty) return;
    final box = _sidebarKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || box.size.height <= 0) return;
    final local = box.globalToLocal(globalPosition);
    final contentHeight = math.max(1.0, box.size.height - ZSpacing.s1 * 2);
    final ratio = ((local.dy - ZSpacing.s1) / contentHeight).clamp(0.0, 0.9999);
    final idx = (ratio * widget.sections.length).floor();
    final target = widget.sections[idx].index;
    final centerY = _resolveCenterYForGlobal(globalPosition);
    if (target != _activeIndex || !_showingBubble) {
      _selectIndex(target, centerY: centerY, autoHide: false);
    } else if (centerY != null && centerY != _bubbleCenterY) {
      setState(() => _bubbleCenterY = centerY);
    }
  }

  Widget _buildHeaderContent(ZTokens t, ZIndexBarSection section) {
    return Container(
      width: double.infinity,
      color: t.bgPage,
      padding: const EdgeInsets.symmetric(
        horizontal: ZSpacing.s4,
        vertical: ZSpacing.s1,
      ),
      alignment: Alignment.centerLeft,
      child: Text(
        section.title ?? section.index,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
        style: ZTextStyles.caption.copyWith(
          color: t.textSecondary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final slivers = <Widget>[...widget.headerSlivers];

    for (final section in widget.sections) {
      final key = _sectionKeys.putIfAbsent(section.index, GlobalKey.new);
      final headerContent = _buildHeaderContent(t, section);
      final body = SliverToBoxAdapter(
        child: Column(
          key: key,
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!widget.stickyHeaders) headerContent,
            ...section.children,
          ],
        ),
      );

      if (widget.stickyHeaders) {
        slivers.add(
          SliverMainAxisGroup(
            slivers: [
              ZStickyHeader(
                height: widget.headerHeight,
                backgroundColor: t.bgPage,
                child: headerContent,
              ),
              body,
            ],
          ),
        );
      } else {
        slivers.add(body);
      }
    }

    final shouldShowSidebar = widget.showSidebar && widget.sections.length > 1;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxHeight =
            constraints.hasBoundedHeight ? constraints.maxHeight : 400.0;
        final rawCenterY = _bubbleCenterY ?? (maxHeight / 2);
        const minTop = ZSpacing.s2;
        final maxTop = math.max(minTop, maxHeight - _bubbleSize - ZSpacing.s2);
        final bubbleTop =
            (rawCenterY - _bubbleSize / 2).clamp(minTop, maxTop).toDouble();

        final Widget bubbleContent = DecoratedBox(
          key: ZIndexBar.bubbleKey,
          decoration: BoxDecoration(
            color: t.textPrimary.withValues(alpha: 0.82),
            borderRadius: BorderRadius.circular(ZRadius.lg),
          ),
          child: SizedBox(
            width: _bubbleSize,
            height: _bubbleSize,
            child: Center(
              child: Text(
                _activeIndex ?? '',
                textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                style: ZTextStyles.pageTitle.copyWith(
                  color: t.surface,
                ),
              ),
            ),
          ),
        );

        final controller = _bubbleController;
        final animatedBubble =
            (controller != null && !ZMotion.isReduced(context))
                ? AnimatedBuilder(
                    animation: controller,
                    child: bubbleContent,
                    builder: (context, child) {
                      final isExiting =
                          controller.status == AnimationStatus.reverse;
                      final curved = (isExiting
                              ? ZMotion.curve(context, (m) => m.exit)
                                  .flipped
                                  .transform(controller.value)
                              : ZMotion.curve(context, (m) => m.enter)
                                  .transform(controller.value))
                          .clamp(0.0, 1.0);
                      return Opacity(
                        opacity: curved,
                        child: Transform.scale(
                          scale: 0.75 + 0.25 * curved,
                          alignment: Alignment.centerRight,
                          child: child,
                        ),
                      );
                    },
                  )
                : bubbleContent;

        return Stack(
          key: _stackKey,
          children: [
            CustomScrollView(
              controller: _effectiveController,
              slivers: slivers,
            ),
            if (shouldShowSidebar)
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                width: widget.sidebarWidth,
                child: Center(
                  child: GestureDetector(
                    key: _sidebarKey,
                    behavior: HitTestBehavior.opaque,
                    onVerticalDragStart: (d) {
                      _isDragging = true;
                      _handleDrag(d.globalPosition);
                    },
                    onVerticalDragUpdate: (d) => _handleDrag(d.globalPosition),
                    onVerticalDragEnd: (_) {
                      _isDragging = false;
                      _scheduleBubbleHide();
                    },
                    onVerticalDragCancel: () {
                      _isDragging = false;
                      _scheduleBubbleHide();
                    },
                    child: Padding(
                      padding:
                          const EdgeInsets.symmetric(vertical: ZSpacing.s1),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final section in widget.sections)
                            KeyedSubtree(
                              key: _itemKeys.putIfAbsent(
                                section.index,
                                GlobalKey.new,
                              ),
                              child: GestureDetector(
                                key: ZIndexBar.indexKey(section.index),
                                behavior: HitTestBehavior.opaque,
                                onTap: () => _selectIndex(section.index),
                                child: SizedBox(
                                  width: widget.sidebarWidth,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 2,
                                    ),
                                    child: Center(
                                      child: Text(
                                        section.index,
                                        textHeightBehavior: ZTextStyles
                                            .defaultTextHeightBehavior,
                                        style: ZTextStyles.tag.copyWith(
                                          color: section.index == _activeIndex
                                              ? t.primary
                                              : t.textTertiary,
                                          fontWeight:
                                              section.index == _activeIndex
                                                  ? FontWeight.w600
                                                  : FontWeight.w400,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            if (_showingBubble && _activeIndex != null)
              Positioned(
                right: widget.sidebarWidth + ZSpacing.s2,
                top: bubbleTop,
                child: IgnorePointer(child: animatedBubble),
              ),
          ],
        );
      },
    );
  }
}
