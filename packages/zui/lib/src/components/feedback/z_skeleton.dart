import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../core/theme/theme.dart';

/// 骨架屏单个占位块形状。
enum ZSkeletonShape { rect, rounded, pill, circle }

/// 骨架屏预设布局模板。
enum ZSkeletonPreset { listItem, card, form }

const int _kBellStopCount = 9;
final List<double> _kBellStops = List<double>.unmodifiable(
  List<double>.generate(_kBellStopCount, (i) => i / (_kBellStopCount - 1)),
);
final List<double> _kBellWeights = List<double>.unmodifiable(
  List<double>.generate(_kBellStopCount, (i) {
    final u = i / (_kBellStopCount - 1);
    return 0.5 * (1.0 - math.cos(2.0 * math.pi * u));
  }),
);

List<Color> _buildBellColors(Color baseColor, Color highlightColor) =>
    List<Color>.generate(
      _kBellStopCount,
      (i) => Color.lerp(baseColor, highlightColor, _kBellWeights[i])!,
      growable: false,
    );

/// 跨端通用骨架屏占位块：
/// - 支持流光（[animate]）与静态占位两种模式
/// - 传入 [child] 并切换 `loading: false` 时平滑过渡至真实内容
/// 仅引用组件层 tokens（`context.zTokens.skeletonTokens`）。
class ZSkeleton extends StatefulWidget {
  const ZSkeleton({
    super.key,
    this.width,
    this.height,
    this.shape = ZSkeletonShape.rounded,
    this.animate = true,
    this.loading = true,
    this.child,
  });

  final double? width;
  final double? height;
  final ZSkeletonShape shape;
  final bool animate;
  final bool loading;
  final Widget? child;

  @override
  State<ZSkeleton> createState() => _ZSkeletonState();
}

class _ZSkeletonShimmerScope extends InheritedWidget {
  const _ZSkeletonShimmerScope({
    required this.animation,
    required super.child,
  });

  final Animation<double>? animation;

  @override
  bool updateShouldNotify(_ZSkeletonShimmerScope oldWidget) =>
      oldWidget.animation != animation;
}

