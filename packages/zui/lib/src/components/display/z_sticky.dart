import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

/// 通用吸顶分组头原语（基于 [SliverPersistentHeader]）：直连冻结 [ZTokens]。
class ZStickyHeader extends StatelessWidget {
  const ZStickyHeader({
    super.key,
    required this.child,
    this.height = 32,
    this.pinned = true,
    this.backgroundColor,
    this.showDivider = false,
  }) : assert(height > 0, 'height must be greater than 0');

  final Widget child;
  final double height;
  final bool pinned;
  final Color? backgroundColor;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    return SliverPersistentHeader(
      pinned: pinned,
      delegate: _ZStickyHeaderDelegate(
        height: height,
        backgroundColor: backgroundColor ?? t.bgPage,
        dividerColor: showDivider ? t.border : null,
        child: child,
      ),
    );
  }
}

class _ZStickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  const _ZStickyHeaderDelegate({
    required this.height,
    required this.backgroundColor,
    required this.dividerColor,
    required this.child,
  });

  final double height;
  final Color backgroundColor;
  final Color? dividerColor;
  final Widget child;

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor,
        border: dividerColor == null
            ? null
            : Border(
                bottom: BorderSide(color: dividerColor!, width: 0.5),
              ),
      ),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: child,
      ),
    );
  }

  @override
  bool shouldRebuild(_ZStickyHeaderDelegate oldDelegate) {
    return height != oldDelegate.height ||
        backgroundColor != oldDelegate.backgroundColor ||
        dividerColor != oldDelegate.dividerColor ||
        child != oldDelegate.child;
  }
}
