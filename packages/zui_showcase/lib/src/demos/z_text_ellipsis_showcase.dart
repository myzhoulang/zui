import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../l10n/z_showcase_strings.dart';
import '../widgets/z_showcase_section.dart';

/// Shared showcase for `ZTextEllipsis`.
class ZTextEllipsisShowcase extends StatelessWidget {
  const ZTextEllipsisShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    final s = ZShowcaseStrings.of(context);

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
            '自动按当前宽度与 textScaler 精确截断，支持无障碍按钮语义',
            'Truncates accurately with textScaler and button semantics',
          ),
          child: ZShowcaseCard(
            child: ZTextEllipsis(
              text: longText,
              rows: 2,
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('短文本不显示操作按钮', 'Short Text'),
          child: ZShowcaseCard(
            child: ZTextEllipsis(
              text: s.pick('此条提示不足两行，不会出现展开按钮。', 'Short text with no toggle.'),
              rows: 2,
            ),
          ),
        ),
      ],
    );
  }
}
