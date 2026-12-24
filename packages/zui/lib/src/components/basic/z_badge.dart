import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

/// 徽标色调。
enum ZBadgeTone { danger, primary, warning, success, neutral }

/// 跨端通用徽标 / 红点组件（可独立使用或包裹图标/文字右上角叠加）。
/// 仅引用组件层 tokens（`context.zTokens.badge`）。
class ZBadge extends StatelessWidget {
  const ZBadge({
    super.key,
    this.count,
    this.content,
    this.dot = false,
    this.max = 99,
    this.showZero = false,
    this.visible = true,
    this.tone = ZBadgeTone.danger,
    this.offset = Offset.zero,
    this.child,
    this.semanticLabel,
  });

  /// 红点快捷构造。
  const ZBadge.dot({
    super.key,
    this.visible = true,
    this.tone = ZBadgeTone.danger,
    this.offset = Offset.zero,
    this.child,
    this.semanticLabel,
  })  : count = null,
        content = null,
        dot = true,
        max = 99,
        showZero = false;

  final int? count;
  final String? content;
  final bool dot;
  final int max;
  final bool showZero;
  final bool visible;
  final ZBadgeTone tone;
  final Offset offset;
  final Widget? child;
  final String? semanticLabel;

  (Color, Color) _colors(ZBadgeTokens t) {
    return switch (tone) {
      ZBadgeTone.danger => (t.dangerBg, t.dangerText),
      ZBadgeTone.primary => (t.primaryBg, t.primaryText),
      ZBadgeTone.warning => (t.warningBg, t.warningText),
      ZBadgeTone.success => (t.successBg, t.successText),
      ZBadgeTone.neutral => (t.neutralBg, t.neutralText),
    };
  }

  String? _resolveText() {
    if (dot) return null;
    if (content != null && content!.isNotEmpty) return content;
    if (count == null) return null;
    if (count == 0 && !showZero) return null;
    if (count! < 0) return null;
    return count! > max ? '$max+' : '$count';
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.badge;
    final text = _resolveText();
    final shouldShow = visible && (dot || text != null);

    if (!shouldShow) {
      return child ?? const SizedBox.shrink();
    }

    final (bg, fg) = _colors(t);
    final Widget badgeWidget = dot
        ? Container(
            width: t.dotSize,
            height: t.dotSize,
            decoration: BoxDecoration(
              color: bg,
              shape: BoxShape.circle,
              border: child != null
                  ? Border.all(color: t.borderColor, width: 1)
                  : null,
            ),
          )
        : Container(
            constraints: BoxConstraints(
              minWidth: t.minHeight,
              minHeight: t.minHeight,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 5),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(t.radius),
              border: child != null
                  ? Border.all(color: t.borderColor, width: 1)
                  : null,
            ),
            child: Text(
              text!,
              maxLines: 1,
              softWrap: false,
              textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
              style: ZTextStyles.tag.copyWith(
                color: fg,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          );

    final semanticBadge = Semantics(
      label: semanticLabel ?? (dot ? null : text),
      child: badgeWidget,
    );

    if (child == null) return semanticBadge;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        child!,
        Positioned(
          top: (dot ? -2.0 : -6.0) + offset.dy,
          right: (dot ? -2.0 : -8.0) + offset.dx,
          child: IgnorePointer(child: semanticBadge),
        ),
      ],
    );
  }
}
