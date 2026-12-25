import 'package:flutter/material.dart';

import '../../components/basic/z_tag.dart';
import '../../core/l10n/z_locale_controller.dart';
import '../../core/theme/theme.dart';
import '../../internal/z_pressable.dart';

/// 商旅行程卡片（适用于机票/高铁列表与订单列表）。
/// 统一等宽数字时间与价格、时长/中转连线、合规标签与底部操作槽位。
class ZJourneyCard extends StatelessWidget {
  const ZJourneyCard({
    super.key,
    required this.departureTime,
    required this.departureStation,
    required this.arrivalTime,
    required this.arrivalStation,
    required this.durationText,
    required this.carrierText,
    this.dayOffsetText,
    this.transferText,
    this.priceText,
    this.priceSuffix,
    this.headerLabel,
    this.statusTag,
    this.tags = const [],
    this.footerActions = const [],
    this.onTap,
  });

  final String departureTime;
  final String departureStation;
  final String arrivalTime;
  final String arrivalStation;
  final String durationText;
  final String carrierText;
  final String? dayOffsetText;
  final String? transferText;
  final String? priceText;
  final String? priceSuffix;
  final String? headerLabel;
  final Widget? statusTag;
  final List<Widget> tags;
  final List<Widget> footerActions;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.journeyCard;
    final l10n = context.zL10n;

    return ZPressable(
      onTap: onTap,
      disabled: onTap == null,
      normalColor: t.cardBg,
      borderRadius: BorderRadius.circular(t.radius),
      semanticButton: onTap != null,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(t.radius),
          border: Border.all(color: t.borderColor, width: 1),
        ),
        child: Padding(
          padding: const EdgeInsets.all(ZSpacing.s4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (headerLabel != null || statusTag != null) ...[
                Row(
                  children: [
                    if (headerLabel != null)
                      Expanded(
                        child: Text(
                          headerLabel!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textHeightBehavior:
                              ZTextStyles.defaultTextHeightBehavior,
                          style: ZTextStyles.caption.copyWith(
                            color: t.durationColor,
                          ),
                        ),
                      ),
                    if (statusTag != null) statusTag!,
                  ],
                ),
                const SizedBox(height: ZSpacing.s2),
              ],
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    flex: 5,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          departureTime,
                          maxLines: 1,
                          textHeightBehavior:
                              ZTextStyles.defaultTextHeightBehavior,
                          style: ZTextStyles.pageTitle.copyWith(
                            color: t.timeColor,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          departureStation,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textHeightBehavior:
                              ZTextStyles.defaultTextHeightBehavior,
                          style: ZTextStyles.caption.copyWith(
                            color: t.stationColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 5,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          durationText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textHeightBehavior:
                              ZTextStyles.defaultTextHeightBehavior,
                          style: ZTextStyles.tag.copyWith(
                            color: t.durationColor,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: ZSpacing.s2,
                            vertical: 2,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Container(
                                  height: 1,
                                  color: t.lineColor,
                                ),
                              ),
                              Icon(
                                Icons.chevron_right_rounded,
                                size: 12,
                                color: t.durationColor,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          transferText ?? l10n.journeyDirect,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textHeightBehavior:
                              ZTextStyles.defaultTextHeightBehavior,
                          style: ZTextStyles.tag.copyWith(
                            color: t.durationColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 5,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Flexible(
                              child: Text(
                                arrivalTime,
                                maxLines: 1,
                                textHeightBehavior:
                                    ZTextStyles.defaultTextHeightBehavior,
                                style: ZTextStyles.pageTitle.copyWith(
                                  color: t.timeColor,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                            if (dayOffsetText != null)
                              Padding(
                                padding: const EdgeInsets.only(left: 2),
                                child: Text(
                                  dayOffsetText!,
                                  style: ZTextStyles.tag.copyWith(
                                    color: t.priceColor,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          arrivalStation,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textHeightBehavior:
                              ZTextStyles.defaultTextHeightBehavior,
                          style: ZTextStyles.caption.copyWith(
                            color: t.stationColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (priceText != null) ...[
                    const SizedBox(width: ZSpacing.s2),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          priceText!,
                          maxLines: 1,
                          textHeightBehavior:
                              ZTextStyles.defaultTextHeightBehavior,
                          style: ZTextStyles.section.copyWith(
                            color: t.priceColor,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        if (priceSuffix != null)
                          Text(
                            priceSuffix!,
                            maxLines: 1,
                            style: ZTextStyles.tag.copyWith(
                              color: t.durationColor,
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
              const SizedBox(height: ZSpacing.s2),
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: ZSpacing.s2,
                      runSpacing: ZSpacing.s1,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          carrierText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textHeightBehavior:
                              ZTextStyles.defaultTextHeightBehavior,
                          style: ZTextStyles.caption.copyWith(
                            color: t.durationColor,
                          ),
                        ),
                        ...tags,
                      ],
                    ),
                  ),
                  if (footerActions.isNotEmpty) ...[
                    const SizedBox(width: ZSpacing.s2),
                    Wrap(spacing: ZSpacing.s2, children: footerActions),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 便捷状态标签构造函数供业务列表复用（不绑定具体业务文案）。
Widget buildZJourneyStatusTag(
  String label, {
  ZTagColor color = ZTagColor.primary,
}) {
  return ZTag(
    label: label,
    color: color,
    variant: ZTagVariant.soft,
    size: ZTagSize.sm,
  );
}
