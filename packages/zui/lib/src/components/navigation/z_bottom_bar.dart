import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import '../../internal/z_pressable.dart';
import '../basic/z_base_button.dart';

/// 底部操作栏左侧快捷图标按钮定义（对齐 Vant ActionBarIcon）。
class ZBottomBarIconAction {
  const ZBottomBarIconAction({
    required this.icon,
    required this.label,
    this.onTap,
    this.badge,
    this.dot = false,
    this.active = false,
    this.disabled = false,
    this.semanticLabel,
  });

  final Widget icon;
  final String label;
  final VoidCallback? onTap;
  final String? badge;
  final bool dot;
  final bool active;
  final bool disabled;
  final String? semanticLabel;
}

/// 跨端通用底部操作栏（1A 轻盈密度 + 2B 三端统一按压反馈）。
/// 支持图标操作组、价格明细汇总、双主次操作按钮及顶部提示条；
/// 智能单一来源底部 inset：键盘收起时适配安全区，键盘弹出时不叠加额外留白。
/// 仅引用组件层 tokens（`context.zTokens.bottomBar`）。
class ZBottomBar extends StatelessWidget {
  const ZBottomBar({
    super.key,
    this.iconActions = const [],
    this.leading,
    this.price,
    this.pricePrefix = '¥',
    this.priceLabel,
    this.priceSuffix,
    this.onPriceTap,
    this.primaryLabel,
    this.onPrimaryPressed,
    this.primaryLoading = false,
    this.primaryDisabled = false,
    this.secondaryLabel,
    this.onSecondaryPressed,
    this.secondaryLoading = false,
    this.secondaryDisabled = false,
    this.trailing,
    this.tip,
    this.tipText,
    this.showDivider = true,
    this.elevated = false,
    this.useSafeArea = true,
  });

  final List<ZBottomBarIconAction> iconActions;
  final Widget? leading;
  final String? price;
  final String pricePrefix;
  final String? priceLabel;
  final String? priceSuffix;
  final VoidCallback? onPriceTap;
  final String? primaryLabel;
  final VoidCallback? onPrimaryPressed;
  final bool primaryLoading;
  final bool primaryDisabled;
  final String? secondaryLabel;
  final VoidCallback? onSecondaryPressed;
  final bool secondaryLoading;
  final bool secondaryDisabled;
  final Widget? trailing;
  final Widget? tip;
  final String? tipText;
  final bool showDivider;
  final bool elevated;
  final bool useSafeArea;

  static const Key primaryButtonKey =
      ValueKey<String>('z_bottom_bar_primary_button');
  static const Key secondaryButtonKey =
      ValueKey<String>('z_bottom_bar_secondary_button');
  static const Key priceAreaKey = ValueKey<String>('z_bottom_bar_price_area');

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.bottomBar;

    final hasLeft = iconActions.isNotEmpty || leading != null || price != null;
    final hasSecondary = secondaryLabel != null && secondaryLabel!.isNotEmpty;
    final hasPrimary = primaryLabel != null && primaryLabel!.isNotEmpty;

