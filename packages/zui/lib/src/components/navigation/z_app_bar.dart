import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/l10n/z_locale_controller.dart';
import '../../core/theme/theme.dart';
import '../../internal/z_pressable.dart';

/// 顶部导航栏背景变体。
enum ZAppBarVariant { surface, primary, gradient, transparent }

/// 顶部导航栏标题对齐方式。
enum ZAppBarTitleAlignment { center, start }

/// 顶部导航栏右侧操作项：统一 44×44 最小触控热区与 2B 三端一致按压反馈，
/// 支持红点与角标徽章。
class ZAppBarAction extends StatelessWidget {
  const ZAppBarAction({
    super.key,
    this.icon,
    this.label,
    required this.onTap,
    this.disabled = false,
    this.dot = false,
    this.badge,
    this.semanticLabel,
    this.foregroundColor,
  }) : assert(
          icon != null || label != null,
          'ZAppBarAction requires either icon or label.',
        );

  final Widget? icon;
  final String? label;
  final VoidCallback? onTap;
  final bool disabled;
  final bool dot;
  final String? badge;
  final String? semanticLabel;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.appBar;
    final inheritedFg =
        IconTheme.of(context).color ?? DefaultTextStyle.of(context).style.color;
    final baseFg = foregroundColor ?? inheritedFg ?? t.foreground;
    final effectiveFg = disabled ? baseFg.withValues(alpha: 0.45) : baseFg;

