import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../l10n/z_showcase_strings.dart';
import '../widgets/z_showcase_section.dart';

/// Shared stateful showcase for `ZSlider` and `ZRangeSlider`.
class ZSliderShowcase extends StatefulWidget {
  const ZSliderShowcase({super.key});

  @override
  State<ZSliderShowcase> createState() => _ZSliderShowcaseState();
}

class _ZSliderShowcaseState extends State<ZSliderShowcase> {
  double _budget = 600;
  RangeValues _priceRange = const RangeValues(300, 900);
  RangeValues _overlapRange = const RangeValues(500, 500);
  double _smoothVal = 35;
  double _committedVal = 35;
  RangeValues _timeRange = const RangeValues(8, 20);
  double _formBudget = 200;
  final ZFormController _formController = ZFormController();

  String _formatHour(double v) => '${v.round().toString().padLeft(2, '0')}:00';

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final s = ZShowcaseStrings.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ZShowcaseSection(
          title: s.pick('单滑块与刻度', 'Single Slider & Marks'),
          description: s.pick(
            '支持步进吸附、数值气泡、键盘方向键与 Semantics 增减',
            'Step snapping, value bubble, keyboard arrows and Semantics',
          ),
          child: ZShowcaseCard(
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
        ZShowcaseSection(
          title: s.pick('双滑块区间与快捷档位', 'Range Slider & Presets'),
          description: s.pick(
            '结合快捷按钮快速切换酒店价格预算区间',
            'Pair ZRangeSlider with quick preset chips',
          ),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ZRangeSlider(
                  values: _priceRange,
                  min: 0,
                  max: 1500,
                  step: 50,
                  showValueLabel: true,
                  valueFormatter: (v) => '¥${v.round()}',
                  onChanged: (v) => setState(() => _priceRange = v),
                ),
                const SizedBox(height: ZSpacing.s3),
                Wrap(
                  spacing: ZSpacing.s2,
                  runSpacing: ZSpacing.s2,
                  children: [
                    ZBaseButton(
                      label: s.pick('经济 0-400', 'Budget'),
                      size: ZBaseButtonSize.sm,
                      type: ZBaseButtonType.secondary,
                      onPressed: () => setState(
                        () => _priceRange = const RangeValues(0, 400),
                      ),
                    ),
                    ZBaseButton(
                      label: s.pick('舒适 300-800', 'Comfort'),
                      size: ZBaseButtonSize.sm,
                      type: ZBaseButtonType.secondary,
                      onPressed: () => setState(
                        () => _priceRange = const RangeValues(300, 800),
                      ),
                    ),
                    ZBaseButton(
                      label: s.pick('高端 800-1500', 'Luxury'),
                      size: ZBaseButtonSize.sm,
                      type: ZBaseButtonType.secondary,
                      onPressed: () => setState(
                        () => _priceRange = const RangeValues(800, 1500),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('重合滑块方向识别', 'Overlapping Thumb Resolution'),
          description: s.pick(
            '两滑块重合在 500 时，向右拖动激活上限，向左拖动激活下限',
            'At midpoint overlap, drag right for upper thumb or left for lower thumb',
          ),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ZRangeSlider(
                  values: _overlapRange,
                  min: 0,
                  max: 1000,
                  showValueLabel: true,
                  valueFormatter: (v) => '${v.round()}',
                  onChanged: (v) => setState(() => _overlapRange = v),
                ),
                const SizedBox(height: ZSpacing.s2),
                Align(
                  alignment: Alignment.centerRight,
                  child: ZBaseButton(
                    label: s.pick('重置为重合态 (500/500)', 'Reset Overlap'),
                    size: ZBaseButtonSize.sm,
                    variant: ZBaseButtonVariant.text,
                    onPressed: () => setState(
                      () => _overlapRange = const RangeValues(500, 500),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('连续滑动与松手提交监听', 'Continuous Drag & onChangeEnd'),
          description: s.pick(
            '拖动过程实时更新，松手后通过 onChangeEnd 触发列表请求',
            'Distinguish live preview from final committed value',
          ),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ZSlider(
                  value: _smoothVal,
                  min: 0,
                  max: 100,
                  onChanged: (v) => setState(() => _smoothVal = v),
                  onChangeEnd: (v) => setState(() => _committedVal = v),
                ),
                const SizedBox(height: ZSpacing.s2),
                Text(
                  s.pick(
                    '实时值：${_smoothVal.round()} · 已提交：${_committedVal.round()}',
                    'Live: ${_smoothVal.round()} · Committed: ${_committedVal.round()}',
                  ),
                  textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                  style: ZTextStyles.caption.copyWith(
                    color: t.textSecondary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('出发时段格式化与禁用态', 'Time Formatting & Disabled'),
          description: s.pick(
            '通过 valueFormatter 输出 08:00 - 20:00 格式，并展示 disabled 样式',
            'Custom hour formatter and disabled sliders',
          ),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ZRangeSlider(
                  values: _timeRange,
                  min: 0,
                  max: 24,
                  step: 1,
                  minGap: 2,
                  showValueLabel: true,
                  valueFormatter: _formatHour,
                  onChanged: (v) => setState(() => _timeRange = v),
                ),
                const SizedBox(height: ZSpacing.s3),
                const ZSlider(value: 60, disabled: true),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('与 ZForm 差旅预算校验联动', 'ZForm Budget Validation'),
          description: s.pick(
            '预算低于差标下限时显示错误提示并拦截提交',
            'Validates minimum threshold inside ZForm',
          ),
          child: ZForm(
            controller: _formController,
            child: ZShowcaseCard(
              padding: const EdgeInsets.all(ZSpacing.s4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ZSlider(
                    name: 'hotel_budget',
                    value: _formBudget,
                    min: 0,
                    max: 1000,
                    step: 50,
                    showValueLabel: true,
                    valueFormatter: (v) => '¥${v.round()}',
                    validator: (v) => (v ?? 0) < 350
                        ? s.pick('酒店预算需 ≥ ¥350', 'Min budget ¥350')
                        : null,
                    onChanged: (v) => setState(() => _formBudget = v),
                  ),
                  const SizedBox(height: ZSpacing.s3),
                  ZBaseButton(
                    label: s.pick('提交预算', 'Submit Budget'),
                    onPressed: () {
                      if (_formController.validate()) {
                        showZToast(context, s.pick('预算校验通过', 'Valid!'));
                      }
                    },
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
