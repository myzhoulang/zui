import 'package:flutter/material.dart';

import '../../components/basic/z_base_button.dart';
import '../../components/navigation/z_tabs.dart';
import '../../core/l10n/z_locale_controller.dart';
import '../../core/theme/theme.dart';
import '../../internal/z_pressable.dart';

/// 商旅通用检索卡片（对应 Figma `01_业务稿` 首页/机票/火车/酒店检索卡）。
/// 支持因公/因私切换、行程模式 Tab、政策提醒条、出发/到达大字交换与主搜索按钮。
class ZTravelSearchCard extends StatefulWidget {
  const ZTravelSearchCard({
    super.key,
    required this.origin,
    required this.destination,
    required this.dateLabel,
    this.dateSubtitle,
    this.isBusiness,
    this.onTripTypeChanged,
    this.modes = const [],
    this.activeModeIndex = 0,
    this.onModeChanged,
    this.noticeText,
    this.extraSlot,
    this.searchLabel,
    this.onTapOrigin,
    this.onTapDestination,
    this.onSwap,
    this.onTapDate,
    this.onSearch,
  });

  final String origin;
  final String destination;
  final String dateLabel;
  final String? dateSubtitle;
  final bool? isBusiness;
  final ValueChanged<bool>? onTripTypeChanged;
  final List<String> modes;
  final int activeModeIndex;
  final ValueChanged<int>? onModeChanged;
  final String? noticeText;
  final Widget? extraSlot;
  final String? searchLabel;
  final VoidCallback? onTapOrigin;
  final VoidCallback? onTapDestination;
  final VoidCallback? onSwap;
  final VoidCallback? onTapDate;
  final VoidCallback? onSearch;

  static const Key swapButtonKey = ValueKey<String>('z_travel_swap_btn');
  static const Key searchButtonKey = ValueKey<String>('z_travel_search_btn');

  @override
  State<ZTravelSearchCard> createState() => _ZTravelSearchCardState();
}

class _ZTravelSearchCardState extends State<ZTravelSearchCard> {
  double _turns = 0;

  void _handleSwap() {
    setState(() => _turns += 0.5);
    widget.onSwap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.travelSearchCard;
    final l10n = context.zL10n;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.cardBg,
        borderRadius: BorderRadius.circular(t.radius),
        boxShadow: [
          BoxShadow(
            color: ZTokens.pureDark.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(ZSpacing.s4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.isBusiness != null && widget.onTripTypeChanged != null)
              Padding(
                padding: const EdgeInsets.only(bottom: ZSpacing.s3),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: t.toggleBg,
                      borderRadius: BorderRadius.circular(ZRadius.pill),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(2),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _TripToggleItem(
                            label: l10n.travelBusinessTrip,
                            active: widget.isBusiness!,
                            onTap: () => widget.onTripTypeChanged!(true),
                          ),
                          _TripToggleItem(
                            label: l10n.travelPersonalTrip,
                            active: !widget.isBusiness!,
                            onTap: () => widget.onTripTypeChanged!(false),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            if (widget.modes.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: ZSpacing.s2),
                child: ZTabs(
                  tabs: [for (final m in widget.modes) ZTabPane(title: m)],
                  activeIndex: widget.activeModeIndex,
                  alignment: ZTabsAlignment.spaceBetween,
                  border: true,
                  onChange: widget.onModeChanged,
                ),
              ),
            if (widget.noticeText != null && widget.noticeText!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: ZSpacing.s3),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: t.noticeBg,
                    borderRadius: BorderRadius.circular(ZRadius.sm),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: ZSpacing.s3,
                      vertical: ZSpacing.s2,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 14,
                          color: t.noticeText,
                        ),
                        const SizedBox(width: ZSpacing.s2),
                        Expanded(
                          child: Text(
                            widget.noticeText!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textHeightBehavior:
                                ZTextStyles.defaultTextHeightBehavior,
                            style: ZTextStyles.caption.copyWith(
                              color: t.noticeText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: ZPressable(
                    onTap: widget.onTapOrigin,
                    minHeight: t.minTouchTarget,
                    semanticButton: true,
                    semanticLabel: widget.origin,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        widget.origin,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textHeightBehavior:
                            ZTextStyles.defaultTextHeightBehavior,
                        style: ZTextStyles.pageTitle.copyWith(
                          color: t.endpointText,
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: ZSpacing.s2),
                  child: Semantics(
                    button: true,
                    label: l10n.travelSwapSemantic,
                    child: ZPressable(
                      key: ZTravelSearchCard.swapButtonKey,
                      onTap: widget.onSwap == null ? null : _handleSwap,
                      minWidth: t.minTouchTarget,
                      minHeight: t.minTouchTarget,
                      borderRadius: BorderRadius.circular(ZRadius.pill),
                      semanticButton: false,
                      child: Center(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: t.swapBg,
                            shape: BoxShape.circle,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(ZSpacing.s2),
                            child: AnimatedRotation(
                              turns: _turns,
                              duration: ZMotion.fast,
                              child: Icon(
                                Icons.swap_horiz_rounded,
                                size: 20,
                                color: t.swapIconColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: ZPressable(
                    onTap: widget.onTapDestination,
                    minHeight: t.minTouchTarget,
                    semanticButton: true,
                    semanticLabel: widget.destination,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        widget.destination,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        textHeightBehavior:
                            ZTextStyles.defaultTextHeightBehavior,
                        style: ZTextStyles.pageTitle.copyWith(
                          color: t.endpointText,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Divider(height: ZSpacing.s2, color: t.dividerColor),
            ZPressable(
              onTap: widget.onTapDate,
              minHeight: t.minTouchTarget,
              semanticButton: widget.onTapDate != null,
              semanticLabel: widget.dateLabel,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.dateLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                      style: ZTextStyles.section.copyWith(
                        color: t.endpointText,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  if (widget.dateSubtitle != null &&
                      widget.dateSubtitle!.isNotEmpty) ...[
                    const SizedBox(width: ZSpacing.s2),
                    Text(
                      widget.dateSubtitle!,
                      textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                      style: ZTextStyles.caption.copyWith(
                        color: t.toggleInactiveText,
                      ),
                    ),
                  ],
                  const SizedBox(width: ZSpacing.s1),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: t.toggleInactiveText,
                  ),
                ],
              ),
            ),
            if (widget.extraSlot != null) ...[
              Divider(height: ZSpacing.s2, color: t.dividerColor),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: ZSpacing.s2),
                child: widget.extraSlot!,
              ),
            ],
            const SizedBox(height: ZSpacing.s3),
            ZBaseButton(
              key: ZTravelSearchCard.searchButtonKey,
              label: widget.searchLabel ?? l10n.travelSearchAction,
              size: ZBaseButtonSize.lg,
              block: true,
              onPressed: widget.onSearch,
            ),
          ],
        ),
      ),
    );
  }
}

class _TripToggleItem extends StatelessWidget {
  const _TripToggleItem({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.travelSearchCard;
    return ZPressable(
      onTap: onTap,
      minHeight: 32,
      normalColor: active ? t.toggleActiveBg : Colors.transparent,
      borderRadius: BorderRadius.circular(ZRadius.pill),
      semanticButton: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: ZSpacing.s3),
        child: Center(
          child: Text(
            label,
            maxLines: 1,
            textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
            style: ZTextStyles.caption.copyWith(
              color: active ? t.toggleActiveText : t.toggleInactiveText,
              fontWeight: active ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}
