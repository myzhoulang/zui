import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../l10n/z_showcase_strings.dart';
import '../widgets/z_showcase_section.dart';

/// Shared stateful showcase for `ZCard`.
class ZCardShowcase extends StatefulWidget {
  const ZCardShowcase({super.key});

  @override
  State<ZCardShowcase> createState() => _ZCardShowcaseState();
}

class _ZCardShowcaseState extends State<ZCardShowcase> {
  int _tapCount = 0;
  int _detailCount = 0;

  @override
  Widget build(BuildContext context) {
    final s = ZShowcaseStrings.of(context);
    final t = context.zTokens;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ZShowcaseSection(
          title: s.pick('三种表面形态', 'Surface Variants'),
          description: s.pick(
            '支持浮起（elevated）、描边（outlined）与浅底填充（filled）三种风格',
            'Elevated, outlined, and filled container styles with header/footer slots',
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ZCard(
                title: s.pick('浮起卡片（Elevated）', 'Elevated Card'),
                subtitle: s.pick('柔和投影，适合首页模块', 'Soft elevation for feeds'),
                extra: ZTag(label: s.pick('因公', 'Business')),
                body: Text(
                  s.pick(
                    '用于突出展示主要业务信息或行程摘要。',
                    'Highlights primary trip or order summaries on the page.',
                  ),
                  textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                  style: ZTextStyles.body.copyWith(color: t.textSecondary),
                ),
              ),
              const SizedBox(height: ZSpacing.s3),
              ZCard(
                variant: ZCardVariant.outlined,
                title: s.pick('描边卡片（Outlined）', 'Outlined Card'),
                subtitle: _detailCount == 0
                    ? null
                    : s.pick(
                        '已查看详情 $_detailCount 次',
                        'Opened details $_detailCount times',
                      ),
                showHeaderDivider: true,
                body: Text(
                  s.pick(
                    '搭配顶部和底部分割线，适合账单与审批详情。',
                    'Pairs header and footer dividers for structured summaries.',
                  ),
                  textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                  style: ZTextStyles.body.copyWith(color: t.textSecondary),
                ),
                showFooterDivider: true,
                footer: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    ZBaseButton(
                      label: s.pick('查看详情', 'Details'),
                      size: ZBaseButtonSize.sm,
                      onPressed: () {
                        setState(() => _detailCount++);
                        showZToast(
                          context,
                          s.pick('已打开卡片详情', 'Opened card details'),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: ZSpacing.s3),
              ZShowcaseCard(
                padding: const EdgeInsets.all(ZSpacing.s4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      s.pick(
                        '嵌套在白色容器内的浅底卡片',
                        'Filled card nested inside a white surface',
                      ),
                      textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                      style: ZTextStyles.caption.copyWith(
                        color: t.textTertiary,
                      ),
                    ),
                    const SizedBox(height: ZSpacing.s2),
                    ZCard(
                      variant: ZCardVariant.filled,
                      title: s.pick('填充卡片（Filled）', 'Filled Card'),
                      body: Text(
                        s.pick(
                          '浅底色与外层白色面板自然区分，适合次级提示区。',
                          'Subtle background contrast for nested callout blocks.',
                        ),
                        textHeightBehavior:
                            ZTextStyles.defaultTextHeightBehavior,
                        style: ZTextStyles.body.copyWith(
                          color: t.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        ZShowcaseSection(
          title: s.pick('可点击交互卡片', 'Interactive Card'),
          child: ZCard(
            variant: ZCardVariant.outlined,
            title: s.pick('点击卡片累计次数', 'Tap Card Counter'),
            extra: Text(
              '$_tapCount',
              textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
              style: ZTextStyles.section.copyWith(color: t.primary),
            ),
            body: Text(
              s.pick(
                '已点击 $_tapCount 次',
                'Tapped $_tapCount times',
              ),
              textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
              style: ZTextStyles.body.copyWith(color: t.textSecondary),
            ),
            onTap: () {
              setState(() => _tapCount++);
              showZToast(
                context,
                s.pick('已点击卡片 $_tapCount 次', 'Card tapped $_tapCount times'),
              );
            },
          ),
        ),
      ],
    );
  }
}
