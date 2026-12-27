import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/l10n/z_locale_controller.dart';
import '../../core/theme/theme.dart';
import '../../internal/z_pressable.dart';

/// 全屏图片预览画廊（对应 `TODOS.md NATIVE-007` 纯 Flutter 预览 Port）。
///
/// 支持多图左右切换、双指缩放/双击放大复位、键盘 `Esc`/方向键控制、
/// 以及加载失败占位与自定义 [footerBuilder] 插槽。
class ZImagePreview extends StatefulWidget {
  const ZImagePreview({
    super.key,
    this.images,
    this.itemCount,
    this.itemBuilder,
    this.initialIndex = 0,
    this.showIndex = true,
    this.showCloseButton = true,
    this.closeOnTap = true,
    this.minScale = 1.0,
    this.maxScale = 4.0,
    this.footerBuilder,
    this.onPageChanged,
    this.onClose,
  }) : assert(
          images != null || (itemBuilder != null && itemCount != null),
          'ZImagePreview requires images or itemBuilder with itemCount.',
        );

  final List<ImageProvider>? images;
  final int? itemCount;
  final IndexedWidgetBuilder? itemBuilder;
  final int initialIndex;
  final bool showIndex;
  final bool showCloseButton;
  final bool closeOnTap;
  final double minScale;
  final double maxScale;
  final Widget Function(BuildContext context, int index)? footerBuilder;
  final ValueChanged<int>? onPageChanged;
  final VoidCallback? onClose;

  static const Key closeButtonKey = ValueKey<String>('z_image_preview_close');
  static const Key indexIndicatorKey =
      ValueKey<String>('z_image_preview_index');
  static const Key pageViewKey = ValueKey<String>('z_image_preview_page_view');

  /// 弹出全屏图片预览路由。
  static Future<void> show({
    required BuildContext context,
    List<ImageProvider>? images,
    int? itemCount,
    IndexedWidgetBuilder? itemBuilder,
    int initialIndex = 0,
    bool showIndex = true,
    bool showCloseButton = true,
    bool closeOnTap = true,
    double minScale = 1.0,
    double maxScale = 4.0,
    Widget Function(BuildContext context, int index)? footerBuilder,
    ValueChanged<int>? onPageChanged,
    bool useRootNavigator = true,
  }) {
    return showZImagePreview(
      context: context,
      images: images,
      itemCount: itemCount,
      itemBuilder: itemBuilder,
      initialIndex: initialIndex,
      showIndex: showIndex,
      showCloseButton: showCloseButton,
      closeOnTap: closeOnTap,
      minScale: minScale,
      maxScale: maxScale,
      footerBuilder: footerBuilder,
      onPageChanged: onPageChanged,
      useRootNavigator: useRootNavigator,
    );
  }

  @override
  State<ZImagePreview> createState() => _ZImagePreviewState();
}

/// 顶层门面函数，弹出全屏图片预览。
Future<void> showZImagePreview({
  required BuildContext context,
  List<ImageProvider>? images,
  int? itemCount,
  IndexedWidgetBuilder? itemBuilder,
  int initialIndex = 0,
  bool showIndex = true,
  bool showCloseButton = true,
  bool closeOnTap = true,
  double minScale = 1.0,
  double maxScale = 4.0,
  Widget Function(BuildContext context, int index)? footerBuilder,
  ValueChanged<int>? onPageChanged,
  bool useRootNavigator = true,
}) {
  final enterDuration = ZMotion.resolve(context, ZMotion.normal);
  final exitDuration = ZMotion.resolve(context, ZMotion.exitFast);
  return Navigator.of(context, rootNavigator: useRootNavigator).push<void>(
    PageRouteBuilder<void>(
      opaque: true,
      transitionDuration: enterDuration,
      reverseTransitionDuration: exitDuration,
      pageBuilder: (routeContext, _, __) {
        return ZImagePreview(
          images: images,
          itemCount: itemCount,
          itemBuilder: itemBuilder,
          initialIndex: initialIndex,
          showIndex: showIndex,
          showCloseButton: showCloseButton,
          closeOnTap: closeOnTap,
          minScale: minScale,
          maxScale: maxScale,
          footerBuilder: footerBuilder,
          onPageChanged: onPageChanged,
          onClose: () => Navigator.of(routeContext).maybePop(),
        );
      },
      transitionsBuilder: (routeContext, animation, __, child) {
        final curved = animation.drive(
          CurveTween(
            curve: animation.status == AnimationStatus.reverse
                ? ZMotion.exitCurve.flipped
                : ZMotion.enterCurve,
          ),
        );
        if (!ZMotion.shouldAnimateSpatial(routeContext)) {
          return FadeTransition(
            opacity: curved,
            child: child,
          );
        }
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: curved.drive(Tween<double>(begin: 0.96, end: 1.0)),
            child: child,
          ),
        );
      },
    ),
  );
}

