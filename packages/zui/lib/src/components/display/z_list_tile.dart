import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import '../../internal/z_pressable.dart';

/// 列表项密度尺寸（1A 轻盈密度）。
enum ZListTileSize { md, lg }

/// 跨端通用列表项组件（1A 轻盈密度 + 2B 三端统一按压反馈）。
/// 适用于订单列表、设置项、行程卡片行与选择列表；支持标签、角标/红点、加载、禁用、选中与分割线。
/// 仅引用组件层 tokens（`context.zTokens.listTile`）。
class ZListTile extends StatelessWidget {
  const ZListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.value,
    this.leading,
    this.trailing,
    this.tag,
    this.badge,
    this.dot = false,
    this.size = ZListTileSize.md,
    this.isLink = false,
    this.loading = false,
    this.disabled = false,
    this.selected = false,
    this.showDivider = true,
    this.titleMaxLines = 2,
    this.subtitleMaxLines = 2,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final String? value;
  final Widget? leading;
  final Widget? trailing;
  final Widget? tag;
  final String? badge;
  final bool dot;
  final ZListTileSize size;
  final bool isLink;
  final bool loading;
  final bool disabled;
  final bool selected;
  final bool showDivider;
  final int titleMaxLines;
  final int subtitleMaxLines;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.listTile;
    final minHeight = size == ZListTileSize.lg ? t.minHeightLarge : t.minHeight;
    final isInteractive = onTap != null && !disabled && !loading;

    final bgColor = disabled ? t.disabledBg : (selected ? t.selectedBg : t.bg);
    final titleColor = disabled
        ? t.disabledText
        : (selected ? t.selectedTitleColor : t.titleColor);
    final subtitleColor = disabled ? t.disabledText : t.subtitleColor;
    final valueColor = disabled ? t.disabledText : t.valueColor;
    final iconColor = disabled ? t.disabledText : t.iconColor;
    final arrowColor = disabled ? t.disabledText : t.arrowColor;

    final body = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: t.paddingH,
        vertical: t.paddingV,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (leading != null) ...[
            IconTheme(
              data: IconThemeData(size: t.iconSize, color: iconColor),
              child: leading!,
            ),
            SizedBox(width: t.gap),
          ],
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        maxLines: titleMaxLines,
                        overflow: TextOverflow.ellipsis,
                        textHeightBehavior:
                            ZTextStyles.defaultTextHeightBehavior,
                        style: (size == ZListTileSize.lg
                                ? ZTextStyles.section
                                : ZTextStyles.body)
                            .copyWith(
                          color: titleColor,
                          fontWeight:
                              selected ? FontWeight.w600 : FontWeight.w500,
                        ),
                      ),
                    ),
                    if (tag != null) ...[
                      const SizedBox(width: ZSpacing.s2),
                      tag!,
                    ],
                  ],
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  SizedBox(height: t.subtitleGap),
                  Text(
                    subtitle!,
                    maxLines: subtitleMaxLines,
                    overflow: TextOverflow.ellipsis,
                    textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                    style: ZTextStyles.caption.copyWith(color: subtitleColor),
                  ),
                ],
              ],
            ),
          ),
          if (value != null && value!.isNotEmpty) ...[
            SizedBox(width: t.gap),
            Flexible(
              child: Text(
                value!,
                maxLines: 1,
                textAlign: TextAlign.end,
                overflow: TextOverflow.ellipsis,
                textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                style: ZTextStyles.body.copyWith(color: valueColor),
              ),
            ),
          ],
          if (dot && (badge == null || badge!.isEmpty)) ...[
            const SizedBox(width: ZSpacing.s2),
            DecoratedBox(
              decoration: BoxDecoration(
                color: t.badgeBg,
                shape: BoxShape.circle,
              ),
              child: const SizedBox(width: 8, height: 8),
            ),
          ] else if (badge != null && badge!.isNotEmpty) ...[
            const SizedBox(width: ZSpacing.s2),
            DecoratedBox(
              decoration: BoxDecoration(
                color: t.badgeBg,
                borderRadius: BorderRadius.circular(ZRadius.pill),
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: t.badgeMinSize,
                  minHeight: t.badgeMinSize,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: ZSpacing.s1),
                  child: Center(
                    child: Text(
                      badge!,
                      textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                      style: ZTextStyles.tag.copyWith(
                        color: t.badgeText,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
          if (loading) ...[
            const SizedBox(width: ZSpacing.s2),
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: t.loadingIndicatorColor,
              ),
            ),
          ] else if (trailing != null) ...[
            const SizedBox(width: ZSpacing.s2),
            trailing!,
          ],
          if (isLink) ...[
            const SizedBox(width: ZSpacing.s1),
            Icon(
              Icons.chevron_right_rounded,
              size: t.arrowSize,
              color: arrowColor,
            ),
          ],
        ],
      ),
    );

    final tile = isInteractive
        ? ZPressable(
            onTap: onTap,
            normalColor: bgColor,
            pressedColor: t.pressedBg,
            minHeight: minHeight,
            child: body,
          )
        : Semantics(
            enabled: !disabled,
            selected: selected,
            child: DecoratedBox(
              decoration: BoxDecoration(color: bgColor),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: minHeight),
                child: body,
              ),
            ),
          );

    if (!showDivider) return tile;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        tile,
        ColoredBox(
          color: t.bg,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: t.dividerIndent),
            child: SizedBox(
              height: t.dividerHeight,
              child: ColoredBox(color: t.dividerColor),
            ),
          ),
        ),
      ],
    );
  }
}
