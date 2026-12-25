import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// Stepper 步进器演示页（6 组示例：基础/小数、圆形与禁用、边界/长按、加购显隐、ZForm 校验、酒店计价组合）。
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
  double _distance = 1.5;
  double _roundCount = 1;
  double _limitedCount = 2;
  double _addonCount = 0;
  double _formRooms = 1;
  double _nightCount = 2;
  double _breakfastCount = 2;

  final ZFormController _formController = ZFormController();

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    final totalPrice = (_nightCount * 480 + _breakfastCount * 58).round();

    return DemoPageScaffold(
      title: isZh ? 'Stepper 步进器' : 'Stepper',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '基础与小数步进' : 'Basic & Decimal Step',
            description: isZh
                ? '内置整数缩放计算消除浮点漂移，支持直接输入与键盘方向键步进'
                : 'Scaled decimal arithmetic prevents float drift with inline edit and arrow keys',
            child: ZFormGroup(
              children: [
                ZFormRow(
                  label: isZh ? '入住人数' : 'Guests',
                  trailing: ZStepper(
                    value: _guests,
                    min: 1,
                    max: 8,
                    onChanged: (v) => setState(() => _guests = v),
                  ),
                ),
                ZFormRow(
                  label: isZh ? '报销里程（百公里）' : 'Distance (100km)',
                  showDivider: false,
                  trailing: ZStepper(
                    value: _distance,
                    min: 0,
                    max: 10,
                    step: 0.5,
                    decimalLength: 1,
                    onChanged: (v) => setState(() => _distance = v),
                  ),
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '圆形样式与禁用态' : 'Round Theme & Disabled States',
            description: isZh
                ? 'round 样式适配轻盈加购场景；支持整体禁用、禁止输入及单侧按钮锁定'
                : 'Round theme for add-ons, plus disabled, disableInput, and single-side locks',
            child: ZFormGroup(
              children: [
                ZFormRow(
                  label: isZh ? '圆形样式（禁输入）' : 'Round (no input)',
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
                  label: isZh ? '禁用减号按钮' : 'Disable minus',
                  trailing: ZStepper(
                    value: _limitedCount,
                    min: 0,
                    max: 5,
                    disableMinus: true,
                    onChanged: (v) => setState(() => _limitedCount = v),
                  ),
                ),
                ZFormRow(
                  label: isZh ? '整体禁用态' : 'Disabled',
                  showDivider: false,
                  trailing: const ZStepper(value: 3, disabled: true),
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '边界限制与长按连加' : 'Bounds & Long-press Repeat',
            description: isZh
                ? '按住加减号约 450ms 后自动连续步进，到达 [min, max] 自动停用对应按钮'
                : 'Hold +/- to repeat automatically; stops cleanly at [min, max]',
            child: ZFormGroup(
              children: [
                ZFormRow(
                  label: isZh ? '范围 [1, 5]' : 'Range [1, 5]',
                  helperText: isZh
                      ? '当前：${_limitedCount.round()} 件'
                      : 'Current: ${_limitedCount.round()}',
                  showDivider: false,
                  trailing: ZStepper(
                    value: _limitedCount,
                    min: 1,
                    max: 5,
                    longPress: true,
                    onChanged: (v) => setState(() => _limitedCount = v),
                  ),
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '加购单侧显隐模式' : 'Dynamic Add-on Control',
            description: isZh
                ? '数量为 0 时仅显示圆形加号，添加后展开减号与数值'
                : 'Show only the plus button when count is 0, then expand minus and value',
            child: ZFormGroup(
              children: [
                ZFormRow(
                  label: isZh ? '接送机加急服务' : 'Priority Pickup',
                  helperText: isZh ? '¥30 / 次' : '¥30 / trip',
                  showDivider: false,
                  trailing: ZStepper(
                    value: _addonCount,
                    min: 0,
                    max: 3,
                    theme: ZStepperTheme.round,
                    showMinus: _addonCount > 0,
                    disableInput: true,
                    onChanged: (v) => setState(() => _addonCount = v),
                  ),
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '与 ZForm 统一校验联动' : 'ZForm Validation',
            description: isZh
                ? '接入 name / validator 后随表单提交统一校验与重置'
                : 'Validates and resets with the enclosing ZForm controller',
            child: ZForm(
              controller: _formController,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ZFormGroup(
                    children: [
                      ZFormRow(
                        label: isZh ? '团队预订间数' : 'Group Rooms',
                        helperText: isZh ? '至少预订 2 间' : 'Minimum 2 rooms',
                        showDivider: false,
                        trailing: ZStepper(
                          name: 'group_rooms',
                          value: _formRooms,
                          min: 1,
                          max: 10,
                          validator: (v) => (v ?? 0) < 2
                              ? (isZh ? '团队预订至少 2 间' : 'At least 2 rooms')
                              : null,
                          onChanged: (v) => setState(() => _formRooms = v),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: ZSpacing.s3),
                  Row(
                    children: [
                      Expanded(
                        child: ZBaseButton(
                          label: isZh ? '重置' : 'Reset',
                          type: ZBaseButtonType.secondary,
                          onPressed: () {
                            setState(() => _formRooms = 1);
                            _formController.reset();
                          },
                        ),
                      ),
                      const SizedBox(width: ZSpacing.s2),
                      Expanded(
                        child: ZBaseButton(
                          label: isZh ? '校验提交' : 'Validate',
                          onPressed: () {
                            if (_formController.validate()) {
                              showZToast(
                                context,
                                isZh ? '校验通过' : 'Validation passed',
                              );
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '商旅酒店房费与早餐实时计价' : 'Hotel Price Calculator',
            description: isZh
                ? '组合多个步进器并实时汇总等宽数字金额'
                : 'Combine multiple steppers with tabular-figures total pricing',
            child: ZFormGroup(
              children: [
                ZFormRow(
                  label: isZh ? '入住晚数' : 'Nights',
                  helperText: isZh ? '¥480 / 晚' : '¥480 / night',
                  trailing: ZStepper(
                    value: _nightCount,
                    min: 1,
                    max: 14,
                    onChanged: (v) => setState(() => _nightCount = v),
                  ),
                ),
                ZFormRow(
                  label: isZh ? '双早加购' : 'Breakfast',
                  helperText: isZh ? '¥58 / 份' : '¥58 / meal',
                  trailing: ZStepper(
                    value: _breakfastCount,
                    min: 0,
                    max: 10,
                    theme: ZStepperTheme.round,
                    disableInput: true,
                    onChanged: (v) => setState(() => _breakfastCount = v),
                  ),
                ),
                ZFormRow(
                  label: isZh ? '预估合计' : 'Estimated Total',
                  showDivider: false,
                  trailing: Text(
                    '¥$totalPrice',
                    textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                    style: ZTextStyles.pageTitle.copyWith(
                      color: t.price,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