class _ZSkeletonState extends State<ZSkeleton>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  bool _hasSharedScope = false;
  Animation<double>? _sharedAnimation;
  InheritedElement? _scopeElement;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scopeElement = context
        .getElementForInheritedWidgetOfExactType<_ZSkeletonShimmerScope>();
    final scope = scopeElement != null
        ? context.dependOnInheritedElement(scopeElement)
            as _ZSkeletonShimmerScope
        : null;
    _scopeElement = scopeElement;
    _hasSharedScope = scope != null;
    _sharedAnimation = scope?.animation;
    _syncController();
  }

  @override
  void didUpdateWidget(ZSkeleton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.loading && widget.loading) {
      _controller?.value = 0.0;
    }
    if (widget.animate != oldWidget.animate ||
        widget.loading != oldWidget.loading) {
      _syncController();
    }
  }

  void _syncController() {
    final reducedMotion = ZMotion.isReduced(context);
    final shouldAnimateLocally =
        !_hasSharedScope && widget.animate && widget.loading && !reducedMotion;

    if (shouldAnimateLocally) {
      final shimmerDuration = context.zTokens.skeletonTokens.shimmerDuration;
      _controller ??= AnimationController(
        vsync: this,
        duration: shimmerDuration,
      );
      if (_controller!.duration != shimmerDuration) {
        _controller!.duration = shimmerDuration;
      }
      if (!_controller!.isAnimating) {
        _controller!.repeat();
      }
    } else {
      _controller?.stop();
    }
  }

  RenderBox? _resolveScopeRenderBox() {
    final element = _scopeElement;
    if (element == null || !element.mounted) return null;
    final ro = element.findRenderObject();
    return ro is RenderBox && ro.attached && ro.hasSize ? ro : null;
  }

  @override
  void dispose() {
    _scopeElement = null;
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.skeletonTokens;
    final reducedMotion = ZMotion.isReduced(context);
    final activeAnimation = _hasSharedScope ? _sharedAnimation : _controller;
    final showShimmer = widget.animate &&
        !reducedMotion &&
        activeAnimation != null &&
        (widget.loading || _hasSharedScope);

    if (widget.child == null) {
      return _buildBone(t, showShimmer ? activeAnimation : null);
    }

    return AnimatedSwitcher(
      duration: ZMotion.resolve(context, ZMotion.fast),
      child: widget.loading
          ? KeyedSubtree(
              key: const ValueKey<String>('z_skeleton_placeholder'),
              child: _buildBone(t, showShimmer ? activeAnimation : null),
            )
          : KeyedSubtree(
              key: const ValueKey<String>('z_skeleton_content'),
              child: widget.child!,
            ),
    );
  }

  Widget _buildBone(ZSkeletonTokens t, Animation<double>? animation) {
    final effectiveHeight = widget.height ?? t.lineHeight;
    final effectiveWidth = widget.shape == ZSkeletonShape.circle
        ? (widget.width ?? effectiveHeight)
        : widget.width;

    if (animation == null) {
      final borderRadius = switch (widget.shape) {
        ZSkeletonShape.rect => BorderRadius.zero,
        ZSkeletonShape.rounded => BorderRadius.circular(t.radiusSm),
        ZSkeletonShape.pill => BorderRadius.circular(t.radiusPill),
        ZSkeletonShape.circle => null,
      };
      final boxShape = widget.shape == ZSkeletonShape.circle
          ? BoxShape.circle
          : BoxShape.rectangle;

      return ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: t.baseColor,
            borderRadius: borderRadius,
            shape: boxShape,
          ),
          child: SizedBox(
            width: effectiveWidth,
            height: effectiveHeight,
          ),
        ),
      );
    }

    final cornerRadius = switch (widget.shape) {
      ZSkeletonShape.rect => 0.0,
      ZSkeletonShape.rounded => t.radiusSm,
      ZSkeletonShape.pill => t.radiusPill,
      ZSkeletonShape.circle => 0.0,
    };

    return ExcludeSemantics(
      child: _ZSkeletonShimmerBox(
        animation: animation,
        scopeBoxGetter: _hasSharedScope ? _resolveScopeRenderBox : null,
        baseColor: t.baseColor,
        highlightColor: t.highlightColor,
        sweepFraction: t.shimmerSweepFraction,
        tiltDegrees: t.shimmerTiltDegrees,
        width: effectiveWidth,
        height: effectiveHeight,
        shape: widget.shape,
        cornerRadius: cornerRadius,
      ),
    );
  }
}

class _ZSkeletonShimmerBox extends LeafRenderObjectWidget {
  const _ZSkeletonShimmerBox({
    required this.animation,
    required this.scopeBoxGetter,
    required this.baseColor,
    required this.highlightColor,
    required this.sweepFraction,
    required this.tiltDegrees,
    required this.width,
    required this.height,
    required this.shape,
    required this.cornerRadius,
  });

  final Animation<double> animation;
  final RenderBox? Function()? scopeBoxGetter;
  final Color baseColor;
  final Color highlightColor;
  final double sweepFraction;
  final double tiltDegrees;
  final double? width;
  final double height;
  final ZSkeletonShape shape;
  final double cornerRadius;

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderZSkeletonShimmerBox(
      animation: animation,
      scopeBoxGetter: scopeBoxGetter,
      baseColor: baseColor,
      highlightColor: highlightColor,
      sweepFraction: sweepFraction,
      tiltDegrees: tiltDegrees,
      preferredWidth: width,
      preferredHeight: height,
      shape: shape,
      cornerRadius: cornerRadius,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderZSkeletonShimmerBox renderObject,
  ) {
    renderObject
      ..animation = animation
      ..scopeBoxGetter = scopeBoxGetter
      ..updateColors(baseColor, highlightColor)
      ..sweepFraction = sweepFraction
      ..tiltDegrees = tiltDegrees
      ..preferredWidth = width
      ..preferredHeight = height
      ..shape = shape
      ..cornerRadius = cornerRadius;
  }
}

