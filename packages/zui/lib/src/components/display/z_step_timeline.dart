import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import '../../internal/z_pressable.dart';

/// 步骤时间轴排列方向。
enum ZStepTimelineDirection { vertical, horizontal }

/// 单个步骤节点状态。
enum ZStepStatus { completed, active, pending, error }

/// 单个步骤节点定义。
class ZStepItem {
  const ZStepItem({
    required this.title,
    this.subtitle,
    this.time,
    this.status,
    this.icon,
    this.trailing,
    this.content,
  });

  final String title;
  final String? subtitle;
  final String? time;
  final ZStepStatus? status;
  final Widget? icon;
  final Widget? trailing;
  final Widget? content;
}

/// 跨端通用步骤时间轴组件（1A 轻盈留白 + 2B 三端统一按压反馈）。
/// 适用于审批流、订单进度、行程轨迹；支持竖向/横向布局及单节点异常态覆盖。
/// 横向布局在节点数 > 4 时自动开启横向滚动，确保 360px 窄屏与 1.3x 字体缩放零溢出。
/// 仅引用组件层 tokens（`context.zTokens.stepTimeline`）。
class ZStepTimeline extends StatelessWidget {
  const ZStepTimeline({
    super.key,
    required this.steps,
    this.currentStep = 0,
    this.direction = ZStepTimelineDirection.vertical,
    this.onStepTap,
  });

  final List<ZStepItem> steps;
  final int currentStep;
  final ZStepTimelineDirection direction;
  final ValueChanged<int>? onStepTap;

  ZStepStatus _resolveStatus(int index, ZStepItem item) {
    if (item.status != null) return item.status!;
    if (index < currentStep) return ZStepStatus.completed;
    if (index == currentStep) return ZStepStatus.active;
    return ZStepStatus.pending;
  }

  @override
  Widget build(BuildContext context) {
    if (steps.isEmpty) return const SizedBox.shrink();
    final t = context.zTokens.stepTimeline;

    return direction == ZStepTimelineDirection.vertical
        ? _buildVertical(context, t)
        : _buildHorizontal(context, t);
  }

