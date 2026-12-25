import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

/// 轮播控制器，支持编程式翻页。
class ZSwiperController extends ChangeNotifier {
  int _currentIndex = 0;
  _ZSwiperState? _state;

  /// 当前激活页下标。
  int get currentIndex => _currentIndex;

  void _attach(_ZSwiperState state) {
    _state = state;
  }

  void _detach(_ZSwiperState state) {
    if (_state == state) {
      _state = null;
    }
  }

  void _syncIndex(int index) {
    if (_currentIndex == index) return;
    _currentIndex = index;
    notifyListeners();
  }

  /// 切换至下一页。
  void next() => _state?._stepBy(1);

  /// 切换至上一页。
  void previous() => _state?._stepBy(-1);

  /// 平滑滚动至指定页面 [index]。
  void animateToPage(int index) => _state?._goTo(index, animate: true);

  /// 立即跳转至指定页面 [index]。
  void jumpToPage(int index) => _state?._goTo(index, animate: false);
}

/// 通用轮播原语：直连冻结 [ZTokens]，支持手动滑动、自动播放、循环与胶囊指示点。
class ZSwiper extends StatefulWidget {
  const ZSwiper({
    super.key,
    required this.children,
    this.height = 160,
    this.initialPage = 0,
    this.autoplay = false,
    this.autoplayInterval = const Duration(seconds: 4),
    this.loop = false,
    this.viewportFraction = 1.0,
    this.showIndicators = true,
    this.controller,
    this.onPageChanged,
    this.borderRadius,
  }) : assert(height > 0, 'height must be greater than 0');

  final List<Widget> children;
  final double height;
  final int initialPage;
  final bool autoplay;
  final Duration autoplayInterval;
  final bool loop;
  final double viewportFraction;
  final bool showIndicators;
  final ZSwiperController? controller;
  final ValueChanged<int>? onPageChanged;
  final BorderRadiusGeometry? borderRadius;

  @override
  State<ZSwiper> createState() => _ZSwiperState();
}

class _ZSwiperState extends State<ZSwiper> {
  static const int _kLoopMultiplier = 1000;

  late PageController _pageController;
  Timer? _autoplayTimer;
  int _activeIndex = 0;
  bool _disableAnimations = false;

  bool get _isLooping => widget.loop && widget.children.length > 1;

  int get _initialVirtualPage {
    final len = widget.children.length;
    if (len == 0) return 0;
    final clamped = widget.initialPage.clamp(0, len - 1);
    return _isLooping ? len * _kLoopMultiplier + clamped : clamped;
  }

  @override
  void initState() {
    super.initState();
    final len = widget.children.length;
    _activeIndex = len == 0 ? 0 : widget.initialPage.clamp(0, len - 1);
    _pageController = PageController(
      initialPage: _initialVirtualPage,
      viewportFraction: widget.viewportFraction,
    );
    widget.controller?._attach(this);
    widget.controller?._syncIndex(_activeIndex);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _disableAnimations = MediaQuery.disableAnimationsOf(context);
    _syncAutoplay();
  }

  @override
  void didUpdateWidget(ZSwiper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?._detach(this);
      widget.controller?._attach(this);
      widget.controller?._syncIndex(_activeIndex);
    }
    if (oldWidget.viewportFraction != widget.viewportFraction ||
        oldWidget.loop != widget.loop) {
      final prev = _pageController;
      _pageController = PageController(
        initialPage: _isLooping
            ? widget.children.length * _kLoopMultiplier + _activeIndex
            : _activeIndex,
        viewportFraction: widget.viewportFraction,
      );
      prev.dispose();
    }
    _syncAutoplay();
  }

  @override
  void dispose() {
    _stopAutoplay();
    widget.controller?._detach(this);
    _pageController.dispose();
    super.dispose();
  }

  void _syncAutoplay() {
    final shouldRun =
        widget.autoplay && widget.children.length > 1 && !_disableAnimations;
    if (shouldRun) {
      _startAutoplay();
    } else {
      _stopAutoplay();
    }
  }

  void _startAutoplay() {
    if (_autoplayTimer?.isActive ?? false) return;
    _autoplayTimer = Timer.periodic(widget.autoplayInterval, (_) {
      if (!mounted || widget.children.length <= 1) {
        _stopAutoplay();
        return;
      }
      _stepBy(1);
    });
  }

  void _stopAutoplay() {
    _autoplayTimer?.cancel();
    _autoplayTimer = null;
  }

  void _stepBy(int delta) {
    final len = widget.children.length;
    if (len <= 1 || !_pageController.hasClients) return;
    final currentPage = _pageController.page?.round() ?? _activeIndex;
    final nextVirtual = _isLooping
        ? currentPage + delta
        : (currentPage + delta).clamp(0, len - 1);
    if (_disableAnimations) {
      _pageController.jumpToPage(nextVirtual);
    } else {
      _pageController.animateToPage(
        nextVirtual,
        duration: ZMotion.normal,
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _goTo(int index, {required bool animate}) {
    final len = widget.children.length;
    if (len == 0 || !_pageController.hasClients) return;
    final target = index.clamp(0, len - 1);
    final virtualTarget = _isLooping
        ? ((_pageController.page?.round() ?? len * _kLoopMultiplier) ~/ len) *
                len +
            target
        : target;
    if (!animate || _disableAnimations) {
      _pageController.jumpToPage(virtualTarget);
    } else {
      _pageController.animateToPage(
        virtualTarget,
        duration: ZMotion.normal,
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _handlePageChanged(int rawIndex) {
    final len = widget.children.length;
    if (len == 0) return;
    final actual = rawIndex % len;
    if (_activeIndex != actual) {
      setState(() => _activeIndex = actual);
      widget.controller?._syncIndex(actual);
      widget.onPageChanged?.call(actual);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.children.isEmpty) return const SizedBox.shrink();

    final t = context.zTokens;
    final effectiveRadius =
        widget.borderRadius ?? BorderRadius.circular(ZRadius.lg);
    final len = widget.children.length;

    return ClipRRect(
      borderRadius: effectiveRadius,
      child: SizedBox(
        height: widget.height,
        child: Stack(
          children: [
            Listener(
              onPointerDown: (_) => _stopAutoplay(),
              onPointerUp: (_) => _syncAutoplay(),
              onPointerCancel: (_) => _syncAutoplay(),
              child: PageView.builder(
                controller: _pageController,
                itemCount: _isLooping ? null : len,
                onPageChanged: _handlePageChanged,
                itemBuilder: (context, index) => widget.children[index % len],
              ),
            ),
            if (widget.showIndicators && len > 1)
              Positioned(
                left: 0,
                right: 0,
                bottom: ZSpacing.s2,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < len; i++)
                      AnimatedContainer(
                        duration: ZMotion.resolve(context, ZMotion.fast),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: i == _activeIndex ? 16 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: i == _activeIndex
                              ? t.primary
                              : t.surface.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(ZRadius.pill),
                          border: i == _activeIndex
                              ? null
                              : Border.all(
                                  color: t.border.withValues(alpha: 0.7),
                                  width: 0.5,
                                ),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
