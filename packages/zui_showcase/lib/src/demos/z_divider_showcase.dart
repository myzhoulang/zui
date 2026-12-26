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

    Widget labeledDivider(String caption, Widget divider) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            caption,
            textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
            style: ZTextStyles.caption.copyWith(color: t.textTertiary),
          ),
          divider,
        ],
      );
    }

    Widget verticalLink(String label) {
      return InkWell(
        borderRadius: BorderRadius.circular(ZRadius.sm),
        onTap: () => showZToast(context, s.tappedToast(label)),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ZSpacing.s2,
            vertical: ZSpacing.s1,
          ),
          child: Text(
            label,
            textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
            style: ZTextStyles.body.copyWith(color: t.textPrimary),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ZShowcaseSection(
          title: s.pick('基础实线与虚线', 'Solid & Dashed'),
          description: s.pick(
            '支持实线、虚线与左右缩进，适配列表与账单分段',
            'Solid, dashed, and inset lines for lists and receipts',
          ),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                labeledDivider(
                  s.pick('基础实线', 'Solid'),
                  const ZDivider(
                    margin: EdgeInsets.symmetric(vertical: ZSpacing.s2),
                  ),
                ),
                const SizedBox(height: ZSpacing.s2),
                labeledDivider(
                  s.pick('虚线（1px）', 'Dashed (1px)'),
                  const ZDivider(
                    dashed: true,
                    thickness: 1,
                    margin: EdgeInsets.symmetric(vertical: ZSpacing.s2),
                  ),
                ),
                const SizedBox(height: ZSpacing.s2),
                labeledDivider(
                  s.pick('两侧缩进（16px）', 'Inset (16px)'),
                  const ZDivider(
                    indent: ZSpacing.s4,
                    endIndent: ZSpacing.s4,
                    margin: EdgeInsets.symmetric(vertical: ZSpacing.s2),
                  ),
                ),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('文案与图标位置（左 / 中 / 右）', 'Content Positions'),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s4),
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
                ZDivider(
                  dashed: true,
                  thickness: 1,
                  margin: const EdgeInsets.symmetric(vertical: ZSpacing.s2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.flight_takeoff_rounded,
                        size: 14,
                        color: t.textTertiary,
                      ),
                      const SizedBox(width: ZSpacing.s1),
                      Text(
                        s.pick('中转衔接', 'Transfer'),
                        textHeightBehavior:
                            ZTextStyles.defaultTextHeightBehavior,
                        style: ZTextStyles.caption.copyWith(
                          color: t.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('竖直分割线', 'Vertical Divider'),
          description: s.pick(
            '点击任意入口可查看交互提示',
            'Tap any item to test inline spacing and feedback',
          ),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: SizedBox(
              height: 32,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  verticalLink(s.pick('机票', 'Flight')),
                  const ZDivider(
                    direction: Axis.vertical,
                    margin: EdgeInsets.symmetric(horizontal: ZSpacing.s2),
                  ),
                  verticalLink(s.pick('火车', 'Train')),
                  const ZDivider(
                    direction: Axis.vertical,
                    dashed: true,
                    thickness: 1,
                    margin: EdgeInsets.symmetric(horizontal: ZSpacing.s2),
                  ),
                  verticalLink(s.pick('酒店', 'Hotel')),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
