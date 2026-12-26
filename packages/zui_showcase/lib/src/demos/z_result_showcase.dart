import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../l10n/z_showcase_strings.dart';
import '../widgets/z_showcase_section.dart';

/// Shared stateful showcase for `ZResult`.
class ZResultShowcase extends StatefulWidget {
  const ZResultShowcase({super.key});

  static const Key detailsButtonKey = Key('z_result_showcase_details');

  @override
  State<ZResultShowcase> createState() => _ZResultShowcaseState();
}

class _ZResultShowcaseState extends State<ZResultShowcase> {
  ZResultStatus _status = ZResultStatus.success;
  String _lastAction = '';

  void _handleAction(BuildContext context, String label) {
    setState(() => _lastAction = label);
    showZToast(context, ZShowcaseStrings.of(context).tappedToast(label));
  }

  @override
  Widget build(BuildContext context) {
    final s = ZShowcaseStrings.of(context);
    final t = context.zTokens;

    final (title, desc) = switch (_status) {
      ZResultStatus.success => (
          s.pick('出差申请已提交', 'Request Submitted'),
          s.pick('等待直属主管审批，预计 2 小时内完成', 'Pending manager review'),
        ),
      ZResultStatus.error => (
          s.pick('出票失败', 'Booking Failed'),
          s.pick('当前席位已售罄，请返回重新选择', 'Seat sold out, please retry'),
        ),
      ZResultStatus.warning => (
          s.pick('超出差旅标准', 'Over Travel Policy'),
          s.pick('超标金额 ¥120 需个人补差支付', 'Excess ¥120 requires personal pay'),
        ),
      ZResultStatus.info => (
          s.pick('正在同步报销单', 'Syncing Expense'),
          s.pick('电子发票将在行程结束后自动归集', 'Invoices sync after your trip'),
        ),
    };

    final detailsLabel = s.pick('查看详情', 'View Details');
    final homeLabel = s.pick('返回首页', 'Back Home');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ZShowcaseSection(
          title: s.pick('切换状态', 'Switch Status'),
          description: _lastAction.isEmpty
              ? null
              : s.pick('最近操作：$_lastAction', 'Last action: $_lastAction'),
          child: Wrap(
            spacing: ZSpacing.s2,
            runSpacing: ZSpacing.s2,
            children: [
              for (final st in ZResultStatus.values)
                ZFilterChip(
                  label: switch (st) {
                    ZResultStatus.success => s.pick('成功', 'Success'),
                    ZResultStatus.error => s.pick('失败', 'Error'),
                    ZResultStatus.warning => s.pick('警告', 'Warning'),
                    ZResultStatus.info => s.pick('提示', 'Info'),
                  },
                  selected: _status == st,
                  onTap: () => setState(() => _status = st),
                ),
            ],
          ),
        ),
        const SizedBox(height: ZSpacing.s3),
        ZShowcaseCard(
          child: ZResult(
            status: _status,
            title: title,
            description: desc,
            extra: DecoratedBox(
              decoration: BoxDecoration(
                color: t.bgPage,
                borderRadius: BorderRadius.circular(ZRadius.md),
              ),
              child: Padding(
                padding: const EdgeInsets.all(ZSpacing.s3),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      s.pick('单号', 'Order ID'),
                      textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                      style: ZTextStyles.caption.copyWith(
                        color: t.textTertiary,
                      ),
                    ),
                    Text(
                      'TR-20261225-008',
                      textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                      style: ZTextStyles.caption.copyWith(
                        color: t.textPrimary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            primaryAction: ZBaseButton(
              key: ZResultShowcase.detailsButtonKey,
              label: detailsLabel,
              type: ZBaseButtonType.primary,
              block: true,
              onPressed: () => _handleAction(context, detailsLabel),
            ),
            secondaryAction: ZBaseButton(
              label: homeLabel,
              block: true,
              onPressed: () => _handleAction(context, homeLabel),
            ),
          ),
        ),
      ],
    );
  }
}
