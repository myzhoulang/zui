import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import '../../internal/z_pressable.dart';
import '../basic/z_badge.dart';

/// [ZSideBar] 单项数据模型。
class ZSideBarItem {
  const ZSideBarItem({
    required this.label,
    this.icon,
    this.badgeCount,
    this.badgeDot = false,
    this.badgeText,
    this.disabled = false,
    this.semanticLabel,
  });

  final String label;
  final Widget? icon;
  final int? badgeCount;
  final bool badgeDot;
  final String? badgeText;
  final bool disabled;
  final String? semanticLabel;
}

/// 垂直分类侧边导航栏（适配商城/差旅筛选/设置分区等左侧菜单）。
class ZSideBar extends StatelessWidget {
  const ZSideBar({
    super.key,
    required this.items,
    required this.activeIndex,
    required this.onChanged,
    this.width = 92.0,
    this.itemMinHeight = 52.0,
    this.scrollController,
    this.itemBuilder,
  }) : assert(items.length > 0, 'ZSideBar requires at least 1 item.');

  final List<ZSideBarItem> items;
  final int activeIndex;
  final ValueChanged<int> onChanged;
  final double width;
  final double itemMinHeight;
  final ScrollController? scrollController;
  final Widget Function(
    BuildContext context,
    int index,
    ZSideBarItem item,
    bool selected,
  )? itemBuilder;

  static Key itemKey(int index) => ValueKey<String>('z_side_bar_item_$index');
  static Key indicatorKey(int index) =>
      ValueKey<String>('z_side_bar_indicator_$index');

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final pressedBg = Color.lerp(t.bgPage, t.textPrimary, 0.05)!;

    return ColoredBox(
      color: t.bgPage,
      child: SizedBox(
        width: width,
        child: ListView.builder(
          controller: scrollController,
          padding: EdgeInsets.zero,
          itemCount: items.length,
          itemBuilder: (itemContext, index) {
            final item = items[index];
            final selected = index == activeIndex;
            final normalBg = selected ? t.surface : t.bgPage;
            final textColor = item.disabled
                ? t.disabledText
                : (selected ? t.textPrimary : t.textSecondary);

            final hasBadge = item.badgeDot ||
                (item.badgeText != null && item.badgeText!.isNotEmpty) ||
                (item.badgeCount != null && item.badgeCount! > 0);

            Widget content;
            if (itemBuilder != null) {
              content = itemBuilder!(itemContext, index, item, selected);
            } else {
              final textWidget = Text(
                item.label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                style: ZTextStyles.body.copyWith(
                  color: textColor,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              );

              final labelWithBadge = hasBadge
                  ? ZBadge(
                      count: item.badgeCount,
                      content: item.badgeText,
                      dot: item.badgeDot,
                      offset: const Offset(4, -2),
                      child: textWidget,
                    )
                  : textWidget;

              content = Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: ZSpacing.s2,
                  vertical: ZSpacing.s3,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (item.icon != null) ...[
                      IconTheme(
                        data: IconThemeData(size: 18, color: textColor),
                        child: item.icon!,
                      ),
                      const SizedBox(height: ZSpacing.s1),
                    ],
                    labelWithBadge,
                  ],
                ),
              );
            }

            return Semantics(
              selected: selected,
              enabled: !item.disabled,
              label: item.semanticLabel ?? item.label,
              child: ZPressable(
                key: ZSideBar.itemKey(index),
                disabled: item.disabled,
                normalColor: normalBg,
                pressedColor: selected ? normalBg : pressedBg,
                minHeight: itemMinHeight,
                excludeSemantics: true,
                onTap: () {
                  if (item.disabled || selected) return;
                  onChanged(index);
                },
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (selected)
                      Positioned(
                        left: 0,
                        child: DecoratedBox(
                          key: ZSideBar.indicatorKey(index),
                          decoration: BoxDecoration(
                            color: t.primary,
                            borderRadius: const BorderRadius.horizontal(
                              right: Radius.circular(ZRadius.pill),
                            ),
                          ),
                          child: const SizedBox(width: 3, height: 20),
                        ),
                      ),
                    Center(child: content),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