class _RenderZSkeletonShimmerBox extends RenderBox {
  _RenderZSkeletonShimmerBox({
    required Animation<double> animation,
    required RenderBox? Function()? scopeBoxGetter,
    required Color baseColor,
    required Color highlightColor,
    required double sweepFraction,
    required double tiltDegrees,
    required double? preferredWidth,
    required double preferredHeight,
    required ZSkeletonShape shape,
    required double cornerRadius,
  })  : _animation = animation,
        _scopeBoxGetter = scopeBoxGetter,
        _baseColor = baseColor,
        _highlightColor = highlightColor,
        _sweepFraction = sweepFraction,
        _tiltDegrees = tiltDegrees,
        _preferredWidth = preferredWidth,
        _preferredHeight = preferredHeight,
        _shape = shape,
        _cornerRadius = cornerRadius,
        _bellColors = _buildBellColors(baseColor, highlightColor) {
    _updateAxis();
  }

  final Paint _paint = Paint()..isAntiAlias = true;
  Animation<double> _animation;
  RenderBox? Function()? _scopeBoxGetter;
  Color _baseColor;
  Color _highlightColor;
  double _sweepFraction;
  double _tiltDegrees;
  double? _preferredWidth;
  double _preferredHeight;
  ZSkeletonShape _shape;
  double _cornerRadius;
  List<Color> _bellColors;
  double _dx = 1.0;
  double _dy = 0.0;
  bool _lastWasResting = false;

  void _updateAxis() {
    final rad = _tiltDegrees * math.pi / 180.0;
    _dx = math.cos(rad);
    _dy = math.sin(rad);
  }

  void _handleTick() {
    final t = _animation.value;
    final isResting = t <= 0.0 || t >= _sweepFraction;
    if (isResting && _lastWasResting) return;
    _lastWasResting = isResting;
    markNeedsPaint();
  }

  set animation(Animation<double> value) {
    if (_animation == value) return;
    if (attached) {
      _animation.removeListener(_handleTick);
    }
    _animation = value;
    _lastWasResting = false;
    if (attached) {
      _animation.addListener(_handleTick);
    }
    markNeedsPaint();
  }

  set scopeBoxGetter(RenderBox? Function()? value) {
    if (_scopeBoxGetter == value) return;
    _scopeBoxGetter = value;
    _lastWasResting = false;
    markNeedsPaint();
  }

  void updateColors(Color baseColor, Color highlightColor) {
    if (_baseColor == baseColor && _highlightColor == highlightColor) return;
    _baseColor = baseColor;
    _highlightColor = highlightColor;
    _bellColors = _buildBellColors(baseColor, highlightColor);
    _lastWasResting = false;
    markNeedsPaint();
  }

  set sweepFraction(double value) {
    if (_sweepFraction == value) return;
    _sweepFraction = value;
    _lastWasResting = false;
    markNeedsPaint();
  }

  set tiltDegrees(double value) {
    if (_tiltDegrees == value) return;
    _tiltDegrees = value;
    _updateAxis();
    _lastWasResting = false;
    markNeedsPaint();
  }

  set preferredWidth(double? value) {
    if (_preferredWidth == value) return;
    _preferredWidth = value;
    _lastWasResting = false;
    markNeedsLayout();
  }

  set preferredHeight(double value) {
    if (_preferredHeight == value) return;
    _preferredHeight = value;
    _lastWasResting = false;
    markNeedsLayout();
  }

  set shape(ZSkeletonShape value) {
    if (_shape == value) return;
    _shape = value;
    _lastWasResting = false;
    markNeedsPaint();
  }

  set cornerRadius(double value) {
    if (_cornerRadius == value) return;
    _cornerRadius = value;
    _lastWasResting = false;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _lastWasResting = false;
    _animation.addListener(_handleTick);
  }

