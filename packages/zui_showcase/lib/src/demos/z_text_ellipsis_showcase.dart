import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../l10n/z_showcase_strings.dart';
import '../widgets/z_showcase_section.dart';

/// Shared stateful showcase for `ZTextEllipsis`.
class ZTextEllipsisShowcase extends StatefulWidget {
  const ZTextEllipsisShowcase({super.key});

  @override
  State<ZTextEllipsisShowcase> createState() => _ZTextEllipsisShowcaseState();
}

class _ZTextEllipsisShowcaseState extends State<ZTextEllipsisShowcase> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final s = ZShowcaseStrings.of(context);
    final t = context.zTokens;

    final longText = s.pick(
      '企业差旅标准说明：出发前请在审批系统提交完整行程与费用预估，超标部分支持个人补差支付，'
          '改签与退票规则以承运航司或铁路官方实时规定为准，行程结束后系统将自动归集电子发票并推送报销单。',
      'Corporate travel policy: Submit your full itinerary and cost estimate '
          'before departure. Over-policy amounts may be covered personally. '
          'Changes and refunds follow carrier rules, and e-invoices are '
          'automatically collected after the trip.',
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ZShowcaseSection(
          title: s.pick('默认 2 行折叠与展开', '2-Line Collapse & Expand'),
          description: s.pick(
            '当前状态：${_expanded ? '已展开' : '已折叠'}（随屏幕宽度与系统字号自动重新计算截断点）',
            'State: ${_expanded ? 'Expanded' : 'Collapsed'} (recalculates on resize or font scaling)',
          ),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ZTextEllipsis(
                  text: longText,
                  rows: 2,
                  expanded: _expanded,
                  onExpandedChanged: (v) => setState(() => _expanded = v),
                ),
                const SizedBox(height: ZSpacing.s3),
                Align(
                  alignment: Alignment.centerLeft,
                  child: ZTag(
                    label: _expanded
                        ? s.pick('当前已展开', 'Expanded')
                        : s.pick('当前已折叠', 'Collapsed'),
                    color:
                        _expanded ? ZTagColor.primary : ZTagColor.defaultColor,
                    variant: ZTagVariant.soft,
                    size: ZTagSize.sm,
                  ),
                ),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('自定义操作文案与 3 行截断', 'Custom Action Text & 3 Rows'),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: ZTextEllipsis(
              text: longText,
              rows: 3,
              expandText: s.pick('查看全文', 'Read More'),
              collapseText: s.pick('收起详情', 'Show Less'),
              style: ZTextStyles.caption.copyWith(color: t.textSecondary),
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('短文本不显示操作按钮', 'Short Text'),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: ZTextEllipsis(
              text: s.pick(
                '此条提示不足两行，不会出现展开按钮。',
                'Short text with no toggle.',
              ),
              rows: 2,
            ),
          ),
        ),
      ],
    );
  }
}
