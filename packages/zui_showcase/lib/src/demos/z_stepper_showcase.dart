import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../l10n/z_showcase_strings.dart';
import '../widgets/z_showcase_section.dart';

/// Shared stateful showcase for `ZStepper`.
class ZStepperShowcase extends StatefulWidget {
  const ZStepperShowcase({super.key});

  @override
  State<ZStepperShowcase> createState() => _ZStepperShowcaseState();
}

class _ZStepperShowcaseState extends State<ZStepperShowcase> {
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
    final s = ZShowcaseStrings.of(context);
    final totalPrice = (_nightCount * 480 + _breakfastCount * 58).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ZShowcaseSection(
          title: s.pick('基础与小数步进', 'Basic & Decimal Step'),
          description: s.pick(
            '内置整数缩放计算消除浮点漂移，支持直接输入与键盘方向键步进',
            'Scaled decimal arithmetic prevents float drift with inline edit and arrow keys',
          ),
          child: ZFormGroup(
            children: [
              ZFormRow(
                label: s.pick('入住人数', 'Guests'),
                trailing: ZStepper(
                  value: _guests,
                  min: 1,
                  max: 8,
                  onChanged: (v) => setState(() => _guests = v),
                ),
              ),
              ZFormRow(
                label: s.pick('报销里程（百公里）', 'Distance (100km)'),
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
        ZShowcaseSection(
          title: s.pick('圆形样式与禁用态', 'Round Theme & Disabled States'),
          description: s.pick(
            'round 样式适配轻盈加购场景；支持整体禁用、禁止输入及单侧按钮锁定',
            'Round theme for add-ons, plus disabled, disableInput, and single-side locks',
          ),
          child: ZFormGroup(
            children: [
              ZFormRow(
                label: s.pick('圆形样式（禁输入）', 'Round (no input)'),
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
                label: s.pick('禁用减号按钮', 'Disable minus'),
                trailing: ZStepper(
                  value: _limitedCount,
                  min: 0,
                  max: 5,
                  disableMinus: true,
                  onChanged: (v) => setState(() => _limitedCount = v),
                ),
              ),
              ZFormRow(
                label: s.pick('整体禁用态', 'Disabled'),
                showDivider: false,
                trailing: const ZStepper(value: 3, disabled: true),
              ),
            ],
          ),
        ),
        ZShowcaseSection(
          title: s.pick('边界限制与长按连加', 'Bounds & Long-press Repeat'),
          description: s.pick(
            '按住加减号约 450ms 后自动连续步进，到达 [min, max] 自动停用对应按钮',
            'Hold +/- to repeat automatically; stops cleanly at [min, max]',
          ),
          child: ZFormGroup(
            children: [
              ZFormRow(
                label: s.pick('范围 [1, 5]', 'Range [1, 5]'),
                helperText: s.pick(
                  '当前：${_limitedCount.round()} 件',
                  'Current: ${_limitedCount.round()}',
                ),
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
        ZShowcaseSection(
          title: s.pick('加购单侧显隐模式', 'Dynamic Add-on Control'),
          description: s.pick(
            '数量为 0 时仅显示圆形加号，添加后展开减号与数值',
            'Show only the plus button when count is 0, then expand minus and value',
          ),
          child: ZFormGroup(
            children: [
              ZFormRow(
                label: s.pick('接送机加急服务', 'Priority Pickup'),
                helperText: s.pick('¥30 / 次', '¥30 / trip'),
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
        ZShowcaseSection(
          title: s.pick('与 ZForm 统一校验联动', 'ZForm Validation'),
          description: s.pick(
            '接入 name / validator 后随表单提交统一校验与重置',
            'Validates and resets with the enclosing ZForm controller',
          ),
          child: ZForm(
            controller: _formController,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ZFormGroup(
                  children: [
                    ZFormRow(
                      label: s.pick('团队预订间数', 'Group Rooms'),
                      helperText: s.pick('至少预订 2 间', 'Minimum 2 rooms'),
                      showDivider: false,
                      trailing: ZStepper(
                        name: 'group_rooms',
                        value: _formRooms,
                        min: 1,
                        max: 10,
                        validator: (v) => (v ?? 0) < 2
                            ? s.pick('团队预订至少 2 间', 'At least 2 rooms')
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
                        label: s.pick('重置', 'Reset'),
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
                        label: s.pick('校验提交', 'Validate'),
                        onPressed: () {
                          if (_formController.validate()) {
                            showZToast(
                              context,
                              s.pick('校验通过', 'Validation passed'),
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
        ZShowcaseSection(
          title: s.pick('商旅酒店房费与早餐实时计价', 'Hotel Price Calculator'),
          description: s.pick(
            '组合多个步进器并实时汇总等宽数字金额',
            'Combine multiple steppers with tabular-figures total pricing',
          ),
          child: ZFormGroup(
            children: [
              ZFormRow(
                label: s.pick('入住晚数', 'Nights'),
                helperText: s.pick('¥480 / 晚', '¥480 / night'),
                trailing: ZStepper(
                  value: _nightCount,
                  min: 1,
                  max: 14,
                  onChanged: (v) => setState(() => _nightCount = v),
                ),
              ),
              ZFormRow(
                label: s.pick('双早加购', 'Breakfast'),
                helperText: s.pick('¥58 / 份', '¥58 / meal'),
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
                label: s.pick('预估合计', 'Estimated Total'),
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
    );
  }
}
