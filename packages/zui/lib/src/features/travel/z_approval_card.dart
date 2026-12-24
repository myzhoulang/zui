import 'package:flutter/material.dart';

import '../../components/basic/z_base_button.dart';
import '../../components/basic/z_tag.dart';
import '../../core/l10n/z_locale_controller.dart';
import '../../core/theme/theme.dart';

/// 审批单元数据键值项。
class ZApprovalMetaItem {
  const ZApprovalMetaItem({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;
}

/// 商旅企业审批与超标汇总卡片（支持状态标签、元数据列表、超标警示条、公私拆分金额与审批操作）。
class ZApprovalCard extends StatelessWidget {
  const ZApprovalCard({
    super.key,
    required this.title,
    this.statusLabel,
    this.statusColor = ZTagColor.warning,
    this.metaItems = const [],
    this.warningText,
    this.corporatePayText,
    this.personalPayText,
    this.approveLabel,
    this.rejectLabel,
    this.onApprove,
    this.onReject,
    this.onDetail,
  });

  final String title;
  final String? statusLabel;
  final ZTagColor statusColor;
  final List<ZApprovalMetaItem> metaItems;
  final String? warningText;
  final String? corporatePayText;
  final String? personalPayText;
  final String? approveLabel;
  final String? rejectLabel;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;
  final VoidCallback? onDetail;

  static const Key approveButtonKey = ValueKey<String>('z_approval_approve');
  static const Key rejectButtonKey = ValueKey<String>('z_approval_reject');

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.approvalCard;
    final l10n = context.zL10n;
    final hasSplit = corporatePayText != null || personalPayText != null;
    final hasActions = onReject != null || onApprove != null;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.cardBg,
        borderRadius: BorderRadius.circular(t.radius),
        border: Border.all(color: t.borderColor, width: 1),
      ),
      child: InkWell(
        onTap: onDetail,
        borderRadius: BorderRadius.circular(t.radius),
        child: Padding(
          padding: const EdgeInsets.all(ZSpacing.s4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                      style: ZTextStyles.section.copyWith(color: t.titleColor),
                    ),
                  ),
                  if (statusLabel != null && statusLabel!.isNotEmpty) ...[
                    const SizedBox(width: ZSpacing.s2),
                    ZTag(
                      label: statusLabel!,
                      color: statusColor,
                      variant: ZTagVariant.soft,
                      size: ZTagSize.sm,
                    ),
                  ],
                ],
              ),
              if (metaItems.isNotEmpty) ...[
                const SizedBox(height: ZSpacing.s3),
                for (var i = 0; i < metaItems.length; i++) ...[
                  if (i > 0) const SizedBox(height: ZSpacing.s1 + 2),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 72,
                        child: Text(
                          metaItems[i].label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textHeightBehavior:
                              ZTextStyles.defaultTextHeightBehavior,
                          style: ZTextStyles.caption.copyWith(
                            color: t.metaLabelColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: ZSpacing.s2),
                      Expanded(
                        child: Text(
                          metaItems[i].value,
                          textHeightBehavior:
                              ZTextStyles.defaultTextHeightBehavior,
                          style: ZTextStyles.body.copyWith(
                            color: t.metaValueColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
              if (warningText != null && warningText!.isNotEmpty) ...[
                const SizedBox(height: ZSpacing.s3),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: t.warningBg,
                    borderRadius: BorderRadius.circular(ZRadius.sm),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: ZSpacing.s3,
                      vertical: ZSpacing.s2,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.warning_amber_rounded,
                          size: 16,
                          color: t.warningText,
                        ),
                        const SizedBox(width: ZSpacing.s2),
                        Expanded(
                          child: Text(
                            warningText!,
                            textHeightBehavior:
                                ZTextStyles.defaultTextHeightBehavior,
                            style: ZTextStyles.caption.copyWith(
                              color: t.warningText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              if (hasSplit) ...[
                const SizedBox(height: ZSpacing.s3),
                Wrap(
                  spacing: ZSpacing.s4,
                  runSpacing: ZSpacing.s1,
                  children: [
                    if (corporatePayText != null)
                      Text.rich(
                        TextSpan(
                          text: '${l10n.approvalCorporatePay} ',
                          style: ZTextStyles.caption.copyWith(
                            color: t.metaLabelColor,
                          ),
                          children: [
                            TextSpan(
                              text: corporatePayText,
                              style: ZTextStyles.body.copyWith(
                                color: t.corporateColor,
                                fontWeight: FontWeight.w600,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (personalPayText != null)
                      Text.rich(
                        TextSpan(
                          text: '${l10n.approvalPersonalPay} ',
                          style: ZTextStyles.caption.copyWith(
                            color: t.metaLabelColor,
                          ),
                          children: [
                            TextSpan(
                              text: personalPayText,
                              style: ZTextStyles.body.copyWith(
                                color: t.personalColor,
                                fontWeight: FontWeight.w600,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
              if (hasActions) ...[
                const SizedBox(height: ZSpacing.s3),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (onReject != null)
                      Expanded(
                        child: ZBaseButton(
                          key: ZApprovalCard.rejectButtonKey,
                          label: rejectLabel ?? l10n.approvalReject,
                          type: ZBaseButtonType.secondary,
                          size: ZBaseButtonSize.md,
                          onPressed: onReject,
                        ),
                      ),
                    if (onReject != null && onApprove != null)
                      const SizedBox(width: ZSpacing.s2),
                    if (onApprove != null)
                      Expanded(
                        child: ZBaseButton(
                          key: ZApprovalCard.approveButtonKey,
                          label: approveLabel ?? l10n.approvalApprove,
                          type: ZBaseButtonType.primary,
                          size: ZBaseButtonSize.md,
                          onPressed: onApprove,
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
}
