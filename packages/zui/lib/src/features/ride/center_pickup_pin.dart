import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

/// 选上车点屏幕中心固定大头针（放在 Flutter Stack 层，拖动地图时平滑抬起）
class CenterPickupPin extends StatelessWidget {
  const CenterPickupPin({
    required this.title,
    this.isDragging = false,
    this.subtitle,
    super.key,
  });

  final String title;
  final String? subtitle;
  final bool isDragging;

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    return IgnorePointer(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: ZMotion.resolve(context, ZMotion.fast),
            curve: ZMotion.standardCurve,
            transform: Matrix4.translationValues(0, isDragging ? -10 : 0, 0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: t.surface,
                    borderRadius: const BorderRadius.all(
                      Radius.circular(ZRadius.pill),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: ZSpacing.s3,
                      vertical: ZSpacing.s2,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          isDragging ? '松手确认上车点' : title,
                          textHeightBehavior:
                              ZTextStyles.defaultTextHeightBehavior,
                          style: ZTextStyles.body.copyWith(
                            fontWeight: FontWeight.w600,
                            color: t.textPrimary,
                          ),
                        ),
                        if (subtitle != null && !isDragging) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle!,
                            textHeightBehavior:
                                ZTextStyles.defaultTextHeightBehavior,
                            style: ZTextStyles.caption.copyWith(
                              color: t.primary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: t.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                ),
                Container(
                  width: 2.5,
                  height: 12,
                  color: t.primary,
                ),
              ],
            ),
          ),
          Container(
            width: isDragging ? 10 : 6,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.25),
              borderRadius: const BorderRadius.all(
                Radius.circular(ZRadius.pill),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
