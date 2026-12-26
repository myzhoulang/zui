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
  String _selectedCity = '';
  bool _sticky = true;

  @override
  Widget build(BuildContext context) {
    final s = ZShowcaseStrings.of(context);
    final t = context.zTokens;

    const data = <(String, List<String>)>[
      ('B', ['北京 (BJS)', '包头 (BAV)', '北海 (BHY)']),
      ('C', ['成都 (CTU)', '重庆 (CKG)', '长沙 (CSX)']),
      ('G', ['广州 (CAN)', '贵阳 (KWE)', '桂林 (KWL)']),
      ('H', ['杭州 (HGH)', '合肥 (HFE)', '海口 (HAK)']),
      ('N', ['南京 (NKG)', '宁波 (NGB)', '南宁 (NNG)']),
      ('S', ['上海 (SHA)', '深圳 (SZX)', '三亚 (SYX)']),
      ('W', ['武汉 (WUH)', '无锡 (WUX)', '温州 (WNZ)']),
      ('X', ['西安 (XIY)', '厦门 (XMN)', '西宁 (XNN)']),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ZShowcaseSection(
          title: s.pick('吸顶分组与字母索引', 'Sticky Headers & Index Bar'),
          description: _selectedCity.isEmpty
              ? s.pick(
                  '当前索引：$_selected（点击或拖拽右侧字母跳转）',
                  'Active index: $_selected (tap or drag sidebar)',
                )
              : s.pick(
                  '当前索引：$_selected · 已选城市：$_selectedCity',
                  'Index: $_selected · City: $_selectedCity',
                ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: ZSpacing.s2,
                children: [
                  ZFilterChip(
                    label: s.pick('分组头吸顶', 'Sticky Headers'),
                    selected: _sticky,
                    onTap: () => setState(() => _sticky = !_sticky),
                  ),
                ],
              ),
              const SizedBox(height: ZSpacing.s3),
              ClipRRect(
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
                      stickyHeaders: _sticky,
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
                                  onTap: () {
                                    setState(() => _selectedCity = cities[i]);
                                    showZToast(
                                      context,
                                      s.tappedToast(cities[i]),
                                    );
                                  },
                                ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
