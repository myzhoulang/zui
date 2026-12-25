import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

/// 通用安全水印原语：直连冻结 [ZTokens]，支持单/多行错位平铺且完全透传手势。
class ZWatermark extends StatelessWidget {
  const ZWatermark({
    super.key,
    required this.lines,
    this.child,
    this.gapX = 96,
    this.gapY = 72,
    this.rotateDegrees = -22,
    this.opacity = 0.14,
  });

  /// 单行文字便捷构造。
  ZWatermark.text(
    String text, {
    super.key,
    this.child,
    this.gapX = 96,
    this.gapY = 72,
    this.rotateDegrees = -22,
    this.opacity = 0.14,
  }) : lines = <String>[text];

  final List<String> lines;
  final Widget? child;
  final double gapX;
  final double gapY;
  final double rotateDegrees;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final direction = Directionality.of(context);
    final textStyle = ZTextStyles.caption.copyWith(
      color: t.textTertiary.withValues(alpha: opacity.clamp(0.0, 1.0)),
      fontWeight: FontWeight.w500,
    );

    final overlay = IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _ZWatermarkPainter(
            lines: lines,
            textStyle: textStyle,
            direction: direction,
            gapX: gapX,
            gapY: gapY,
            rotateRadians: rotateDegrees * math.pi / 180,
          ),
        ),
      ),
    );

    if (child == null) {
      return overlay;
    }

    return Stack(
      children: [
        child!,
        Positioned.fill(child: overlay),
      ],
    );
  }
}

class _ZWatermarkPainter extends CustomPainter {
  const _ZWatermarkPainter({
    required this.lines,
    required this.textStyle,
    required this.direction,
    required this.gapX,
    required this.gapY,
    required this.rotateRadians,
  });

  final List<String> lines;
  final TextStyle textStyle;
  final TextDirection direction;
  final double gapX;
  final double gapY;
  final double rotateRadians;

  @override
  void paint(Canvas canvas, Size size) {
    if (lines.isEmpty || size.isEmpty) return;

    final joined = lines.where((l) => l.isNotEmpty).join('\n');
    if (joined.isEmpty) return;

    final painter = TextPainter(
      text: TextSpan(text: joined, style: textStyle),
      textDirection: direction,
      textAlign: TextAlign.center,
    )..layout();

    final stepX = math.max(painter.width + gapX, 48.0);
    final stepY = math.max(painter.height + gapY, 48.0);

    canvas.save();
    canvas.clipRect(Offset.zero & size);

    var row = 0;
    for (double y = -stepY; y < size.height + stepY; y += stepY) {
      final offsetX = (row.isOdd ? stepX / 2 : 0.0) - stepX;
      for (double x = offsetX; x < size.width + stepX; x += stepX) {
        canvas.save();
        canvas.translate(x + painter.width / 2, y + painter.height / 2);
        canvas.rotate(rotateRadians);
        painter.paint(
          canvas,
          Offset(-painter.width / 2, -painter.height / 2),
        );
        canvas.restore();
      }
      row++;
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(_ZWatermarkPainter oldDelegate) {
    return lines != oldDelegate.lines ||
        textStyle != oldDelegate.textStyle ||
        direction != oldDelegate.direction ||
        gapX != oldDelegate.gapX ||
        gapY != oldDelegate.gapY ||
        rotateRadians != oldDelegate.rotateRadians;
  }
}
