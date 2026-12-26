import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../core/theme/theme.dart';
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

class _ZIndexBarState extends State<ZIndexBar> {
  final Map<String, GlobalKey> _sectionKeys = <String, GlobalKey>{};
  final GlobalKey _sidebarKey = GlobalKey();
  ScrollController? _ownedController;
  Timer? _bubbleTimer;
  String? _activeIndex;
  bool _showingBubble = false;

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
    _ownedController?.dispose();
    super.dispose();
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
      final duration = ZMotion.resolve(context, ZMotion.fast);
      if (duration == Duration.zero) {
        controller.jumpTo(target);
      } else {
        unawaited(
          controller.animateTo(
            target,
            duration: duration,
            curve: Curves.easeOutCubic,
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

  void _selectIndex(String index, {bool showBubble = true}) {
    if (_activeIndex != index ||
        (_showingBubble != (showBubble && widget.showBubble))) {
      setState(() {
        _activeIndex = index;
        if (widget.showBubble && showBubble) {
          _showingBubble = true;
        }
      });
    }
    widget.onIndexSelected?.call(index);
    _scrollToSection(index);

    if (widget.showBubble && showBubble) {
      _bubbleTimer?.cancel();
      _bubbleTimer = Timer(const Duration(milliseconds: 600), () {
        if (mounted) {
          setState(() => _showingBubble = false);
        }
      });
    }
  }

  void _handleDrag(Offset globalPosition) {
    if (widget.sections.isEmpty) return;
    final box = _sidebarKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || box.size.height <= 0) return;
    final local = box.globalToLocal(globalPosition);
    final ratio = (local.dy / box.size.height).clamp(0.0, 0.9999);
    final idx = (ratio * widget.sections.length).floor();
    final target = widget.sections[idx].index;
    if (target != _activeIndex || !_showingBubble) {
      _selectIndex(target);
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

    return Stack(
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
                onVerticalDragStart: (d) => _handleDrag(d.globalPosition),
                onVerticalDragUpdate: (d) => _handleDrag(d.globalPosition),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: ZSpacing.s1),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final section in widget.sections)
                        GestureDetector(
                          key: ZIndexBar.indexKey(section.index),
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _selectIndex(section.index),
                          child: SizedBox(
                            width: widget.sidebarWidth,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Center(
                                child: Text(
                                  section.index,
                                  textHeightBehavior:
                                      ZTextStyles.defaultTextHeightBehavior,
                                  style: ZTextStyles.tag.copyWith(
                                    color: section.index == _activeIndex
                                        ? t.primary
                                        : t.textTertiary,
                                    fontWeight: section.index == _activeIndex
                                        ? FontWeight.w600
                                        : FontWeight.w400,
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
          IgnorePointer(
            child: Center(
              child: DecoratedBox(
                key: ZIndexBar.bubbleKey,
                decoration: BoxDecoration(
                  color: t.textPrimary.withValues(alpha: 0.82),
                  borderRadius: BorderRadius.circular(ZRadius.lg),
                ),
                child: SizedBox(
                  width: 56,
                  height: 56,
                  child: Center(
                    child: Text(
                      _activeIndex!,
                      textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                      style: ZTextStyles.pageTitle.copyWith(
                        color: t.surface,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
