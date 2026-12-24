import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import '../../internal/z_focus_traversal.dart';
import '../../internal/z_pressable.dart';
import '../basic/z_badge.dart';

/// 底部导航项定义。
class ZTabBarItem {
  const ZTabBarItem({
    required this.label,
    required this.icon,
    this.activeIcon,
    this.badgeCount,
    this.badgeContent,
    this.dot = false,
    this.semanticLabel,
  });

  final String label;
  final IconData icon;
  final IconData? activeIcon;
  final int? badgeCount;
  final String? badgeContent;
  final bool dot;
  final String? semanticLabel;
}

/// 跨端通用底部导航栏（复用 [ZBadge] + 统一按压反馈 + 键盘左右方向键漫游）。
/// 仅引用组件层 tokens（`context.zTokens.tabBar`）。
class ZTabBar extends StatelessWidget {
  const ZTabBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.safeArea = true,
    this.border = true,
    this.showLabels = true,
  }) : assert(items.length >= 2, 'ZTabBar requires at least 2 items');

  final List<ZTabBarItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool safeArea;
  final bool border;
  final bool showLabels;

  static Key itemKey(int index) => ValueKey<String>('z_tab_bar_item_$index');

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.tabBar;
    final bottomPadding = safeArea ? MediaQuery.paddingOf(context).bottom : 0.0;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.bg,
        border: border
            ? Border(top: BorderSide(color: t.borderColor, width: 1))
            : null,
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomPadding),
        child: ZCompositeFocusGroup(
          axis: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: _ZTabBarTile(
                    key: itemKey(i),
                    item: items[i],
                    active: i == currentIndex,
                    showLabel: showLabels,
                    onTap: () => onTap(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ZTabBarTile extends StatelessWidget {
  const _ZTabBarTile({
    super.key,
    required this.item,
    required this.active,
    required this.showLabel,
    required this.onTap,
  });

  final ZTabBarItem item;
  final bool active;
  final bool showLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.tabBar;
    final color = active ? t.activeColor : t.inactiveColor;

    final iconWidget = ZBadge(
      count: item.badgeCount,
      content: item.badgeContent,
      dot: item.dot,
      child: Icon(
        active ? (item.activeIcon ?? item.icon) : item.icon,
        size: t.iconSize,
        color: color,
      ),
    );

    return Semantics(
      button: true,
      selected: active,
      label: item.semanticLabel ?? item.label,
      child: ZPressable(
        onTap: onTap,
        minHeight: t.minHeight,
        pressedOpacity: 0.72,
        semanticButton: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ZSpacing.s1,
            vertical: ZSpacing.s1 + 2,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              iconWidget,
              if (showLabel) ...[
                SizedBox(height: t.itemGap),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                  style: ZTextStyles.tag.copyWith(
                    color: color,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
