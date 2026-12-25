import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../l10n/z_showcase_strings.dart';
import '../widgets/z_showcase_section.dart';

/// Shared showcase for `ZIndexBar` and `ZStickyHeader`.
class ZIndexBarShowcase extends StatefulWidget {
  const ZIndexBarShowcase({super.key});

  @override
  State<ZIndexBarShowcase> createState() => _ZIndexBarShowcaseState();
}

class _ZIndexBarShowcaseState extends State<ZIndexBarShowcase> {
  String _selected = 'B';

  @override
  Widget build(BuildContext context) {
    final s = ZShowcaseStrings.of(context);
    final t = context.zTokens;

    final data = <(String, List<String>)>[
      ('B', ['北京 (BJS)', '包头 (BAV)', '北海 (BHY)']),
      ('C', ['成都 (CTU)', '重庆 (CKG)', '长沙 (CSX)']),
      ('H', ['杭州 (HGH)', '合肥 (HFE)', '海口 (HAK)']),
      ('S', ['上海 (SHA)', '深圳 (SZX)', '三亚 (SYX)']),
      ('X', ['西安 (XIY)', '厦门 (XMN)', '西宁 (XNN)']),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ZShowcaseSection(
          title: s.pick('吸顶分组与字母索引', 'Sticky Headers & Index Bar'),
          description: s.pick(
            '当前索引：$_selected（支持点击与竖向拖拽）',
            'Active index: $_selected (tap or drag sidebar)',
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(ZRadius.lg),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: t.surface,
                border: Border.all(color: t.border, width: 0.5),
                borderRadius: BorderRadius.circular(ZRadius.lg),
              ),
              child: SizedBox(
                height: 360,
                child: ZIndexBar(
                  onIndexSelected: (idx) => setState(() => _selected = idx),
                  sections: [
                    for (final (letter, cities) in data)
                      ZIndexBarSection(
                        index: letter,
                        children: [
                          for (var i = 0; i < cities.length; i++)
                            ZListTile(
                              title: cities[i],
                              showDivider: i < cities.length - 1,
                              onTap: () {},
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
