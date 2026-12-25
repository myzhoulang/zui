import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

/// 进度条形态。
enum ZProgressType { linear, circle }

/// 进度条语义状态。
enum ZProgressStatus { normal, success, warning, danger }

/// 通用进度条原语：直连冻结 [ZTokens]，支持线性与环形双形态、无动画策略与百分比语义。
class ZProgress extends StatelessWidget {
  const ZProgress({
    super.key,
    required this.value,
    this.type = ZProgressType.linear,
    this.status = ZProgressStatus.normal,
    this.strokeWidth = 6.0,
    this.circleSize = 84.0,
    this.showLabel = true,
    this.label,
    this.center,
    this.animate = true,
    this.semanticLabel,
  })  : assert(strokeWidth > 0, 'strokeWidth must be greater than 0'),
        assert(circleSize > 0, 'circleSize must be greater than 0');

  /// 进度比例（自动 clamp 至 `0.0..1.0`）。
  final double value;
  final ZProgressType type;
  final ZProgressStatus status;
  final double strokeWidth;
  final double circleSize;
  final bool showLabel;
  final String? label;
  final Widget? center;
  final bool animate;
  final String? semanticLabel;

  Color _resolveActiveColor(ZTokens t) => switch (status) {
        ZProgressStatus.normal => t.primary,
        ZProgressStatus.success => t.success,
        ZProgressStatus.warning => t.warning,
        ZProgressStatus.danger => t.danger,
      };

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final clamped = value.clamp(0.0, 1.0);
    final activeColor = _resolveActiveColor(t);
    final trackColor = t.border;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final shouldAnimate = animate && !disableAnimations;
    final percentText = label ?? '${(clamped * 100).round()}%';

    Widget content;
    if (shouldAnimate) {
      content = TweenAnimationBuilder<double>(
        tween: Tween<double>(end: clamped),
        duration: ZMotion.normal,
        curve: Curves.easeOutCubic,
        builder: (context, animatedValue, _) => _buildBody(
          t: t,
          value: animatedValue,
          activeColor: activeColor,
          trackColor: trackColor,
          percentText: label ?? '${(animatedValue * 100).round()}%',
        ),
      );
    } else {
      content = _buildBody(
        t: t,
        value: clamped,
        activeColor: activeColor,
        trackColor: trackColor,
        percentText: percentText,
      );
    }

    return Semantics(
      label: semanticLabel,
      value: percentText,
      child: content,
    );
  }

  Widget _buildBody({
    required ZTokens t,
    required double value,
    required Color activeColor,
    required Color trackColor,
    required String percentText,
  }) {
    if (type == ZProgressType.circle) {
      final centerChild = center ??
          (showLabel
              ? Text(
                  percentText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                  style: ZTextStyles.section.copyWith(
                    color: t.textPrimary,
                  ),
                )
              : null);

      return SizedBox(
        width: circleSize,
        height: circleSize,
        child: CustomPaint(
          painter: _ZCircleProgressPainter(
            value: value,
            activeColor: activeColor,
            trackColor: trackColor,
            strokeWidth: strokeWidth,
          ),
          child: centerChild == null
              ? null
              : Padding(
                  padding: EdgeInsets.all(strokeWidth + ZSpacing.s1),
                  child: Center(child: centerChild),
                ),
        ),
      );
    }

    final track = Expanded(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(ZRadius.pill),
        child: SizedBox(
          height: strokeWidth,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: trackColor),
              FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: value,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: activeColor,
                    borderRadius: BorderRadius.circular(ZRadius.pill),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (!showLabel) {
      return Row(children: [track]);
    }

    return Row(
      children: [
        track,
        const SizedBox(width: ZSpacing.s2),
        Text(
          percentText,
          textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
          style: ZTextStyles.caption.copyWith(
            color: t.textSecondary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _ZCircleProgressPainter extends CustomPainter {
  const _ZCircleProgressPainter({
    required this.value,
    required this.activeColor,
    required this.trackColor,
    required this.strokeWidth,
  });

  final double value;
  final Color activeColor;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    if (radius <= 0) return;

    final trackPaint = Paint()
      ..color = trackColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, trackPaint);

    if (value <= 0) return;
    final activePaint = Paint()
      ..color = activeColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * value.clamp(0.0, 1.0),
      false,
      activePaint,
    );
  }

  @override
  bool shouldRepaint(_ZCircleProgressPainter oldDelegate) {
    return value != oldDelegate.value ||
        activeColor != oldDelegate.activeColor ||
        trackColor != oldDelegate.trackColor ||
        strokeWidth != oldDelegate.strokeWidth;
  }
}
