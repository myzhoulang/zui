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
            '采用 Slot 组合模式：elevated / outlined / filled',
            'Slot-composed cards: elevated, outlined, and filled',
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
                    '静态卡片不挂载 ZPressable，保持极简渲染树',
                    'Static cards omit ZPressable for a lean widget tree',
                  ),
                  style: ZTextStyles.body.copyWith(color: t.textSecondary),
                ),
              ),
              const SizedBox(height: ZSpacing.s3),
              ZCard(
                variant: ZCardVariant.outlined,
                title: s.pick('描边卡片（Outlined）', 'Outlined Card'),
                showHeaderDivider: true,
                body: Text(
                  s.pick(
                    '搭配 header/footer 分割线展示结构化信息',
                    'Paired with header and footer dividers',
                  ),
                  style: ZTextStyles.body.copyWith(color: t.textSecondary),
                ),
                showFooterDivider: true,
                footer: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    ZBaseButton(
                      label: s.pick('查看详情', 'Details'),
                      size: ZBaseButtonSize.sm,
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
              const SizedBox(height: ZSpacing.s3),
              ZCard(
                variant: ZCardVariant.filled,
                title: s.pick('填充卡片（Filled）', 'Filled Card'),
                body: Text(
                  s.pick(
                    '使用语义 bgPage 填充，适合嵌套提示区',
                    'Uses semantic bgPage fill for nested callouts',
                  ),
                  style: ZTextStyles.body.copyWith(color: t.textSecondary),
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
              style: ZTextStyles.section.copyWith(color: t.primary),
            ),
            body: Text(
              s.pick(
                '已点击 $_tapCount 次',
                'Tapped $_tapCount times',
              ),
              style: ZTextStyles.body.copyWith(color: t.textSecondary),
            ),
            onTap: () => setState(() => _tapCount++),
          ),
        ),
      ],
    );
  }
}
