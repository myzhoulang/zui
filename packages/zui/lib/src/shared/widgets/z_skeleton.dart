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

class _ZSkeletonState extends State<ZSkeleton>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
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
    if (widget.animate && widget.loading) {
      _controller ??= AnimationController(
        vsync: this,
        duration: ZMotion.slow * 4,
      );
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
    if (_controller != null && _controller!.duration != t.shimmerDuration) {
      _controller!.duration = t.shimmerDuration;
    }

    final placeholder = _buildBone(t);
    if (widget.child == null) {
      return placeholder;
    }

    return AnimatedSwitcher(
      duration: ZMotion.fast,
      child: widget.loading ? placeholder : widget.child!,
    );
  }

  Widget _buildBone(ZSkeletonTokens t) {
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

    if (!widget.animate || _controller == null) {
      return ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: t.baseColor,
            borderRadius: borderRadius,
            shape: widget.shape == ZSkeletonShape.circle
                ? BoxShape.circle
                : BoxShape.rectangle,
          ),
          child: SizedBox(
            width: effectiveWidth,
            height: effectiveHeight,
          ),
        ),
      );
    }

    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _controller!,
        builder: (context, _) {
          final shift = _controller!.value * 2 - 1;
          return DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              shape: widget.shape == ZSkeletonShape.circle
                  ? BoxShape.circle
                  : BoxShape.rectangle,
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
              width: effectiveWidth,
              height: effectiveHeight,
            ),
          );
        },
      ),
    );
  }
}

/// 预设骨架屏组：快速渲染商旅列表、卡片与表单加载占位。
class ZSkeletonGroup extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final t = context.zTokens.skeletonTokens;
    if (!loading && child != null) {
      return child!;
    }

    final skeletonContent = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < count; i++) ...[
          if (i > 0) SizedBox(height: t.sectionGap),
          switch (preset) {
            ZSkeletonPreset.listItem => _buildListItem(t),
            ZSkeletonPreset.card => _buildCard(t),
            ZSkeletonPreset.form => _buildFormRow(t),
          },
        ],
      ],
    );

    if (child == null) return skeletonContent;
    return AnimatedSwitcher(
      duration: ZMotion.fast,
      child: loading ? skeletonContent : child!,
    );
  }

  Widget _buildListItem(ZSkeletonTokens t) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showAvatar) ...[
          ZSkeleton(
            width: t.avatarSize,
            height: t.avatarSize,
            shape: ZSkeletonShape.circle,
            animate: animate,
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
                  animate: animate,
                ),
              ),
              SizedBox(height: t.lineGap),
              ZSkeleton(
                width: double.infinity,
                height: t.lineHeight,
                animate: animate,
              ),
              SizedBox(height: t.lineGap),
              FractionallySizedBox(
                widthFactor: 0.72,
                child: ZSkeleton(
                  height: t.lineHeight,
                  animate: animate,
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
                animate: animate,
              ),
            ),
            SizedBox(height: t.sectionGap),
            ZSkeleton(
              width: double.infinity,
              height: t.lineHeight,
              animate: animate,
            ),
            SizedBox(height: t.lineGap),
            FractionallySizedBox(
              widthFactor: 0.8,
              child: ZSkeleton(
                height: t.lineHeight,
                animate: animate,
              ),
            ),
            SizedBox(height: t.sectionGap),
            Row(
              children: [
                Expanded(
                  child: ZSkeleton(
                    height: 32,
                    shape: ZSkeletonShape.pill,
                    animate: animate,
                  ),
                ),
                SizedBox(width: t.sectionGap),
                Expanded(
                  child: ZSkeleton(
                    height: 32,
                    shape: ZSkeletonShape.pill,
                    animate: animate,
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
            animate: animate,
          ),
        ),
        SizedBox(width: t.sectionGap),
        Expanded(
          child: ZSkeleton(
            height: t.titleHeight,
            animate: animate,
          ),
        ),
      ],
    );
  }
}
