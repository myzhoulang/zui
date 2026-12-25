import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// Slider / RangeSlider 滑块演示页（6 组示例：单滑块刻度、双滑块预设、重合方向识别、步进提交监听、时段格式化与禁用、ZForm 校验）。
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
  RangeValues _overlapRange = const RangeValues(500, 500);
  double _smoothVal = 35;
  double _committedVal = 35;
  RangeValues _timeRange = const RangeValues(8, 20);
  double _formBudget = 200;
  final ZFormController _formController = ZFormController();

  Widget _card(BuildContext context, Widget child, {EdgeInsets? padding}) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.zTokens.surface,
        borderRadius: const BorderRadius.all(Radius.circular(ZRadius.lg)),
      ),
      child: Padding(
        padding: padding ?? const EdgeInsets.all(ZSpacing.s4),
        child: child,
      ),
    );
  }

  String _formatHour(double v) =>
      '${v.round().toString().padLeft(2, '0')}:00';

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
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
            child: _card(
              context,
              ZSlider(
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
              padding: const EdgeInsets.fromLTRB(
                ZSpacing.s4,
                ZSpacing.s6,
                ZSpacing.s4,
                ZSpacing.s4,
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '双滑块区间与快捷档位' : 'Range Slider & Presets',
            description: isZh
                ? '结合快捷按钮快速切换酒店价格预算区间'
                : 'Pair ZRangeSlider with quick preset chips',
            child: _card(
              context,
              Column(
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
                        label: isZh ? '经济 0-400' : 'Budget',
                        size: ZBaseButtonSize.sm,
                        type: ZBaseButtonType.secondary,
                        onPressed: () => setState(
                          () => _priceRange = const RangeValues(0, 400),
                        ),
                      ),
                      ZBaseButton(
                        label: isZh ? '舒适 300-800' : 'Comfort',
                        size: ZBaseButtonSize.sm,
                        type: ZBaseButtonType.secondary,
                        onPressed: () => setState(
                          () => _priceRange = const RangeValues(300, 800),
                        ),
                      ),
                      ZBaseButton(
                        label: isZh ? '高端 800-1500' : 'Luxury',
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
          DemoSection(
            title: isZh ? '重合滑块方向识别' : 'Overlapping Thumb Resolution',
            description: isZh
                ? '两滑块重合在 500 时，向右拖动激活上限，向左拖动激活下限'
                : 'At midpoint overlap, drag right for upper thumb or left for lower thumb',
            child: _card(
              context,
              Column(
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
                      label: isZh ? '重置为重合态 (500/500)' : 'Reset Overlap',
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
          DemoSection(
            title: isZh ? '连续滑动与松手提交监听' : 'Continuous Drag & onChangeEnd',
            description: isZh
                ? '拖动过程实时更新，松手后通过 onChangeEnd 触发列表请求'
                : 'Distinguish live preview from final committed value',
            child: _card(
              context,
              Column(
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
                    isZh
                        ? '实时值：${_smoothVal.round()} · 已提交：${_committedVal.round()}'
                        : 'Live: ${_smoothVal.round()} · Committed: ${_committedVal.round()}',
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
          DemoSection(
            title: isZh ? '出发时段格式化与禁用态' : 'Time Formatting & Disabled',
            description: isZh
                ? '通过 valueFormatter 输出 08:00 - 20:00 格式，并展示 disabled 样式'
                : 'Custom hour formatter and disabled sliders',
            child: _card(
              context,
              Column(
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
          DemoSection(
            title: isZh ? '与 ZForm 差旅预算校验联动' : 'ZForm Budget Validation',
            description: isZh
                ? '预算低于差标下限时显示错误提示并拦截提交'
                : 'Validates minimum threshold inside ZForm',
            child: ZForm(
              controller: _formController,
              child: _card(
                context,
                Column(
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
                          ? (isZh ? '酒店预算需 ≥ ¥350' : 'Min budget ¥350')
                          : null,
                      onChanged: (v) => setState(() => _formBudget = v),
                    ),
                    const SizedBox(height: ZSpacing.s3),
                    ZBaseButton(
                      label: isZh ? '提交预算' : 'Submit Budget',
                      onPressed: () {
                        if (_formController.validate()) {
                          showZToast(context, isZh ? '预算校验通过' : 'Valid!');
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