class _ZImagePreviewState extends State<ZImagePreview> {
  late final PageController _pageController;
  final FocusNode _focusNode = FocusNode();
  late int _currentIndex;

  int get _total => widget.images?.length ?? widget.itemCount ?? 0;

  @override
  void initState() {
    super.initState();
    assert(_total > 0, 'ZImagePreview requires at least 1 item.');
    _currentIndex = widget.initialIndex.clamp(0, math.max(0, _total - 1));
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _handleClose() {
    if (widget.onClose != null) {
      widget.onClose!();
    } else {
      unawaited(Navigator.of(context).maybePop());
    }
  }

  void _goToPage(int index) {
    final maxPage = math.max(0, _total - 1);
    final target = index < 0 ? 0 : (index > maxPage ? maxPage : index);
    if (target == _currentIndex || !_pageController.hasClients) return;
    final duration = ZMotion.resolve(context, ZMotion.normal);
    if (duration == Duration.zero) {
      _pageController.jumpToPage(target);
    } else {
      unawaited(
        _pageController.animateToPage(
          target,
          duration: duration,
          curve: Curves.easeOutCubic,
        ),
      );
    }
  }

  void _handlePageChanged(int index) {
    if (_currentIndex == index) return;
    setState(() => _currentIndex = index);
    widget.onPageChanged?.call(index);
  }

  Widget _buildPageContent(BuildContext context, int index) {
    if (widget.itemBuilder != null) {
      return widget.itemBuilder!(context, index);
    }
    final l10n = context.zL10n;
    return Image(
      image: widget.images![index],
      fit: BoxFit.contain,
      errorBuilder: (errorContext, _, __) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.broken_image_outlined,
                size: 40,
                color: ZTokens.pureLight,
              ),
              const SizedBox(height: ZSpacing.s2),
              Text(
                l10n.imageLoadFailed,
                textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                style: ZTextStyles.body.copyWith(color: ZTokens.pureLight),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.zL10n;
    final safePadding = MediaQuery.paddingOf(context);

    return Semantics(
      label: l10n.imagePreviewSemanticLabel,
      child: CallbackShortcuts(
        bindings: <ShortcutActivator, VoidCallback>{
          const SingleActivator(LogicalKeyboardKey.escape): _handleClose,
          const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
              _goToPage(_currentIndex - 1),
          const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
              _goToPage(_currentIndex + 1),
        },
        child: Focus(
          focusNode: _focusNode,
          autofocus: true,
          child: ColoredBox(
            color: ZTokens.pureDark,
            child: Stack(
              fit: StackFit.expand,
              children: [
                PageView.builder(
                  key: ZImagePreview.pageViewKey,
                  controller: _pageController,
                  itemCount: _total,
                  onPageChanged: _handlePageChanged,
                  itemBuilder: (pageContext, index) {
                    return _ZImagePreviewPage(
                      isActive: index == _currentIndex,
                      minScale: widget.minScale,
                      maxScale: widget.maxScale,
                      closeOnTap: widget.closeOnTap,
                      onClose: _handleClose,
                      child: _buildPageContent(pageContext, index),
                    );
                  },
                ),
                if (widget.showIndex || widget.showCloseButton)
                  Positioned(
                    top: safePadding.top + ZSpacing.s2,
                    left: safePadding.left + ZSpacing.s4,
                    right: safePadding.right + ZSpacing.s4,
                    child: Row(
                      children: [
                        if (widget.showIndex)
                          DecoratedBox(
                            key: ZImagePreview.indexIndicatorKey,
                            decoration: const BoxDecoration(
                              color: ZTokens.scrim,
                              borderRadius: BorderRadius.all(
                                Radius.circular(ZRadius.pill),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: ZSpacing.s3,
                                vertical: ZSpacing.s1,
                              ),
                              child: Text(
                                '${_currentIndex + 1} / $_total',
                                textHeightBehavior:
                                    ZTextStyles.defaultTextHeightBehavior,
                                style: ZTextStyles.body.copyWith(
                                  color: ZTokens.pureLight,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          )
                        else
                          const SizedBox.shrink(),
                        const Spacer(),
                        if (widget.showCloseButton)
                          ZPressable(
                            key: ZImagePreview.closeButtonKey,
                            minWidth: 44,
                            minHeight: 44,
                            normalColor: ZTokens.scrim,
                            pressedColor:
                                ZTokens.pureLight.withValues(alpha: 0.24),
                            borderRadius: const BorderRadius.all(
                              Radius.circular(ZRadius.pill),
                            ),
                            semanticLabel: l10n.actionClose,
                            onTap: _handleClose,
                            child: const Center(
                              child: Icon(
                                Icons.close_rounded,
                                size: 22,
                                color: ZTokens.pureLight,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                if (widget.footerBuilder != null)
                  Positioned(
                    left: safePadding.left,
                    right: safePadding.right,
                    bottom: safePadding.bottom,
                    child: widget.footerBuilder!(context, _currentIndex),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ZImagePreviewPage extends StatefulWidget {
  const _ZImagePreviewPage({
    required this.isActive,
    required this.minScale,
    required this.maxScale,
    required this.closeOnTap,
    required this.onClose,
    required this.child,
  });

  final bool isActive;
  final double minScale;
  final double maxScale;
  final bool closeOnTap;
  final VoidCallback onClose;
  final Widget child;

  @override
  State<_ZImagePreviewPage> createState() => _ZImagePreviewPageState();
}

class _ZImagePreviewPageState extends State<_ZImagePreviewPage>
    with SingleTickerProviderStateMixin {
  final TransformationController _transformationController =
      TransformationController();
  AnimationController? _zoomController;
  Animation<Matrix4>? _zoomAnimation;
  Offset? _doubleTapPosition;

  @override
  void didUpdateWidget(_ZImagePreviewPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isActive && !widget.isActive) {
      _zoomController?.stop();
      _transformationController.value = Matrix4.identity();
    }
  }

  @override
  void dispose() {
    _zoomController
      ?..removeListener(_handleZoomTick)
      ..dispose();
    _transformationController.dispose();
    super.dispose();
  }

  void _handleZoomTick() {
    final anim = _zoomAnimation;
    if (anim == null || !mounted) return;
    _transformationController.value = anim.value;
  }

  void _animateTransformTo(Matrix4 target) {
    final duration = ZMotion.resolve(context, ZMotion.normal);
    if (duration == Duration.zero) {
      _zoomController?.stop();
      _transformationController.value = target;
      return;
    }

    final controller = _zoomController ??= AnimationController(
      vsync: this,
      duration: duration,
    )..addListener(_handleZoomTick);
    controller
      ..stop()
      ..duration = duration;
    _zoomAnimation = Matrix4Tween(
      begin: _transformationController.value.clone(),
      end: target,
    ).chain(CurveTween(curve: ZMotion.standardCurve)).animate(controller);
    controller.forward(from: 0.0);
  }

  void _handleDoubleTap() {
    final currentScale = _transformationController.value.getMaxScaleOnAxis();
    final targetScale = math.min(2.0, widget.maxScale);
    if (currentScale > widget.minScale + 0.05) {
      _animateTransformTo(Matrix4.identity());
      return;
    }

    final position = _doubleTapPosition ?? Offset.zero;
    final dx = -position.dx * (targetScale - 1);
    final dy = -position.dy * (targetScale - 1);
    final target = Matrix4.identity()
      ..translateByDouble(dx, dy, 0.0, 1.0)
      ..scaleByDouble(targetScale, targetScale, 1.0, 1.0);
    _animateTransformTo(target);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.closeOnTap ? widget.onClose : null,
      onDoubleTapDown: (details) => _doubleTapPosition = details.localPosition,
      onDoubleTap: _handleDoubleTap,
      child: InteractiveViewer(
        transformationController: _transformationController,
        minScale: widget.minScale,
        maxScale: widget.maxScale,
        onInteractionStart: (_) => _zoomController?.stop(),
        child: Center(child: widget.child),
      ),
    );
  }
}
