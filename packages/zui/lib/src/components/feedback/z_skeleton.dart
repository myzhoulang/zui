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
  bool _disableAnimations = false;

  bool get _shouldAnimate =>
      widget.animate && widget.loading && !_disableAnimations;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _disableAnimations = MediaQuery.disableAnimationsOf(context);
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
    if (_shouldAnimate) {
      final duration = context.zTokens.skeletonTokens.shimmerDuration;
      final controller = _controller ??= AnimationController(
        vsync: this,
        duration: duration,
      );
      if (controller.duration != duration) {
        controller.duration = duration;
      }
      if (!controller.isAnimating) {
        controller.repeat();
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
    final placeholder = _ZSkeletonBone(
      key: const ValueKey<String>('z_skeleton_placeholder'),
      width: widget.width,
      height: widget.height,
      shape: widget.shape,
      tokens: t,
      animation: _shouldAnimate ? _controller : null,
    );
    if (widget.child == null) {
      return placeholder;
    }

    return AnimatedSwitcher(
      duration: _disableAnimations ? Duration.zero : ZMotion.fast,
      child: widget.loading
          ? placeholder
          : KeyedSubtree(
              key: const ValueKey<String>('z_skeleton_content'),
              child: widget.child!,
            ),
    );
  }
}

class _ZSkeletonBone extends StatelessWidget {
  const _ZSkeletonBone({
    super.key,
    this.width,
    this.height,
    this.shape = ZSkeletonShape.rounded,
    required this.tokens,
    this.animation,
  });

  final double? width;
  final double? height;
  final ZSkeletonShape shape;
  final ZSkeletonTokens tokens;
  final Animation<double>? animation;

  @override
  Widget build(BuildContext context) {
    final effectiveHeight = height ?? tokens.lineHeight;
    final effectiveWidth =
        shape == ZSkeletonShape.circle ? (width ?? effectiveHeight) : width;
    final borderRadius = switch (shape) {
      ZSkeletonShape.rect => BorderRadius.zero,
      ZSkeletonShape.rounded => BorderRadius.circular(tokens.radiusSm),
      ZSkeletonShape.pill => BorderRadius.circular(tokens.radiusPill),
      ZSkeletonShape.circle => null,
    };
    final boxShape =
        shape == ZSkeletonShape.circle ? BoxShape.circle : BoxShape.rectangle;

    final anim = animation;
    if (anim == null) {
      return ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tokens.baseColor,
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

    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: anim,
        builder: (context, _) {
          final shift = anim.value * 2 - 1;
          return DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              shape: boxShape,
              gradient: LinearGradient(
                begin: Alignment(shift - 1.0, 0),
                end: Alignment(shift + 1.0, 0),
                colors: [
                  tokens.baseColor,
                  tokens.highlightColor,
                  tokens.baseColor,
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
  bool _disableAnimations = false;

  bool get _shouldAnimate =>
      widget.animate &&
      widget.loading &&
      widget.count > 0 &&
      !_disableAnimations;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _disableAnimations = MediaQuery.disableAnimationsOf(context);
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

  void _syncController() {
    if (_shouldAnimate) {
      final duration = context.zTokens.skeletonTokens.shimmerDuration;
      final controller = _controller ??= AnimationController(
        vsync: this,
        duration: duration,
      );
      if (controller.duration != duration) {
        controller.duration = duration;
      }
      if (!controller.isAnimating) {
        controller.repeat();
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

    if (widget.child == null) {
      return _buildSkeletonContent(t);
    }

    return AnimatedSwitcher(
      duration: _disableAnimations ? Duration.zero : ZMotion.fast,
      child: widget.loading
          ? KeyedSubtree(
              key: const ValueKey<String>('z_skeleton_group_placeholder'),
              child: _buildSkeletonContent(t),
            )
          : KeyedSubtree(
              key: const ValueKey<String>('z_skeleton_group_content'),
              child: widget.child!,
            ),
    );
  }

  Widget _buildSkeletonContent(ZSkeletonTokens t) {
    final animation = _shouldAnimate ? _controller : null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < widget.count; i++) ...[
          if (i > 0) SizedBox(height: t.sectionGap),
          switch (widget.preset) {
            ZSkeletonPreset.listItem => _buildListItem(t, animation),
            ZSkeletonPreset.card => _buildCard(t, animation),
            ZSkeletonPreset.form => _buildFormRow(t, animation),
          },
        ],
      ],
    );
  }

  Widget _buildListItem(ZSkeletonTokens t, Animation<double>? animation) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.showAvatar) ...[
          _ZSkeletonBone(
            width: t.avatarSize,
            height: t.avatarSize,
            shape: ZSkeletonShape.circle,
            tokens: t,
            animation: animation,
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
                child: _ZSkeletonBone(
                  height: t.titleHeight,
                  tokens: t,
                  animation: animation,
                ),
              ),
              SizedBox(height: t.lineGap),
              _ZSkeletonBone(
                width: double.infinity,
                height: t.lineHeight,
                tokens: t,
                animation: animation,
              ),
              SizedBox(height: t.lineGap),
              FractionallySizedBox(
                widthFactor: 0.72,
                child: _ZSkeletonBone(
                  height: t.lineHeight,
                  tokens: t,
                  animation: animation,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCard(ZSkeletonTokens t, Animation<double>? animation) {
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
              child: _ZSkeletonBone(
                height: t.titleHeight,
                tokens: t,
                animation: animation,
              ),
            ),
            SizedBox(height: t.sectionGap),
            _ZSkeletonBone(
              width: double.infinity,
              height: t.lineHeight,
              tokens: t,
              animation: animation,
            ),
            SizedBox(height: t.lineGap),
            FractionallySizedBox(
              widthFactor: 0.8,
              child: _ZSkeletonBone(
                height: t.lineHeight,
                tokens: t,
                animation: animation,
              ),
            ),
            SizedBox(height: t.sectionGap),
            Row(
              children: [
                Expanded(
                  child: _ZSkeletonBone(
                    height: 32,
                    shape: ZSkeletonShape.pill,
                    tokens: t,
                    animation: animation,
                  ),
                ),
                SizedBox(width: t.sectionGap),
                Expanded(
                  child: _ZSkeletonBone(
                    height: 32,
                    shape: ZSkeletonShape.pill,
                    tokens: t,
                    animation: animation,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormRow(ZSkeletonTokens t, Animation<double>? animation) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 72,
          child: _ZSkeletonBone(
            height: t.lineHeight,
            tokens: t,
            animation: animation,
          ),
        ),
        SizedBox(width: t.sectionGap),
        Expanded(
          child: _ZSkeletonBone(
            height: t.titleHeight,
            tokens: t,
            animation: animation,
          ),
        ),
      ],
    );
  }
}
