import 'package:flutter/material.dart';

import '../../components/feedback/z_bottom_sheet.dart';
import '../../core/l10n/z_locale_controller.dart';
import '../../core/theme/theme.dart';

/// 费用明细单行项。
class ZPriceBreakdownItem {
  const ZPriceBreakdownItem({
    required this.label,
    required this.amountText,
    this.subtitle,
    this.highlight = false,
  });

  final String label;
  final String amountText;
  final String? subtitle;
  final bool highlight;
}

/// 费用明细分组。
class ZPriceBreakdownGroup {
  const ZPriceBreakdownGroup({
    required this.title,
    required this.items,
  });

  final String title;
  final List<ZPriceBreakdownItem> items;
}

/// 费用明细底部弹窗（复用 [showZBottomSheet]，支持分组明细、公私分摊与总额高亮）。
abstract final class ZPriceBreakdownSheet {
  static Future<void> show({
    required BuildContext context,
    required List<ZPriceBreakdownGroup> groups,
    required String totalAmountText,
    String? title,
    String? corporateAmountText,
    String? personalAmountText,
    String? note,
    String? confirmText,
    VoidCallback? onConfirm,
  }) {
    final l10n = context.zL10n;
    return showZBottomSheet<void>(
      context: context,
      title: title ?? l10n.priceBreakdownTitle,
      showCloseButton: true,
      confirmText: confirmText,
      onConfirm: onConfirm == null
          ? null
          : () {
              Navigator.of(context).pop();
              onConfirm();
            },
      builder: (ctx) => _ZPriceBreakdownBody(
        groups: groups,
        totalAmountText: totalAmountText,
        corporateAmountText: corporateAmountText,
        personalAmountText: personalAmountText,
        note: note,
      ),
    );
  }
}

class _ZPriceBreakdownBody extends StatelessWidget {
  const _ZPriceBreakdownBody({
    required this.groups,
    required this.totalAmountText,
    this.corporateAmountText,
    this.personalAmountText,
    this.note,
  });

  final List<ZPriceBreakdownGroup> groups;
  final String totalAmountText;
  final String? corporateAmountText;
  final String? personalAmountText;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.priceBreakdown;
    final l10n = context.zL10n;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        ZSpacing.s4,
        ZSpacing.s2,
        ZSpacing.s4,
        ZSpacing.s4,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var g = 0; g < groups.length; g++) ...[
            if (g > 0) Divider(height: ZSpacing.s4, color: t.dividerColor),
            Text(
              groups[g].title,
              textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
              style: ZTextStyles.caption.copyWith(
                color: t.groupTitleColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: ZSpacing.s2),
            for (final item in groups[g].items)
              Padding(
                padding: const EdgeInsets.only(bottom: ZSpacing.s2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.label,
                            textHeightBehavior:
                                ZTextStyles.defaultTextHeightBehavior,
                            style: ZTextStyles.body.copyWith(
                              color: t.labelColor,
                            ),
                          ),
                          if (item.subtitle != null &&
                              item.subtitle!.isNotEmpty)
                            Text(
                              item.subtitle!,
                              textHeightBehavior:
                                  ZTextStyles.defaultTextHeightBehavior,
                              style: ZTextStyles.caption.copyWith(
                                color: t.subtitleColor,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: ZSpacing.s2),
                    Text(
                      item.amountText,
                      textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                      style: ZTextStyles.body.copyWith(
                        color: item.highlight
                            ? t.highlightColor
                            : t.amountColor,
                        fontWeight: item.highlight
                            ? FontWeight.w600
                            : FontWeight.w400,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
          ],
          Divider(height: ZSpacing.s4, color: t.dividerColor),
          if (corporateAmountText != null)
            _SummaryRow(
              label: l10n.priceBreakdownCorporate,
              value: corporateAmountText!,
              color: t.amountColor,
            ),
          if (personalAmountText != null)
            _SummaryRow(
              label: l10n.priceBreakdownPersonal,
              value: personalAmountText!,
              color: t.highlightColor,
            ),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.priceBreakdownTotal,
                  textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                  style: ZTextStyles.section.copyWith(color: t.labelColor),
                ),
              ),
              Text(
                totalAmountText,
                textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                style: ZTextStyles.pageTitle.copyWith(
                  color: t.totalColor,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          if (note != null && note!.isNotEmpty) ...[
            const SizedBox(height: ZSpacing.s2),
            Text(
              note!,
              textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
              style: ZTextStyles.caption.copyWith(color: t.subtitleColor),
            ),
          ],
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.priceBreakdown;
    return Padding(
      padding: const EdgeInsets.only(bottom: ZSpacing.s1 + 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
              style: ZTextStyles.caption.copyWith(color: t.groupTitleColor),
            ),
          ),
          Text(
            value,
            textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
            style: ZTextStyles.body.copyWith(
              color: color,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
