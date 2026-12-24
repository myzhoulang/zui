import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// Slider / RangeSlider 滑块演示页。
class SliderDemoPage extends StatefulWidget {
  const SliderDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  State<SliderDemoPage> createState() => _SliderDemoPageState();
}

class _SliderDemoPageState extends State<SliderDemoPage> {
  double _budget = 600;
  RangeValues _priceRange = const RangeValues(300, 900);

  @override
  Widget build(BuildContext context) {
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    return DemoPageScaffold(
      title: isZh ? 'Slider 滑块' : 'Slider',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '单滑块与刻度' : 'Single Slider & Marks',
            description: isZh
                ? '支持步进吸附、数值气泡、键盘方向键与 Semantics 增减'
                : 'Step snapping, value bubble, keyboard arrows and Semantics',
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: context.zTokens.surface,
                borderRadius: const BorderRadius.all(
                  Radius.circular(ZRadius.lg),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  ZSpacing.s4,
                  ZSpacing.s6,
                  ZSpacing.s4,
                  ZSpacing.s4,
                ),
                child: ZSlider(
                  value: _budget,
                  min: 0,
                  max: 1200,
                  step: 100,
                  showValueLabel: true,
                  valueFormatter: (v) => '¥${v.round()}',
                  marks: {
                    0: '¥0',
                    600: '¥600',
                    1200: '¥1.2k',
                  },
                  onChanged: (v) => setState(() => _budget = v),
                ),
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '双滑块区间选择' : 'Range Slider',
            description: isZh
                ? '两滑块重合时按首帧拖拽方向智能分配上下限滑块'
                : 'Resolves overlapping thumbs by initial drag direction',
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: context.zTokens.surface,
                borderRadius: const BorderRadius.all(
                  Radius.circular(ZRadius.lg),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(ZSpacing.s4),
                child: ZRangeSlider(
                  values: _priceRange,
                  min: 0,
                  max: 1500,
                  step: 50,
                  showValueLabel: true,
                  valueFormatter: (v) => '¥${v.round()}',
                  onChanged: (v) => setState(() => _priceRange = v),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
