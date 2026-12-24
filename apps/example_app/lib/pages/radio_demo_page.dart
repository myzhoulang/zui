import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// Radio 单选框独立演示页（覆盖横向、竖向说明、受控切换/重置、禁用、自定义插槽与卡片组合）。
class RadioDemoPage extends StatefulWidget {
  const RadioDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  State<RadioDemoPage> createState() => _RadioDemoPageState();
}

class _RadioDemoPageState extends State<RadioDemoPage> {
  String _seat = 'second';
  String _billing = 'corp';
  String? _controlledPriority = 'normal';
  String _package = 'flex';
  String _cardChoice = 'morning';

  static const _seatNames = {
    'second': '二等座',
    'first': '一等座',
    'business': '商务座',
  };

  Widget _card(BuildContext context, Widget child) {
    final t = context.zTokens;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: const BorderRadius.all(Radius.circular(ZRadius.lg)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(ZSpacing.s4),
        child: child,
      ),
    );
  }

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
    final isZh = Localizations.localeOf(context).languageCode == 'zh';

    return DemoPageScaffold(
      title: isZh ? 'Radio 单选框' : 'Radio',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '横向单选组' : 'Horizontal Group',
            description: isZh
                ? '适合选项简短且数量较少的席别或排序选择'
                : 'Ideal for compact inline seat or sort choices',
            child: _card(
              context,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ZRadioGroup<String>(
                    value: _seat,
                    direction: Axis.horizontal,
                    spacing: ZSpacing.s4,
                    options: const [
                      ZRadioOption(value: 'second', label: '二等座'),
                      ZRadioOption(value: 'first', label: '一等座'),
                      ZRadioOption(
                        value: 'business',
                        label: '商务座',
                        disabled: true,
                      ),
                    ],
                    onChanged: (v) => setState(() => _seat = v),
                  ),
                  const SizedBox(height: ZSpacing.s2),
                  Text(
                    '当前已选席别：${_seatNames[_seat] ?? _seat}',
                    textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                    style: ZTextStyles.caption.copyWith(color: t.textSecondary),
                  ),
                ],
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '竖向单选组（带说明文案）' : 'Vertical Group with Description',
            description: isZh
                ? '每项可附带一行辅助说明，减少选择歧义'
                : 'Provide helper descriptions for each radio option',
            child: _card(
              context,
              ZRadioGroup<String>(
                value: _billing,
                options: const [
                  ZRadioOption(
                    value: 'corp',
                    label: '企业公对公月结',
                    description: '符合差标免垫付，自动归集发票',
                  ),
                  ZRadioOption(
                    value: 'personal',
                    label: '个人垫付后报销',
                    description: '行程结束后在报销中心发起申请',
                  ),
                  ZRadioOption(
                    value: 'split',
                    label: '差标内公付 + 超标个人补差',
                    description: '需直属主管二次确认后出票',
                  ),
                ],
                onChanged: (v) => setState(() => _billing = v),
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '受控状态与外部切换/重置' : 'Controlled Switch & Reset',
            description: isZh
                ? '通过外部按钮直接修改或清空当前选中值（支持 null 未选态）'
                : 'Drive value externally including clearing back to null',
            child: _card(
              context,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ZRadioGroup<String>(
                    value: _controlledPriority,
                    direction: Axis.horizontal,
                    spacing: ZSpacing.s4,
                    options: const [
                      ZRadioOption(value: 'low', label: '常规'),
                      ZRadioOption(value: 'normal', label: '优先'),
                      ZRadioOption(value: 'urgent', label: '加急'),
                    ],
                    onChanged: (v) => setState(() => _controlledPriority = v),
                  ),
                  const SizedBox(height: ZSpacing.s3),
                  Wrap(
                    spacing: ZSpacing.s2,
                    runSpacing: ZSpacing.s2,
                    children: [
                      ZBaseButton(
                        label: '切为加急',
                        size: ZBaseButtonSize.sm,
                        variant: ZBaseButtonVariant.outlined,
                        color: ZBaseButtonColor.primary,
                        onPressed: () =>
                            setState(() => _controlledPriority = 'urgent'),
                      ),
                      ZBaseButton(
                        label: '清空选择',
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
          DemoSection(
            title: isZh ? '局部禁用与整组禁用' : 'Partial & Group Disabled',
            description: isZh
                ? '整组设置 disabled 后保持只读高亮显示'
                : 'Freeze the entire group while preserving current selection',
            child: _card(
              context,
              const ZRadioGroup<String>(
                value: 'standard',
                disabled: true,
                options: [
                  ZRadioOption(value: 'standard', label: '标准审批流（公司默认）'),
                  ZRadioOption(value: 'fast', label: '绿色通道（需行政总监授权）'),
                ],
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '自定义选项内容（labelWidget）' : 'Custom Option Label',
            description: isZh
                ? '结合 ZTag 展示“推荐”或退改政策角标'
                : 'Compose tags and highlights inside individual ZRadio items',
            child: _card(
              context,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ZRadio<String>(
                    value: 'saver',
                    groupValue: _package,
                    description: '起飞前 24 小时以上改签收 20% 手续费',
                    labelWidget: const Wrap(
                      spacing: ZSpacing.s2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text('特惠经济舱'),
                        ZTag(
                          label: '最低价',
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
                    description: '免费改签 1 次，含 20kg 托运行李额',
                    labelWidget: const Wrap(
                      spacing: ZSpacing.s2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text('随心飞退改包'),
                        ZTag(
                          label: '推荐',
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
          DemoSection(
            title: isZh ? '独立单选卡片组合' : 'Selectable Card Group',
            description: isZh
                ? '点击整张卡片即可选中对应班次方案，高亮边框与价格同步联动'
                : 'Wrap individual ZRadio items into tappable price cards',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _selectableCard(
                  context: context,
                  value: 'morning',
                  title: '08:30 早班高铁',
                  desc: 'G1372 · 历时 4h18m',
                  price: '¥553',
                ),
                const SizedBox(height: ZSpacing.s2),
                _selectableCard(
                  context: context,
                  value: 'noon',
                  title: '13:00 午间直达',
                  desc: 'G18 · 历时 4h05m',
                  price: '¥626',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
