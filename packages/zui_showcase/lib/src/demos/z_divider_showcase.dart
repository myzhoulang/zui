import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../l10n/z_showcase_strings.dart';
import '../widgets/z_showcase_section.dart';

/// Shared showcase for `ZDivider`.
class ZDividerShowcase extends StatelessWidget {
  const ZDividerShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    final s = ZShowcaseStrings.of(context);
    final t = context.zTokens;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ZShowcaseSection(
          title: s.pick('基础实线与虚线', 'Solid & Dashed'),
          description: s.pick(
            '直连冻结 ZTokens.border，支持缩进与自定义粗细',
            'Uses frozen ZTokens.border with inset and thickness control',
          ),
          child: const ZShowcaseCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ZDivider(margin: EdgeInsets.symmetric(vertical: ZSpacing.s2)),
                ZDivider(
                  dashed: true,
                  thickness: 1,
                  margin: EdgeInsets.symmetric(vertical: ZSpacing.s2),
                ),
                ZDivider(
                  indent: ZSpacing.s4,
                  endIndent: ZSpacing.s4,
                  margin: EdgeInsets.symmetric(vertical: ZSpacing.s2),
                ),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('文案位置（左 / 中 / 右）', 'Content Positions'),
          child: ZShowcaseCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ZDivider(
                  label: s.pick('左对齐', 'Left'),
                  contentPosition: ZDividerContentPosition.left,
                  margin: const EdgeInsets.symmetric(vertical: ZSpacing.s2),
                ),
                ZDivider(
                  label: s.pick('居中分割线', 'Centered'),
                  margin: const EdgeInsets.symmetric(vertical: ZSpacing.s2),
                ),
                ZDivider(
                  label: s.pick('右对齐', 'Right'),
                  contentPosition: ZDividerContentPosition.right,
                  margin: const EdgeInsets.symmetric(vertical: ZSpacing.s2),
                ),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('竖直分割线', 'Vertical Divider'),
          child: ZShowcaseCard(
            child: SizedBox(
              height: 24,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    s.pick('机票', 'Flight'),
                    style: ZTextStyles.body.copyWith(color: t.textPrimary),
                  ),
                  const ZDivider(
                    direction: Axis.vertical,
                    margin: EdgeInsets.symmetric(horizontal: ZSpacing.s3),
                  ),
                  Text(
                    s.pick('火车', 'Train'),
                    style: ZTextStyles.body.copyWith(color: t.textPrimary),
                  ),
                  const ZDivider(
                    direction: Axis.vertical,
                    dashed: true,
                    thickness: 1,
                    margin: EdgeInsets.symmetric(horizontal: ZSpacing.s3),
                  ),
                  Text(
                    s.pick('酒店', 'Hotel'),
                    style: ZTextStyles.body.copyWith(color: t.textPrimary),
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
