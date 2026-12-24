import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// Stepper 步进器演示页。
class StepperDemoPage extends StatefulWidget {
  const StepperDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  State<StepperDemoPage> createState() => _StepperDemoPageState();
}

class _StepperDemoPageState extends State<StepperDemoPage> {
  double _guests = 2;
  double _amount = 1.5;
  double _roundCount = 1;
  final ZFormController _formController = ZFormController();

  @override
  Widget build(BuildContext context) {
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    return DemoPageScaffold(
      title: isZh ? 'Stepper 步进器' : 'Stepper',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '基础与小数步进' : 'Basic & Decimal Step',
            description: isZh
                ? '内置整数缩放计算避免浮点漂移，支持直接输入与长按连加'
                : 'Scaled decimal arithmetic prevents float drift with inline edit and long-press',
            child: ZForm(
              controller: _formController,
              child: ZFormGroup(
                children: [
                  ZFormRow(
                    label: isZh ? '入住人数' : 'Guests',
                    trailing: ZStepper(
                      name: 'guests',
                      value: _guests,
                      min: 1,
                      max: 8,
                      validator: (v) =>
                          (v ?? 0) < 1 ? (isZh ? '至少 1 人' : 'Min 1') : null,
                      onChanged: (v) => setState(() => _guests = v),
                    ),
                  ),
                  ZFormRow(
                    label: isZh ? '报销里程(百公里)' : 'Distance (100km)',
                    trailing: ZStepper(
                      value: _amount,
                      min: 0,
                      max: 10,
                      step: 0.5,
                      decimalLength: 1,
                      onChanged: (v) => setState(() => _amount = v),
                    ),
                  ),
                ],
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '圆形样式与禁用态' : 'Round Theme & Disabled',
            description: isZh
                ? '适配商旅加购与餐食份数场景的 round 样式'
                : 'Compact round style for quick add-ons',
            child: ZFormGroup(
              children: [
                ZFormRow(
                  label: isZh ? '早餐份数' : 'Breakfast',
                  trailing: ZStepper(
                    value: _roundCount,
                    min: 0,
                    max: 5,
                    disableInput: true,
                    theme: ZStepperTheme.round,
                    onChanged: (v) => setState(() => _roundCount = v),
                  ),
                ),
                ZFormRow(
                  label: isZh ? '禁用态' : 'Disabled',
                  trailing: const ZStepper(value: 3, disabled: true),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
