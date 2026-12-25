import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

/// 骨架屏单个占位块形状。
enum ZSkeletonShape { rect, rounded, pill, circle }

/// 骨架屏预设布局模板。
enum ZSkeletonPreset { listItem, card, form }

/// 跨端通用骨架屏占位块：
/// - 支持流光（[animate]）与静态占位两种模式
/// - 传入 [child] 并切换 `loading: false` 时平滑过渡至真实内容
/// 仅引用组件层 tokens（`context.zTokens.skeleton`）。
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

class _ZSkeletonShimmerScope extends InheritedNotifier<Animation<double>> {
  const _ZSkeletonShimmerScope({
    required super.notifier,
    required super.child,
  });
}

class _ZSkeletonState extends State<ZSkeleton>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  bool _hasSharedScope = false;
  Animation<double>? _sharedAnimation;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope =
        context.dependOnInheritedWidgetOfExactType<_ZSkeletonShimmerScope>();
    _hasSharedScope = scope != null;
    _sharedAnimation = scope?.notifier;
    _syncController();
  }

  @override
  void didUpdateWidget(ZSkeleton oldWidget) {
    super.didUpdateWidget(oldWidget);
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

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.skeletonTokens;
    final reducedMotion = ZMotion.isReduced(context);
    final activeAnimation = _hasSharedScope ? _sharedAnimation : _controller;
    final showShimmer = widget.animate &&
        widget.loading &&
        !reducedMotion &&
        activeAnimation != null;

    final placeholder = _buildBone(t, showShimmer ? activeAnimation : null);
    if (widget.child == null) {
      return placeholder;
    }

    return AnimatedSwitcher(
      duration: ZMotion.resolve(context, ZMotion.fast),
      child: widget.loading
          ? KeyedSubtree(
              key: const ValueKey<String>('z_skeleton_placeholder'),
              child: placeholder,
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
    final borderRadius = switch (widget.shape) {
      ZSkeletonShape.rect => BorderRadius.zero,
      ZSkeletonShape.rounded => BorderRadius.circular(t.radiusSm),
      ZSkeletonShape.pill => BorderRadius.circular(t.radiusPill),
      ZSkeletonShape.circle => null,
    };
    final boxShape = widget.shape == ZSkeletonShape.circle
        ? BoxShape.circle
        : BoxShape.rectangle;

    if (animation == null) {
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

    if (_hasSharedScope) {
      return ExcludeSemantics(
        child: _buildShimmerBox(
          t: t,
          shift: animation.value * 2 - 1,
          borderRadius: borderRadius,
          boxShape: boxShape,
          width: effectiveWidth,
          height: effectiveHeight,
        ),
      );
    }

    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, _) {
          return _buildShimmerBox(
            t: t,
            shift: animation.value * 2 - 1,
            borderRadius: borderRadius,
            boxShape: boxShape,
            width: effectiveWidth,
            height: effectiveHeight,
          );
        },
      ),
    );
  }

  Widget _buildShimmerBox({
    required ZSkeletonTokens t,
    required double shift,
    required BorderRadius? borderRadius,
    required BoxShape boxShape,
    required double? width,
    required double height,
  }) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        shape: boxShape,
        gradient: LinearGradient(
          begin: Alignment(shift - 1.0, 0),
          end: Alignment(shift + 1.0, 0),
          colors: [
            t.baseColor,
            t.highlightColor,
            t.baseColor,
          ],
          stops: const [0.1, 0.5, 0.9],
        ),
      ),
      child: SizedBox(
        width: width,
        height: height,
      ),
    );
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

    Widget buildSkeletonContent() {
      return Column(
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
      );
    }

    final content = widget.child == null
        ? buildSkeletonContent()
        : AnimatedSwitcher(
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

    return _ZSkeletonShimmerScope(
      notifier: _shouldAnimate ? _controller : null,
      child: content,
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