  @override
  void detach() {
    _animation.removeListener(_handleTick);
    super.detach();
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      (_preferredWidth != null && _preferredWidth!.isFinite)
          ? _preferredWidth!
          : 0.0;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      (_preferredWidth != null && _preferredWidth!.isFinite)
          ? _preferredWidth!
          : 0.0;

  @override
  double computeMinIntrinsicHeight(double width) =>
      _preferredHeight.isFinite ? _preferredHeight : 0.0;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _preferredHeight.isFinite ? _preferredHeight : 0.0;

  @override
  void performLayout() {
    size = BoxConstraints.tightFor(
      width: _preferredWidth,
      height: _preferredHeight,
    ).enforce(constraints).smallest;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (size.isEmpty) return;

    final t = _animation.value;
    if (t <= 0.0 || t >= _sweepFraction) {
      _lastWasResting = true;
      _paint
        ..shader = null
        ..color = _baseColor;
    } else {
      _lastWasResting = false;
      final normalized = (t / _sweepFraction).clamp(0.0, 1.0);
      final eased = Curves.easeInOutSine.transform(normalized);

      var origin = Offset.zero;
      var scopeSize = size;
      final scopeBox = _scopeBoxGetter?.call();
      if (scopeBox != null && scopeBox.attached && scopeBox.hasSize) {
        origin = localToGlobal(Offset.zero, ancestor: scopeBox);
        scopeSize = scopeBox.size;
      }

      // 将统一坐标系（单骨自身或组容器）四角投影到斜向扫光轴，确保光带完全离屏入/出场。
      const p0 = 0.0;
      final p1 = scopeSize.width * _dx;
      final p2 = scopeSize.height * _dy;
      final p3 = p1 + p2;
      final pMin = math.min(math.min(p0, p1), math.min(p2, p3));
      final pMax = math.max(math.max(p0, p1), math.max(p2, p3));
      final halfBand = math.max(scopeSize.width * 0.38, 1.0);
      final center = ui.lerpDouble(pMin - halfBand, pMax + halfBand, eased)!;
      final scopeOrigin = offset - origin;

      _paint
        ..color = _baseColor
        ..shader = ui.Gradient.linear(
          Offset(
            scopeOrigin.dx + (center - halfBand) * _dx,
            scopeOrigin.dy + (center - halfBand) * _dy,
          ),
          Offset(
            scopeOrigin.dx + (center + halfBand) * _dx,
            scopeOrigin.dy + (center + halfBand) * _dy,
          ),
          _bellColors,
          _kBellStops,
        );
    }

    final canvas = context.canvas;
    final rect = offset & size;
    switch (_shape) {
      case ZSkeletonShape.rect:
        canvas.drawRect(rect, _paint);
      case ZSkeletonShape.rounded:
      case ZSkeletonShape.pill:
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, Radius.circular(_cornerRadius)),
          _paint,
        );
      case ZSkeletonShape.circle:
        canvas.drawCircle(rect.center, rect.shortestSide / 2, _paint);
    }
  }
}

/// 预设骨架屏组：快速渲染商旅列表、卡片与表单加载占位。
class ZSkeletonGroup extends StatefulWidget {
  const ZSkeletonGroup({
    super.key,
    this.loading = true,
    this.child,
    this.preset = ZSkeletonPreset.listItem,
    this.count = 3,
    this.showAvatar = true,
    this.animate = true,
  });

  final bool loading;
  final Widget? child;
  final ZSkeletonPreset preset;
  final int count;
  final bool showAvatar;
  final bool animate;

  @override
  State<ZSkeletonGroup> createState() => _ZSkeletonGroupState();
}

