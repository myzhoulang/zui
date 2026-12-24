import 'package:flutter/material.dart';

import '../../../l10n/generated/z_localizations.dart';
import '../../core/l10n/z_locale_controller.dart';
import '../../core/theme/theme.dart';
import '../basic/z_base_button.dart';

/// 空状态预设类型。
enum ZEmptyStatePreset { empty, search, network, error }

/// 跨端通用空状态组件（1A 轻盈留白）。
/// 内置 4 种常用场景图标与多语言默认标题，支持自定义插画与主/次操作按钮。
/// 仅引用组件层 tokens（`context.zTokens.emptyState`）。
class ZEmptyState extends StatelessWidget {
  const ZEmptyState({
    super.key,
    this.title,
    this.description,
    this.preset = ZEmptyStatePreset.empty,
    this.illustration,
    this.icon,
    this.actionLabel,
    this.onActionPressed,
    this.actionLoading = false,
    this.secondaryActionLabel,
    this.onSecondaryActionPressed,
    this.compact = false,
  });

  final String? title;
  final String? description;
  final ZEmptyStatePreset preset;
  final Widget? illustration;
  final Widget? icon;
  final String? actionLabel;
  final VoidCallback? onActionPressed;
  final bool actionLoading;
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryActionPressed;
  final bool compact;

  static const Key primaryActionKey =
      ValueKey<String>('z_empty_state_primary_action');
  static const Key secondaryActionKey =
      ValueKey<String>('z_empty_state_secondary_action');

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.emptyState;
    final l10n = context.zL10n;
    final (defaultTitle, defaultIcon, iconBg, iconColor) =
        _resolvePreset(t, l10n);
    final effectiveTitle = title ?? defaultTitle;
    final effectiveActionLabel = actionLabel ??
        ((preset == ZEmptyStatePreset.network ||
                    preset == ZEmptyStatePreset.error) &&
                onActionPressed != null
            ? l10n.emptyRetry
            : null);

    final effectiveIllustration = illustration ??
        DecoratedBox(
          decoration: BoxDecoration(
            color: iconBg,
            shape: BoxShape.circle,
          ),
          child: SizedBox(
            width: compact ? t.iconContainerSize * 0.78 : t.iconContainerSize,
            height: compact ? t.iconContainerSize * 0.78 : t.iconContainerSize,
            child: Center(
              child: IconTheme(
                data: IconThemeData(
                  size: compact ? t.iconSize * 0.78 : t.iconSize,
                  color: iconColor,
                ),
                child: icon ?? Icon(defaultIcon),
              ),
            ),
          ),
        );

    return Center(
      child: ConstrainedBox(
        constraints:
            BoxConstraints(maxWidth: t.maxContentWidth + t.paddingH * 2),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: t.paddingH,
            vertical: compact ? ZSpacing.s4 : t.paddingV,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              effectiveIllustration,
              SizedBox(height: compact ? ZSpacing.s3 : t.titleGap),
              Text(
                effectiveTitle,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                style:
                    (compact ? ZTextStyles.body : ZTextStyles.section).copyWith(
                  color: t.titleColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (description != null && description!.isNotEmpty) ...[
                SizedBox(height: t.descriptionGap),
                Text(
                  description!,
                  textAlign: TextAlign.center,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                  style: ZTextStyles.body.copyWith(color: t.descriptionColor),
                ),
              ],
              if ((effectiveActionLabel != null &&
                      effectiveActionLabel.isNotEmpty) ||
                  (secondaryActionLabel != null &&
                      secondaryActionLabel!.isNotEmpty)) ...[
                SizedBox(height: compact ? ZSpacing.s3 : t.actionGap),
                Wrap(
                  spacing: ZSpacing.s2,
                  runSpacing: ZSpacing.s2,
                  alignment: WrapAlignment.center,
                  children: [
                    if (secondaryActionLabel != null &&
                        secondaryActionLabel!.isNotEmpty)
                      ConstrainedBox(
                        key: secondaryActionKey,
                        constraints: const BoxConstraints(minHeight: 44),
                        child: Center(
                          widthFactor: 1,
                          child: ZBaseButton(
                            label: secondaryActionLabel,
                            type: ZBaseButtonType.secondary,
                            size: compact
                                ? ZBaseButtonSize.sm
                                : ZBaseButtonSize.lg,
                            shape: ZBaseButtonShape.round,
                            onPressed: onSecondaryActionPressed,
                          ),
                        ),
                      ),
                    if (effectiveActionLabel != null &&
                        effectiveActionLabel.isNotEmpty)
                      ConstrainedBox(
                        key: primaryActionKey,
                        constraints: const BoxConstraints(minHeight: 44),
                        child: Center(
                          widthFactor: 1,
                          child: ZBaseButton(
                            label: effectiveActionLabel,
                            type: ZBaseButtonType.primary,
                            size: compact
                                ? ZBaseButtonSize.sm
                                : ZBaseButtonSize.lg,
                            shape: ZBaseButtonShape.round,
                            loading: actionLoading,
                            onPressed: onActionPressed,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  (String title, IconData icon, Color bg, Color fg) _resolvePreset(
    ZEmptyStateTokens t,
    ZLocalizations l10n,
  ) {
    return switch (preset) {
      ZEmptyStatePreset.empty => (
          l10n.emptyDefaultTitle,
          Icons.inbox_outlined,
          t.iconBg,
          t.iconColor,
        ),
      ZEmptyStatePreset.search => (
          l10n.emptySearchTitle,
          Icons.search_off_rounded,
          t.primaryIconBg,
          t.primaryIconColor,
        ),
      ZEmptyStatePreset.network => (
          l10n.emptyNetworkTitle,
          Icons.wifi_off_rounded,
          t.dangerIconBg,
          t.dangerIconColor,
        ),
      ZEmptyStatePreset.error => (
          l10n.apiLoadError,
          Icons.error_outline_rounded,
          t.dangerIconBg,
          t.dangerIconColor,
        ),
    };
  }
}
