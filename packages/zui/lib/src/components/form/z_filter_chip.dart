import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

/// 筛选 chip：选中态主色底白字 + 右下角浅色角标勾（角标底为派生色）。
/// 支持可选前置 [icon]，默认颜色为白色（`t.iconColor`）。
/// 只引用组件层 tokens（`context.zTokens.filterChip`）。
class ZFilterChip extends StatelessWidget {
  const ZFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.iconColor,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget? icon;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.filterChip;
    final textWidget = Text(
      label,
      textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
      style: ZTextStyles.caption.copyWith(
        color: selected ? t.selectedText : t.unselectedText,
      ),
    );
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(t.radius),
            clipBehavior:
                selected ? Clip.antiAliasWithSaveLayer : Clip.antiAlias,
            child: Container(
              height: t.height,
              color: selected ? t.selectedBg : t.unselectedBg,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: ZSpacing.s3),
                    child: icon == null
                        ? textWidget
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconTheme(
                                data: IconThemeData(
                                  size: t.iconSize,
                                  color: iconColor ??
                                      (selected
                                          ? t.iconColor
                                          : t.unselectedText),
                                ),
                                child: icon!,
                              ),
                              SizedBox(width: t.iconGap),
                              textWidget,
                            ],
                          ),
                  ),
                  if (selected)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: CustomPaint(
                        size: const Size(9, 10),
                        painter: _ZCornerCheckBadgePainter(
                          bgColor: t.badgeBg,
                          checkColor: t.badgeCheck,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ZCornerCheckBadgePainter extends CustomPainter {
  const _ZCornerCheckBadgePainter({
    required this.bgColor,
    required this.checkColor,
  });

  final Color bgColor;
  final Color checkColor;

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()
      ..color = bgColor
      ..isAntiAlias = true;
    canvas.drawCircle(
      Offset(size.width - 1, size.height - 2),
      8,
      bgPaint,
    );

    final checkPaint = Paint()
      ..color = checkColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;
    final path = Path()
      ..moveTo(3.1, 5.9)
      ..lineTo(4.7, 7.5)
      ..lineTo(7.9, 4.3);
    canvas.drawPath(path, checkPaint);
  }

  @override
  bool shouldRepaint(_ZCornerCheckBadgePainter oldDelegate) {
    return oldDelegate.bgColor != bgColor ||
        oldDelegate.checkColor != checkColor;
  }
}
