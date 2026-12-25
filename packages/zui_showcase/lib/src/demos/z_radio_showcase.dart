import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../l10n/z_showcase_strings.dart';
import '../widgets/z_showcase_section.dart';

/// Shared stateful showcase for `ZRadio` and `ZRadioGroup`.
class ZRadioShowcase extends StatefulWidget {
  const ZRadioShowcase({super.key});

  static const Key seatReadoutKey = Key('z_radio_showcase_seat_readout');

  @override
  State<ZRadioShowcase> createState() => _ZRadioShowcaseState();
}

class _ZRadioShowcaseState extends State<ZRadioShowcase> {
  String _seat = 'second';
  String _billing = 'corp';
  String? _controlledPriority = 'normal';
  String _package = 'flex';
  String _cardChoice = 'morning';

  String _seatLabel(ZShowcaseStrings s, String seat) => switch (seat) {
        'second' => s.pick('二等座', 'Second Class'),
        'first' => s.pick('一等座', 'First Class'),
        'business' => s.pick('商务座', 'Business Class'),
        _ => seat,
      };

  Widget _selectableCard({
    required BuildContext context,
    required String value,
    required String title,
    required String desc,
    required String price,
  }) {
    final t = context.zTokens;
    final selected = _cardChoice == value;
    return GestureDetector(
      onTap: () => setState(() => _cardChoice = value),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: selected ? t.primary.withValues(alpha: 0.06) : t.surface,
          borderRadius: const BorderRadius.all(Radius.circular(ZRadius.lg)),
          border: Border.all(
            color: selected ? t.primary : t.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ZSpacing.s3,
            vertical: ZSpacing.s2,
          ),
          child: Row(
            children: [
              Expanded(
                child: ZRadio<String>(
                  value: value,
                  groupValue: _cardChoice,
                  label: title,
                  description: desc,
                  onChanged: (v) => setState(() => _cardChoice = v),
                ),
              ),
              Text(
                price,
                textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                style: ZTextStyles.body.copyWith(
                  color: selected ? t.primary : t.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final s = ZShowcaseStrings.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ZShowcaseSection(
          title: s.pick('横向单选组', 'Horizontal Group'),
          description: s.pick(
            '适合选项简短且数量较少的席别或排序选择',
            'Ideal for compact inline seat or sort choices',
          ),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ZRadioGroup<String>(
                  value: _seat,
                  direction: Axis.horizontal,
                  spacing: ZSpacing.s4,
                  options: [
                    ZRadioOption<String>(
                      value: 'second',
                      label: _seatLabel(s, 'second'),
                    ),
                    ZRadioOption<String>(
                      value: 'first',
                      label: _seatLabel(s, 'first'),
                    ),
                    ZRadioOption<String>(
                      value: 'business',
                      label: _seatLabel(s, 'business'),
                      disabled: true,
                    ),
                  ],
                  onChanged: (v) => setState(() => _seat = v),
                ),
                const SizedBox(height: ZSpacing.s2),
                Text(
                  s.pick(
                    '当前已选席别：${_seatLabel(s, _seat)}',
                    'Selected seat: ${_seatLabel(s, _seat)}',
                  ),
                  key: ZRadioShowcase.seatReadoutKey,
                  textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                  style: ZTextStyles.caption.copyWith(color: t.textSecondary),
                ),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('竖向单选组（带说明文案）', 'Vertical Group with Description'),
          description: s.pick(
            '每项可附带一行辅助说明，减少选择歧义',
            'Provide helper descriptions for each radio option',
          ),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: ZRadioGroup<String>(
              value: _billing,
              options: [
                ZRadioOption<String>(
                  value: 'corp',
                  label: s.pick('企业公对公月结', 'Corporate Monthly Billing'),
                  description: s.pick(
                    '符合差标免垫付，自动归集发票',
                    'No out-of-pocket cost; invoices auto-collected',
                  ),
                ),
                ZRadioOption<String>(
                  value: 'personal',
                  label: s.pick('个人垫付后报销', 'Personal Pay & Reimburse'),
                  description: s.pick(
                    '行程结束后在报销中心发起申请',
                    'Submit expense claims after your trip',
                  ),
                ),
                ZRadioOption<String>(
                  value: 'split',
                  label: s.pick('差标内公付 + 超标个人补差', 'Split Billing'),
                  description: s.pick(
                    '需直属主管二次确认后出票',
                    'Requires manager approval before ticketing',
                  ),
                ),
              ],
              onChanged: (v) => setState(() => _billing = v),
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('受控状态与外部切换/重置', 'Controlled Switch & Reset'),
          description: s.pick(
            '通过外部按钮直接修改或清空当前选中值（支持未选态）',
            'Drive value externally including clearing back to unselected',
          ),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ZRadioGroup<String>(
                  value: _controlledPriority,
                  direction: Axis.horizontal,
                  spacing: ZSpacing.s4,
                  options: [
                    ZRadioOption<String>(
                      value: 'low',
                      label: s.pick('常规', 'Standard'),
                    ),
                    ZRadioOption<String>(
                      value: 'normal',
                      label: s.pick('优先', 'Priority'),
                    ),
                    ZRadioOption<String>(
                      value: 'urgent',
                      label: s.pick('加急', 'Urgent'),
                    ),
                  ],
                  onChanged: (v) => setState(() => _controlledPriority = v),
                ),
                const SizedBox(height: ZSpacing.s3),
                Wrap(
                  spacing: ZSpacing.s2,
                  runSpacing: ZSpacing.s2,
                  children: [
                    ZBaseButton(
                      label: s.pick('切为加急', 'Set Urgent'),
                      size: ZBaseButtonSize.sm,
                      variant: ZBaseButtonVariant.outlined,
                      color: ZBaseButtonColor.primary,
                      onPressed: () =>
                          setState(() => _controlledPriority = 'urgent'),
                    ),
                    ZBaseButton(
                      label: s.pick('清空选择', 'Clear'),
                      size: ZBaseButtonSize.sm,
                      variant: ZBaseButtonVariant.outlined,
                      onPressed: () =>
                          setState(() => _controlledPriority = null),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('局部禁用与整组禁用', 'Partial & Group Disabled'),
          description: s.pick(
            '整组设置禁用后保持只读高亮显示',
            'Freeze the entire group while preserving current selection',
          ),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: ZRadioGroup<String>(
              value: 'standard',
              disabled: true,
              options: [
                ZRadioOption<String>(
                  value: 'standard',
                  label: s.pick(
                    '标准审批流（公司默认）',
                    'Standard Approval (Default)',
                  ),
                ),
                ZRadioOption<String>(
                  value: 'fast',
                  label: s.pick(
                    '绿色通道（需行政总监授权）',
                    'Fast Track (Director Required)',
                  ),
                ),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('自定义选项内容（labelWidget）', 'Custom Option Label'),
          description: s.pick(
            '结合 ZTag 展示“推荐”或退改政策角标',
            'Compose tags and highlights inside individual ZRadio items',
          ),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ZRadio<String>(
                  value: 'saver',
                  groupValue: _package,
                  description: s.pick(
                    '起飞前 24 小时以上改签收 20% 手续费',
                    '20% change fee more than 24h before departure',
                  ),
                  labelWidget: Wrap(
                    spacing: ZSpacing.s2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(s.pick('特惠经济舱', 'Economy Saver')),
                      ZTag(
                        label: s.pick('最低价', 'Lowest'),
                        color: ZTagColor.warning,
                        variant: ZTagVariant.soft,
                        size: ZTagSize.sm,
                      ),
                    ],
                  ),
                  onChanged: (v) => setState(() => _package = v),
                ),
                const SizedBox(height: ZSpacing.s2),
                ZRadio<String>(
                  value: 'flex',
                  groupValue: _package,
                  description: s.pick(
                    '免费改签 1 次，含 20kg 托运行李额',
                    '1 free change + 20kg checked baggage included',
                  ),
                  labelWidget: Wrap(
                    spacing: ZSpacing.s2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(s.pick('随心飞退改包', 'Flex Change Bundle')),
                      ZTag(
                        label: s.pick('推荐', 'Recommended'),
                        color: ZTagColor.success,
                        variant: ZTagVariant.soft,
                        size: ZTagSize.sm,
                      ),
                    ],
                  ),
                  onChanged: (v) => setState(() => _package = v),
                ),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('独立单选卡片组合', 'Selectable Card Group'),
          description: s.pick(
            '点击整张卡片即可选中对应班次方案，高亮边框与价格同步联动',
            'Wrap individual ZRadio items into tappable price cards',
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _selectableCard(
                context: context,
                value: 'morning',
                title: s.pick('08:30 早班高铁', '08:30 Morning Express'),
                desc: s.pick('G1372 · 历时 4h18m', 'G1372 · 4h 18m'),
                price: '¥553',
              ),
              const SizedBox(height: ZSpacing.s2),
              _selectableCard(
                context: context,
                value: 'noon',
                title: s.pick('13:00 午间直达', '13:00 Midday Direct'),
                desc: s.pick('G18 · 历时 4h05m', 'G18 · 4h 05m'),
                price: '¥626',
              ),
            ],
          ),
        ),
      ],
    );
  }
}
