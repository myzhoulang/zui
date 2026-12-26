import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import '../../internal/z_pressable.dart';

/// 宫格单项配置。
class ZGridItem {
  const ZGridItem({
    required this.label,
    this.icon,
    this.iconWidget,
    this.badge,
    this.disabled = false,
    this.onTap,
    this.semanticLabel,
  });

  final String label;
  final IconData? icon;
  final Widget? iconWidget;
  final Widget? badge;
  final bool disabled;
  final VoidCallback? onTap;
  final String? semanticLabel;
}

/// 通用宫格原语：直连冻结 [ZTokens]，支持均分列、细线边框、卡片间距与正方形单元。
class ZGrid extends StatelessWidget {
  const ZGrid({
    super.key,
    required this.items,
    this.columnCount = 4,
    this.border = true,
    this.square = false,
    this.gutter = 0,
    this.padding,
    this.iconSize = 24,
    this.radius,
  }) : assert(columnCount >= 1, 'columnCount must be at least 1');

  final List<ZGridItem> items;
  final int columnCount;
  final bool border;
  final bool square;
  final double gutter;
  final EdgeInsetsGeometry? padding;
  final double iconSize;
  final double? radius;

  Color _readablePrimary(ZTokens t) {
    final isDark = t.brightness == Brightness.dark;
    final lum = t.primary.computeLuminance();
    if (!isDark && lum > 0.45) {
      return Color.lerp(t.primary, t.textPrimary, 0.55)!;
    }
    if (isDark && lum < 0.12) {
      return Color.lerp(t.primary, t.textPrimary, 0.55)!;
    }
    return t.primary;
  }

  Widget _buildCell(
    BuildContext context,
    ZGridItem item, {
    required bool showRightBorder,
    required bool showBottomBorder,
    required ZTokens t,
    required Color iconColor,
  }) {
    final hasCardGutter = gutter > 0;
    final effectiveRadius =
        BorderRadius.circular(radius ?? (hasCardGutter ? ZRadius.md : 0));
    final cellPadding = padding ??
        const EdgeInsets.symmetric(
          horizontal: ZSpacing.s2,
          vertical: ZSpacing.s3,
        );
    final fgColor = item.disabled ? t.disabledText : t.textPrimary;
    final effectiveIconColor = item.disabled ? t.disabledText : iconColor;

    final iconNode = item.iconWidget ??
        (item.icon != null
            ? Icon(item.icon, size: iconSize, color: effectiveIconColor)
            : null);

    Widget content = Padding(
      padding: cellPadding,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (iconNode != null) ...[
            if (item.badge != null)
              Stack(
                clipBehavior: Clip.none,
                children: [
                  iconNode,
                  Positioned(
                    right: -8,
                    top: -6,
                    child: item.badge!,
                  ),
                ],
              )
            else
              iconNode,
            const SizedBox(height: ZSpacing.s2),
          ],
          Text(
            item.label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
            style: ZTextStyles.caption.copyWith(color: fgColor),
          ),
        ],
      ),
    );

    if (square) {
      content = AspectRatio(aspectRatio: 1, child: Center(child: content));
    }

    final borderSide = BorderSide(color: t.border, width: 0.5);
    final cellBorder = !border
        ? null
        : (hasCardGutter
            ? Border.all(color: t.border, width: 0.5)
            : Border(
                right: showRightBorder ? borderSide : BorderSide.none,
                bottom: showBottomBorder ? borderSide : BorderSide.none,
              ));

    final bg = item.disabled ? t.disabledBg : t.surface;
    final pressedBg = Color.lerp(bg, t.textPrimary, 0.04)!;

    Widget box;
    if (item.onTap == null) {
      box = DecoratedBox(
        decoration: BoxDecoration(
          color: bg,
          border: cellBorder,
          borderRadius: hasCardGutter ? effectiveRadius : null,
        ),
        child: content,
      );
    } else {
      box = DecoratedBox(
        decoration: BoxDecoration(
          border: cellBorder,
          borderRadius: hasCardGutter ? effectiveRadius : null,
        ),
        child: ClipRRect(
          borderRadius: hasCardGutter ? effectiveRadius : BorderRadius.zero,
          child: Semantics(
            button: true,
            enabled: !item.disabled,
            label: item.semanticLabel ?? item.label,
            child: ZPressable(
              disabled: item.disabled,
              normalColor: bg,
              pressedColor: pressedBg,
              semanticButton: false,
              onTap: item.disabled ? null : item.onTap,
              child: content,
            ),
          ),
        ),
      );
    }

    return box;
  }

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    final t = context.zTokens;
    final iconColor = _readablePrimary(t);
    final rowCount = (items.length + columnCount - 1) ~/ columnCount;
    final hasCardGutter = gutter > 0;

    final rows = <Widget>[];
    for (var r = 0; r < rowCount; r++) {
      final start = r * columnCount;
      final rowChildren = <Widget>[];
      for (var c = 0; c < columnCount; c++) {
        final idx = start + c;
        if (c > 0 && hasCardGutter) {
          rowChildren.add(SizedBox(width: gutter));
        }
        if (idx < items.length) {
          rowChildren.add(
            Expanded(
              child: _buildCell(
                context,
                items[idx],
                showRightBorder: c < columnCount - 1,
                showBottomBorder: r < rowCount - 1,
                t: t,
                iconColor: iconColor,
              ),
            ),
          );
        } else {
          rowChildren.add(const Expanded(child: SizedBox.shrink()));
        }
      }
      if (r > 0 && hasCardGutter) {
        rows.add(SizedBox(height: gutter));
      }
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: rowChildren,
          ),
        ),
      );
    }

    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );

    if (hasCardGutter || !border) {
      return column;
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface,
        border: Border.all(color: t.border, width: 0.5),
        borderRadius: BorderRadius.circular(radius ?? ZRadius.md),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius ?? ZRadius.md),
        child: column,
      ),
    );
  }
}
