import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

/// 分割线文字或自定义内容的水平对齐位置。
enum ZDividerContentPosition { left, center, right }

/// 通用分割线原语：直连冻结 [ZTokens]，支持水平/竖直、实线/虚线及文案插槽。
class ZDivider extends StatelessWidget {
  const ZDivider({
    super.key,
    this.direction = Axis.horizontal,
    this.dashed = false,
    this.label,
    this.child,
    this.contentPosition = ZDividerContentPosition.center,
    this.thickness = 0.5,
    this.indent = 0,
    this.endIndent = 0,
    this.margin,
  }) : assert(thickness > 0, 'thickness must be greater than 0');

  final Axis direction;
  final bool dashed;
  final String? label;
  final Widget? child;
  final ZDividerContentPosition contentPosition;
  final double thickness;
  final double indent;
  final double endIndent;
  final EdgeInsetsGeometry? margin;

  Widget _buildLine(Color color) {
    if (!dashed) {
      return direction == Axis.horizontal
          ? SizedBox(height: thickness, child: ColoredBox(color: color))
          : SizedBox(width: thickness, child: ColoredBox(color: color));
    }
    return CustomPaint(
      size: direction == Axis.horizontal
          ? Size(double.infinity, thickness)
          : Size(thickness, double.infinity),
      painter: _ZDashedLinePainter(
        color: color,
        direction: direction,
        thickness: thickness,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;

    if (direction == Axis.vertical) {
      Widget vertical = Padding(
        padding: EdgeInsets.only(top: indent, bottom: endIndent),
        child: _buildLine(t.border),
      );
      if (margin != null) {
        vertical = Padding(padding: margin!, child: vertical);
      }
      return vertical;
    }

    final content = child ??
        ((label != null && label!.isNotEmpty)
            ? Text(
                label!,
                textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                style: ZTextStyles.caption.copyWith(color: t.textTertiary),
              )
            : null);

    Widget result;
    if (content == null) {
      result = Padding(
        padding: EdgeInsets.only(left: indent, right: endIndent),
        child: _buildLine(t.border),
      );
    } else {
      final line = _buildLine(t.border);
      final (leftFlex, rightFlex) = switch (contentPosition) {
        ZDividerContentPosition.left => (1, 6),
        ZDividerContentPosition.center => (1, 1),
        ZDividerContentPosition.right => (6, 1),
      };
      result = Padding(
        padding: EdgeInsets.only(left: indent, right: endIndent),
        child: Row(
          children: [
            Expanded(flex: leftFlex, child: line),
            Flexible(
              flex: 0,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: ZSpacing.s3),
                child: content,
              ),
            ),
            Expanded(flex: rightFlex, child: line),
          ],
        ),
      );
    }

    if (margin != null) {
      result = Padding(padding: margin!, child: result);
    }
    return result;
  }
}

class _ZDashedLinePainter extends CustomPainter {
  const _ZDashedLinePainter({
    required this.color,
    required this.direction,
    required this.thickness,
  });

  final Color color;
  final Axis direction;
  final double thickness;

  static const double _dashLength = 4.0;
  static const double _dashGap = 3.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = thickness
      ..style = PaintingStyle.stroke;

    final path = Path();
    if (direction == Axis.horizontal) {
      final y = size.height / 2;
      double x = 0;
      while (x < size.width) {
        final endX = (x + _dashLength).clamp(0.0, size.width);
        path.moveTo(x, y);
        path.lineTo(endX, y);
        x += _dashLength + _dashGap;
      }
    } else {
      final x = size.width / 2;
      double y = 0;
      while (y < size.height) {
        final endY = (y + _dashLength).clamp(0.0, size.height);
        path.moveTo(x, y);
        path.lineTo(x, endY);
        y += _dashLength + _dashGap;
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_ZDashedLinePainter oldDelegate) {
    return color != oldDelegate.color ||
        direction != oldDelegate.direction ||
        thickness != oldDelegate.thickness;
  }
}