    final effectiveTip = tip ??
        ((tipText != null && tipText!.isNotEmpty)
            ? ColoredBox(
                color: t.tipBg,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: t.paddingH,
                    vertical: ZSpacing.s1,
                  ),
                  child: Text(
                    tipText!,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                    style: ZTextStyles.caption.copyWith(color: t.tipText),
                  ),
                ),
              )
            : null);

    Widget barBody;
    if (!hasLeft && trailing == null && (hasPrimary || hasSecondary)) {
      barBody = Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (hasSecondary)
            Expanded(
              child: ZBaseButton(
                key: secondaryButtonKey,
                label: secondaryLabel,
                type: ZBaseButtonType.secondary,
                size: ZBaseButtonSize.lg,
                shape: ZBaseButtonShape.round,
                block: true,
                loading: secondaryLoading,
                disabled: secondaryDisabled,
                onPressed: onSecondaryPressed,
              ),
            ),
          if (hasSecondary && hasPrimary) SizedBox(width: t.actionGap),
          if (hasPrimary)
            Expanded(
              child: ZBaseButton(
                key: primaryButtonKey,
                label: primaryLabel,
                type: ZBaseButtonType.primary,
                size: ZBaseButtonSize.lg,
                shape: ZBaseButtonShape.round,
                block: true,
                loading: primaryLoading,
                disabled: primaryDisabled,
                onPressed: onPrimaryPressed,
              ),
            ),
        ],
      );
    } else {
      barBody = Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (hasLeft)
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  for (var i = 0; i < iconActions.length; i++) ...[
                    _ZBottomBarIconTile(action: iconActions[i]),
                    if (i < iconActions.length - 1)
                      const SizedBox(width: ZSpacing.s1),
                  ],
                  if (iconActions.isNotEmpty &&
                      (leading != null || price != null))
                    SizedBox(width: t.actionGap),
                  if (leading != null) Flexible(child: leading!),
                  if (leading == null && price != null)
                    Flexible(child: _buildPriceSummary(t)),
                ],
              ),
            ),
          if (hasLeft && (trailing != null || hasSecondary || hasPrimary))
            SizedBox(width: t.sectionGap),
          if (trailing != null)
            trailing!
          else if (hasSecondary || hasPrimary)
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (hasSecondary)
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: Center(
                      widthFactor: 1,
                      child: ZBaseButton(
                        key: secondaryButtonKey,
                        label: secondaryLabel,
                        type: ZBaseButtonType.secondary,
                        size: ZBaseButtonSize.md,
                        shape: ZBaseButtonShape.round,
                        loading: secondaryLoading,
                        disabled: secondaryDisabled,
                        onPressed: onSecondaryPressed,
                      ),
                    ),
                  ),
                if (hasSecondary && hasPrimary) SizedBox(width: t.actionGap),
                if (hasPrimary)
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: Center(
                      widthFactor: 1,
                      child: ZBaseButton(
                        key: primaryButtonKey,
                        label: primaryLabel,
                        type: ZBaseButtonType.primary,
                        size: ZBaseButtonSize.md,
                        shape: ZBaseButtonShape.round,
                        loading: primaryLoading,
                        disabled: primaryDisabled,
                        onPressed: onPrimaryPressed,
                      ),
                    ),
                  ),
              ],
            ),
        ],
      );
    }

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (effectiveTip != null) effectiveTip,
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: t.minHeight),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: t.paddingH,
              vertical: t.paddingV,
            ),
            child: barBody,
          ),
        ),
      ],
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.bg,
        border: showDivider
            ? Border(
                top: BorderSide(
                  color: t.borderColor,
                  width: t.borderWidth,
                ),
              )
            : null,
        boxShadow: elevated
            ? [
                BoxShadow(
                  color: t.shadowColor,
                  blurRadius: 12,
                  offset: const Offset(0, -2),
                ),
              ]
            : null,
      ),
      child: useSafeArea ? _ZBottomBarSafeAreaPadding(child: content) : content,
    );
  }

  Widget _buildPriceSummary(ZBottomBarTokens t) {
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            if (priceLabel != null && priceLabel!.isNotEmpty) ...[
              Flexible(
                child: Text(
                  priceLabel!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                  style: ZTextStyles.caption.copyWith(
                    color: t.priceLabelColor,
                  ),
                ),
              ),
              const SizedBox(width: ZSpacing.s1),
            ],
            if (pricePrefix.isNotEmpty)
              Text(
                pricePrefix,
                textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                style: ZTextStyles.caption.copyWith(
                  color: t.priceColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            Flexible(
              child: Text(
                price!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                style: ZTextStyles.pageTitle.copyWith(
                  color: t.priceColor,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            if (onPriceTap != null)
              Padding(
                padding: const EdgeInsets.only(left: ZSpacing.s1 / 2),
                child: Icon(
                  Icons.keyboard_arrow_up,
                  size: 16,
                  color: t.subTextColor,
                ),
              ),
          ],
        ),
        if (priceSuffix != null && priceSuffix!.isNotEmpty)
          Text(
            priceSuffix!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
            style: ZTextStyles.caption.copyWith(color: t.subTextColor),
          ),
      ],
    );

    if (onPriceTap == null) {
      return KeyedSubtree(key: priceAreaKey, child: content);
    }

    return ZPressable(
      key: priceAreaKey,
      onTap: onPriceTap,
      minHeight: t.minTouchTarget,
      pressedColor: t.pressedBg,
      pressedOpacity: 0.72,
      borderRadius: BorderRadius.circular(ZRadius.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: ZSpacing.s1),
        child: content,
      ),
    );
  }
}

class _ZBottomBarIconTile extends StatelessWidget {
  const _ZBottomBarIconTile({required this.action});

  final ZBottomBarIconAction action;

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.bottomBar;
    final fgColor = action.disabled
        ? t.disabledText
        : (action.active ? t.iconActiveColor : t.iconColor);

    Widget iconWidget = IconTheme(
      data: IconThemeData(size: t.iconSize, color: fgColor),
      child: action.icon,
    );

    if (action.dot || (action.badge != null && action.badge!.isNotEmpty)) {
      iconWidget = Stack(
        clipBehavior: Clip.none,
        children: [
          iconWidget,
          Positioned(
            right: -6,
            top: -4,
            child: action.dot && (action.badge == null || action.badge!.isEmpty)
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
                      constraints: BoxConstraints(
                        minWidth: t.badgeMinSize,
                        minHeight: t.badgeMinSize,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: ZSpacing.s1,
                        ),
                        child: Center(
                          child: Text(
                            action.badge!,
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
      onTap: action.onTap,
      disabled: action.disabled,
      minWidth: t.minTouchTarget,
      minHeight: t.minTouchTarget,
      pressedColor: t.pressedBg,
      pressedOpacity: 0.72,
      borderRadius: BorderRadius.circular(ZRadius.md),
      semanticLabel: action.semanticLabel ?? action.label,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: ZSpacing.s1,
          vertical: ZSpacing.s1 / 2,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            iconWidget,
            const SizedBox(height: ZSpacing.s1 / 2),
            Text(
              action.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
              style: ZTextStyles.tag.copyWith(color: fgColor),
            ),
          ],
        ),
      ),
    );
  }
}

class _ZBottomBarSafeAreaPadding extends StatelessWidget {
  const _ZBottomBarSafeAreaPadding({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final hasKeyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    final bottomInset =
        hasKeyboard ? 0.0 : MediaQuery.viewPaddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: child,
    );
  }
}