  Widget _buildVertical(BuildContext context, ZStepTimelineTokens t) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < steps.length; i++)
          _buildVerticalItem(context, t, i, steps[i]),
      ],
    );
  }

  Widget _buildVerticalItem(
    BuildContext context,
    ZStepTimelineTokens t,
    int index,
    ZStepItem item,
  ) {
    final status = _resolveStatus(index, item);
    final isLast = index == steps.length - 1;
    final lineColor = status == ZStepStatus.completed
        ? t.completedLineColor
        : t.pendingLineColor;
    final titleColor = switch (status) {
      ZStepStatus.completed => t.titleColor,
      ZStepStatus.active => t.activeTitleColor,
      ZStepStatus.pending => t.pendingTitleColor,
      ZStepStatus.error => t.errorTitleColor,
    };

    final rowContent = IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: t.activeNodeSize,
            child: Column(
              children: [
                SizedBox(
                  height: t.activeNodeSize,
                  child:
                      Center(child: _buildNode(context, t, status, item.icon)),
                ),
                if (!isLast)
                  Expanded(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: TweenAnimationBuilder<Color?>(
                        tween: ColorTween(end: lineColor),
                        duration: ZMotion.resolve(context, ZMotion.normal),
                        curve: ZMotion.effectsCurve,
                        builder: (context, color, _) => SizedBox(
                          width: t.lineThickness,
                          height: double.infinity,
                          child: ColoredBox(color: color ?? lineColor),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: t.contentGap),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : t.itemSpacing),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textHeightBehavior:
                              ZTextStyles.defaultTextHeightBehavior,
                          style: ZTextStyles.body.copyWith(
                            color: titleColor,
                            fontWeight: status == ZStepStatus.active ||
                                    status == ZStepStatus.error
                                ? FontWeight.w600
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                      if (item.time != null && item.time!.isNotEmpty) ...[
                        const SizedBox(width: ZSpacing.s2),
                        Text(
                          item.time!,
                          textHeightBehavior:
                              ZTextStyles.defaultTextHeightBehavior,
                          style: ZTextStyles.caption.copyWith(
                            color: t.timeColor,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                      if (item.trailing != null) ...[
                        const SizedBox(width: ZSpacing.s2),
                        item.trailing!,
                      ],
                    ],
                  ),
                  if (item.subtitle != null && item.subtitle!.isNotEmpty) ...[
                    const SizedBox(height: ZSpacing.s1),
                    Text(
                      item.subtitle!,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                      style: ZTextStyles.caption.copyWith(
                        color: t.subtitleColor,
                      ),
                    ),
                  ],
                  if (item.content != null) ...[
                    const SizedBox(height: ZSpacing.s2),
                    item.content!,
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );

    if (onStepTap == null) return rowContent;

    return ZPressable(
      onTap: () => onStepTap!(index),
      minHeight: 44,
      pressedOpacity: 0.72,
      child: rowContent,
    );
  }

  Widget _buildHorizontal(BuildContext context, ZStepTimelineTokens t) {
    final scrollable = steps.length > 4;

    Widget buildItem(int i) {
      final item = steps[i];
      final status = _resolveStatus(i, item);
      final isFirst = i == 0;
      final isLast = i == steps.length - 1;
      final prevCompleted = !isFirst &&
          _resolveStatus(i - 1, steps[i - 1]) == ZStepStatus.completed;
      final leftColor =
          prevCompleted ? t.completedLineColor : t.pendingLineColor;
      final rightColor = status == ZStepStatus.completed
          ? t.completedLineColor
          : t.pendingLineColor;
      final titleColor = switch (status) {
        ZStepStatus.completed => t.titleColor,
        ZStepStatus.active => t.activeTitleColor,
        ZStepStatus.pending => t.pendingTitleColor,
        ZStepStatus.error => t.errorTitleColor,
      };

      final cell = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            height: t.activeNodeSize,
            child: Row(
              children: [
                Expanded(
                  child: isFirst
                      ? const SizedBox.shrink()
                      : TweenAnimationBuilder<Color?>(
                          tween: ColorTween(end: leftColor),
                          duration: ZMotion.resolve(context, ZMotion.normal),
                          curve: ZMotion.effectsCurve,
                          builder: (context, color, _) => SizedBox(
                            height: t.lineThickness,
                            child: ColoredBox(color: color ?? leftColor),
                          ),
                        ),
                ),
                _buildNode(context, t, status, item.icon),
                Expanded(
                  child: isLast
                      ? const SizedBox.shrink()
                      : TweenAnimationBuilder<Color?>(
                          tween: ColorTween(end: rightColor),
                          duration: ZMotion.resolve(context, ZMotion.normal),
                          curve: ZMotion.effectsCurve,
                          builder: (context, color, _) => SizedBox(
                            height: t.lineThickness,
                            child: ColoredBox(color: color ?? rightColor),
                          ),
                        ),
                ),
              ],
            ),
          ),
          const SizedBox(height: ZSpacing.s2),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZSpacing.s1),
            child: Text(
              item.title,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
              style: ZTextStyles.caption.copyWith(
                color: titleColor,
                fontWeight:
                    status == ZStepStatus.active || status == ZStepStatus.error
                        ? FontWeight.w600
                        : FontWeight.w400,
              ),
            ),
          ),
          if (item.time != null && item.time!.isNotEmpty) ...[
            const SizedBox(height: ZSpacing.s1 / 2),
            Text(
              item.time!,
              maxLines: 1,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
              style: ZTextStyles.tag.copyWith(
                color: t.timeColor,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ],
      );

      final wrapped = onStepTap == null
          ? cell
          : ZPressable(
              onTap: () => onStepTap!(i),
              minHeight: 44,
              pressedOpacity: 0.72,
              child: cell,
            );

      return scrollable
          ? SizedBox(width: 84, child: wrapped)
          : Expanded(child: wrapped);
    }

    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < steps.length; i++) buildItem(i),
      ],
    );

    if (!scrollable) return row;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: row,
    );
  }

  Widget _buildNode(
    BuildContext context,
    ZStepTimelineTokens t,
    ZStepStatus status,
    Widget? icon,
  ) {
    final Widget node = switch (status) {
      ZStepStatus.completed => DecoratedBox(
          decoration: BoxDecoration(
            color: t.completedNodeColor,
            shape: BoxShape.circle,
          ),
          child: SizedBox(
            width: t.nodeSize,
            height: t.nodeSize,
            child: Center(
              child: icon != null
                  ? IconTheme(
                      data: IconThemeData(
                        size: 12,
                        color: t.completedIconColor,
                      ),
                      child: icon,
                    )
                  : Icon(
                      Icons.check,
                      size: 12,
                      color: t.completedIconColor,
                    ),
            ),
          ),
        ),
      ZStepStatus.active => DecoratedBox(
          decoration: BoxDecoration(
            color: t.activeNodeRingColor,
            shape: BoxShape.circle,
          ),
          child: SizedBox(
            width: t.activeNodeSize,
            height: t.activeNodeSize,
            child: Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: t.activeNodeColor,
                  shape: BoxShape.circle,
                ),
                child: SizedBox(width: t.dotSize, height: t.dotSize),
              ),
            ),
          ),
        ),
      ZStepStatus.pending => DecoratedBox(
          decoration: BoxDecoration(
            color: t.pendingNodeColor,
            shape: BoxShape.circle,
          ),
          child: SizedBox(width: t.dotSize, height: t.dotSize),
        ),
      ZStepStatus.error => DecoratedBox(
          decoration: BoxDecoration(
            color: t.errorNodeColor,
            shape: BoxShape.circle,
          ),
          child: SizedBox(
            width: t.nodeSize,
            height: t.nodeSize,
            child: Center(
              child: icon != null
                  ? IconTheme(
                      data: IconThemeData(size: 12, color: t.errorIconColor),
                      child: icon,
                    )
                  : Icon(
                      Icons.close,
                      size: 12,
                      color: t.errorIconColor,
                    ),
            ),
          ),
        ),
    };

    return AnimatedSwitcher(
      duration: ZMotion.resolve(context, ZMotion.fast),
      switchInCurve: ZMotion.enterCurve,
      switchOutCurve: ZMotion.exitCurve,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ZMotion.shouldAnimateSpatial(context)
            ? ScaleTransition(
                scale: animation.drive(Tween<double>(begin: 0.7, end: 1.0)),
                child: child,
              )
            : child,
      ),
      child: KeyedSubtree(
        key: ValueKey<ZStepStatus>(status),
        child: node,
      ),
    );
  }
}