    Widget content;
    if (icon != null && label != null) {
      content = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconTheme(
            data: IconThemeData(size: t.iconSize, color: effectiveFg),
            child: icon!,
          ),
          const SizedBox(width: ZSpacing.s1),
          Text(
            label!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
            style: ZTextStyles.body.copyWith(color: effectiveFg),
          ),
        ],
      );
    } else if (icon != null) {
      content = IconTheme(
        data: IconThemeData(size: t.iconSize, color: effectiveFg),
        child: icon!,
      );
    } else {
      content = Text(
        label!,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
        style: ZTextStyles.body.copyWith(color: effectiveFg),
      );
    }

    if (dot || (badge != null && badge!.isNotEmpty)) {
      content = Stack(
        clipBehavior: Clip.none,
        children: [
          content,
          Positioned(
            right: -4,
            top: -4,
            child: dot && (badge == null || badge!.isEmpty)
                ? DecoratedBox(
                    decoration: BoxDecoration(
                      color: t.badgeBg,
                      shape: BoxShape.circle,
                    ),
                    child: const SizedBox(width: 8, height: 8),
                  )
                : DecoratedBox(
                    decoration: BoxDecoration(
                      color: t.badgeBg,
                      borderRadius: BorderRadius.circular(ZRadius.pill),
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: ZSpacing.s1,
                        ),
                        child: Center(
                          child: Text(
                            badge!,
                            textHeightBehavior:
                                ZTextStyles.defaultTextHeightBehavior,
                            style: ZTextStyles.tag.copyWith(
                              color: t.badgeText,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      );
    }

    return ZPressable(
      onTap: onTap,
      disabled: disabled,
      minWidth: t.minTouchTarget,
      minHeight: t.minTouchTarget,
      pressedOpacity: 0.72,
      borderRadius: BorderRadius.circular(ZRadius.md),
      semanticLabel: semanticLabel ?? label,
      excludeSemantics: label == null && semanticLabel != null,
      child: Center(
        widthFactor: 1,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal:
                icon != null && label == null ? ZSpacing.s1 : ZSpacing.s2,
          ),
          child: content,
        ),
      ),
    );
  }
}

/// 跨端通用顶部导航栏（1A 轻盈密度 + 2B 三端统一按压反馈）。
/// 仅引用组件层 tokens（`context.zTokens.appBar`），自动匹配状态栏亮暗图标风格，
/// 并在 `primary` / `gradient` 变体下通过 `ZTokens.contrastOn` 保证前景对比度。
class ZAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ZAppBar({
    super.key,
    this.title,
    this.subtitle,
    this.titleWidget,
    this.leading,
    this.actions,
    this.bottom,
    this.variant = ZAppBarVariant.surface,
    this.titleAlignment = ZAppBarTitleAlignment.center,
    this.showBack = true,
    this.onBack,
    this.backSemanticLabel,
    this.showDivider = true,
    this.safeAreaTop = true,
    this.toolbarHeight,
  });

  final String? title;
  final String? subtitle;
  final Widget? titleWidget;
  final Widget? leading;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;
  final ZAppBarVariant variant;
  final ZAppBarTitleAlignment titleAlignment;
  final bool showBack;
  final VoidCallback? onBack;
  final String? backSemanticLabel;
  final bool showDivider;
  final bool safeAreaTop;
  final double? toolbarHeight;

  static const Key backButtonKey = ValueKey<String>('z_app_bar_back_button');

  double get _effectiveToolbarHeight =>
      toolbarHeight ?? (subtitle != null ? 60 : 48);

  @override
  Size get preferredSize => Size.fromHeight(
        _effectiveToolbarHeight + (bottom?.preferredSize.height ?? 0),
      );

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.appBar;
    final l10n = context.zL10n;
    final topPadding = safeAreaTop ? MediaQuery.paddingOf(context).top : 0.0;

    final resolved = _resolveAppearance(t);
    final isLightForeground = resolved.foreground.computeLuminance() > 0.45;
    final overlayStyle = isLightForeground
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;

    final canAutoPop = ModalRoute.of(context)?.canPop ?? false;
    final showDefaultBack =
        leading == null && showBack && (onBack != null || canAutoPop);

    final effectiveLeading = leading ??
        (showDefaultBack
            ? ZPressable(
                key: backButtonKey,
                onTap: onBack ?? () => Navigator.of(context).maybePop(),
                minWidth: t.minTouchTarget,
                minHeight: t.minTouchTarget,
                pressedColor: resolved.pressedBg,
                pressedOpacity: 0.72,
                borderRadius: BorderRadius.circular(ZRadius.md),
                semanticLabel: backSemanticLabel ?? l10n.actionBack,
                excludeSemantics: true,
                child: Center(
                  widthFactor: 1,
                  child: Icon(
                    Icons.arrow_back_ios_new,
                    size: t.iconSize - 2,
                    color: resolved.foreground,
                  ),
                ),
              )
            : null);

    final middle = titleWidget ?? _buildDefaultTitle(resolved);

    final trailing = (actions == null || actions!.isEmpty)
        ? null
        : IconTheme(
            data: IconThemeData(size: t.iconSize, color: resolved.foreground),
            child: DefaultTextStyle.merge(
              style: ZTextStyles.body.copyWith(color: resolved.foreground),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: actions!,
              ),
            ),
          );

    final shouldShowDivider = showDivider && variant == ZAppBarVariant.surface;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: resolved.bgColor,
          gradient: resolved.gradient,
          border: shouldShowDivider
              ? Border(
                  bottom: BorderSide(
                    color: t.borderColor,
                    width: t.dividerHeight,
                  ),
                )
              : null,
        ),
        child: Padding(
          padding: EdgeInsets.only(top: topPadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: _effectiveToolbarHeight,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: t.paddingH),
                  child: IconTheme(
                    data: IconThemeData(
                      size: t.iconSize,
                      color: resolved.foreground,
                    ),
                    child: NavigationToolbar(
                      leading: effectiveLeading,
                      middle: middle,
                      trailing: trailing,
                      centerMiddle:
                          titleAlignment == ZAppBarTitleAlignment.center,
                      middleSpacing: ZSpacing.s2,
                    ),
                  ),
                ),
              ),
              if (bottom != null) bottom!,
            ],
          ),
        ),
      ),
    );
  }

  Widget? _buildDefaultTitle(_ZAppBarAppearance resolved) {
    if (title == null && subtitle == null) return null;
    final align = titleAlignment == ZAppBarTitleAlignment.center
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.start;
    final textAlign = titleAlignment == ZAppBarTitleAlignment.center
        ? TextAlign.center
        : TextAlign.start;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: align,
      children: [
        if (title != null)
          Text(
            title!,
            maxLines: 1,
            textAlign: textAlign,
            overflow: TextOverflow.ellipsis,
            textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
            style: ZTextStyles.section.copyWith(color: resolved.foreground),
          ),
        if (subtitle != null && subtitle!.isNotEmpty)
          Text(
            subtitle!,
            maxLines: 1,
            textAlign: textAlign,
            overflow: TextOverflow.ellipsis,
            textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
            style: ZTextStyles.caption.copyWith(color: resolved.subtitleColor),
          ),
      ],
    );
  }

  _ZAppBarAppearance _resolveAppearance(ZAppBarTokens t) {
    return switch (variant) {
      ZAppBarVariant.surface => _ZAppBarAppearance(
          bgColor: t.bg,
          foreground: t.foreground,
          subtitleColor: t.subtitleColor,
          pressedBg: t.pressedBg,
        ),
      ZAppBarVariant.primary => _ZAppBarAppearance(
          bgColor: t.primaryBg,
          foreground: t.primaryForeground,
          subtitleColor: t.primarySubtitleColor,
          pressedBg: t.primaryPressedBg,
        ),
      ZAppBarVariant.gradient => _ZAppBarAppearance(
          gradient: t.primaryGradient,
          foreground: t.primaryForeground,
          subtitleColor: t.primarySubtitleColor,
          pressedBg: t.primaryPressedBg,
        ),
      ZAppBarVariant.transparent => _ZAppBarAppearance(
          bgColor: Colors.transparent,
          foreground: t.transparentForeground,
          subtitleColor: t.subtitleColor,
          pressedBg: t.pressedBg,
        ),
    };
  }
}

class _ZAppBarAppearance {
  const _ZAppBarAppearance({
    this.bgColor,
    this.gradient,
    required this.foreground,
    required this.subtitleColor,
    required this.pressedBg,
  });

  final Color? bgColor;
  final LinearGradient? gradient;
  final Color foreground;
  final Color subtitleColor;
  final Color pressedBg;
}