class _ZSkeletonGroupState extends State<ZSkeletonGroup>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncController();
  }

  @override
  void didUpdateWidget(ZSkeletonGroup oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.loading && widget.loading) {
      _controller?.value = 0.0;
    }
    if (widget.animate != oldWidget.animate ||
        widget.loading != oldWidget.loading ||
        widget.count != oldWidget.count) {
      _syncController();
    }
  }

  bool get _shouldAnimate =>
      widget.animate &&
      widget.loading &&
      widget.count > 0 &&
      !ZMotion.isReduced(context);

  void _syncController() {
    if (_shouldAnimate) {
      final shimmerDuration = context.zTokens.skeletonTokens.shimmerDuration;
      _controller ??= AnimationController(
        vsync: this,
        duration: shimmerDuration,
      );
      if (_controller!.duration != shimmerDuration) {
        _controller!.duration = shimmerDuration;
      }
      if (!_controller!.isAnimating) {
        _controller!.repeat();
      }
    } else {
      _controller?.stop();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.skeletonTokens;
    final Animation<double>? scopeAnimation =
        _shouldAnimate ? _controller : null;

    Widget buildSkeletonContent() {
      return _ZSkeletonShimmerScope(
        animation: scopeAnimation,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < widget.count; i++) ...[
              if (i > 0) SizedBox(height: t.sectionGap),
              switch (widget.preset) {
                ZSkeletonPreset.listItem => _buildListItem(t),
                ZSkeletonPreset.card => _buildCard(t),
                ZSkeletonPreset.form => _buildFormRow(t),
              },
            ],
          ],
        ),
      );
    }

    if (widget.child == null) {
      return buildSkeletonContent();
    }

    return AnimatedSwitcher(
      duration: ZMotion.resolve(context, ZMotion.fast),
      child: widget.loading
          ? KeyedSubtree(
              key: const ValueKey<String>('z_skeleton_group_placeholder'),
              child: buildSkeletonContent(),
            )
          : KeyedSubtree(
              key: const ValueKey<String>('z_skeleton_group_content'),
              child: widget.child!,
            ),
    );
  }

  Widget _buildListItem(ZSkeletonTokens t) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.showAvatar) ...[
          ZSkeleton(
            width: t.avatarSize,
            height: t.avatarSize,
            shape: ZSkeletonShape.circle,
            animate: widget.animate,
          ),
          SizedBox(width: t.sectionGap),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              FractionallySizedBox(
                widthFactor: 0.52,
                child: ZSkeleton(
                  height: t.titleHeight,
                  animate: widget.animate,
                ),
              ),
              SizedBox(height: t.lineGap),
              ZSkeleton(
                width: double.infinity,
                height: t.lineHeight,
                animate: widget.animate,
              ),
              SizedBox(height: t.lineGap),
              FractionallySizedBox(
                widthFactor: 0.72,
                child: ZSkeleton(
                  height: t.lineHeight,
                  animate: widget.animate,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCard(ZSkeletonTokens t) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.bg,
        borderRadius: BorderRadius.circular(t.radiusMd),
      ),
      child: Padding(
        padding: const EdgeInsets.all(ZSpacing.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            FractionallySizedBox(
              widthFactor: 0.45,
              child: ZSkeleton(
                height: t.titleHeight,
                animate: widget.animate,
              ),
            ),
            SizedBox(height: t.sectionGap),
            ZSkeleton(
              width: double.infinity,
              height: t.lineHeight,
              animate: widget.animate,
            ),
            SizedBox(height: t.lineGap),
            FractionallySizedBox(
              widthFactor: 0.8,
              child: ZSkeleton(
                height: t.lineHeight,
                animate: widget.animate,
              ),
            ),
            SizedBox(height: t.sectionGap),
            Row(
              children: [
                Expanded(
                  child: ZSkeleton(
                    height: 32,
                    shape: ZSkeletonShape.pill,
                    animate: widget.animate,
                  ),
                ),
                SizedBox(width: t.sectionGap),
                Expanded(
                  child: ZSkeleton(
                    height: 32,
                    shape: ZSkeletonShape.pill,
                    animate: widget.animate,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormRow(ZSkeletonTokens t) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 72,
          child: ZSkeleton(
            height: t.lineHeight,
            animate: widget.animate,
          ),
        ),
        SizedBox(width: t.sectionGap),
        Expanded(
          child: ZSkeleton(
            height: t.titleHeight,
            animate: widget.animate,
          ),
        ),
      ],
    );
  }
}
