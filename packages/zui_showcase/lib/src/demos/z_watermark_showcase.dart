import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../l10n/z_showcase_strings.dart';
import '../widgets/z_showcase_section.dart';

/// Shared showcase for `ZWatermark`.
class ZWatermarkShowcase extends StatelessWidget {
  const ZWatermarkShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    final s = ZShowcaseStrings.of(context);
    final t = context.zTokens;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ZShowcaseSection(
          title: s.pick('多行防截屏水印', 'Multi-line Watermark'),
          description: s.pick(
            '覆盖层使用 IgnorePointer 完全透传手势',
            'Overlay ignores pointer events so interactions pass through',
          ),
          child: ZWatermark(
            lines: [
              s.pick('ZUI 企业内部资料', 'ZUI Confidential'),
              '2026-12-25',
            ],
            gapX: 48,
            gapY: 40,
            child: ZCard(
              variant: ZCardVariant.outlined,
              title: s.pick('差旅报销审批摘要', 'Expense Summary'),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.pick(
                      '本区域包含敏感费用信息，仅限授权审批人查阅。',
                      'Sensitive expense data for authorized reviewers.',
                    ),
                    style: ZTextStyles.body.copyWith(color: t.textSecondary),
                  ),
                  const SizedBox(height: ZSpacing.s4),
                  ZBaseButton(
                    label: s.pick('可正常点击操作', 'Clickable Underneath'),
                    size: ZBaseButtonSize.sm,
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
