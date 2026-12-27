import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../l10n/z_showcase_strings.dart';
import '../widgets/z_showcase_section.dart';

/// Shared stateful showcase for `ZFilterChip` and `ZFilterChipGroup`.
class ZFilterChipShowcase extends StatefulWidget {
  const ZFilterChipShowcase({super.key});

  @override
  State<ZFilterChipShowcase> createState() => _ZFilterChipShowcaseState();
}

class _ZFilterChipShowcaseState extends State<ZFilterChipShowcase> {
  bool _basicA = true;
  bool _basicB = false;
  bool _iconCompliant = true;
  bool _iconWarning = false;

  static const _singleOptions = ['全部', '快车', '专车', '出租车'];
  String _selectedSingle = _singleOptions.first;

  static const _multiOptions = ['可开发票', '免费退改', '含早', '靠近地铁', '极速确认'];
  final Set<String> _selectedMulti = {'可开发票', '靠近地铁'};

  static const _slots = ['06:00-12:00', '12:00-18:00', '18:00-24:00'];
  String? _selectedSlot = '06:00-12:00';
  String _sortBy = '综合排序';
  bool _directOnly = true;
  bool _refundableOnly = false;

  int get _comboCount =>
      (_selectedSlot == null ? 0 : 1) +
      (_directOnly ? 1 : 0) +
      (_refundableOnly ? 1 : 0);

  void _resetCombo() {
    setState(() {
      _selectedSlot = null;
      _sortBy = '综合排序';
      _directOnly = false;
      _refundableOnly = false;
    });
    showZToast(context, '已重置全部筛选条件');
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
          title: s.pick('基础用法', 'Basic Usage'),
          description: s.pick(
            '选中态自动切换为主色实底白字并显示右下角对勾角标',
            'Selected chips switch to primary fill with a corner check badge',
          ),
          child: Wrap(
            spacing: ZSpacing.s2,
            runSpacing: ZSpacing.s2,
            children: [
              ZFilterChip(
                label: '差规标准',
                selected: _basicA,
                onTap: () => setState(() => _basicA = !_basicA),
              ),
              ZFilterChip(
                label: '商旅精选',
                selected: _basicB,
                onTap: () => setState(() => _basicB = !_basicB),
              ),
            ],
          ),
        ),
        ZShowcaseSection(
          title: s.pick('带图标与自定义图标色', 'Icons & Custom Color'),
          description: s.pick(
            '支持前置 icon 与按选中态动态切换 iconColor',
            'Pair icons with state-aware iconColor overrides',
          ),
          child: Wrap(
            spacing: ZSpacing.s2,
            runSpacing: ZSpacing.s2,
            children: [
              ZFilterChip(
                label: '合规认证',
                selected: _iconCompliant,
                icon: const Icon(Icons.verified_outlined),
                onTap: () => setState(() => _iconCompliant = !_iconCompliant),
              ),
              ZFilterChip(
                label: '需审批',
                selected: _iconWarning,
                icon: const Icon(Icons.schedule_outlined),
                iconColor: _iconWarning ? t.onPrimary : t.warning,
                onTap: () => setState(() => _iconWarning = !_iconWarning),
              ),
            ],
          ),
        ),
        ZShowcaseSection(
          title: s.pick('单选组', 'Single Select'),
          description: s.pick(
            '互斥切换车型筛选条件，始终保留一个激活选项',
            'Mutually exclusive selection for vehicle categories',
          ),
          child: ZFilterChipGroup<String>(
            multiSelect: false,
            allowDeselect: false,
            values: {_selectedSingle},
            options: [
              for (final option in _singleOptions)
                ZFilterChipOption(value: option, label: option),
            ],
            onChanged: (next) {
              if (next.isNotEmpty) {
                setState(() => _selectedSingle = next.first);
              }
            },
          ),
        ),
        ZShowcaseSection(
          title: s.pick(
            '多选组（已选 ${_selectedMulti.length} 项）',
            'Multi Select (${_selectedMulti.length} selected)',
          ),
          description: s.pick(
            '支持自由多选与下方实时选中项汇总',
            'Toggle multiple options with a live summary readout',
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ZFilterChipGroup<String>(
                values: _selectedMulti,
                options: [
                  for (final option in _multiOptions)
                    ZFilterChipOption(value: option, label: option),
                ],
                onChanged: (next) => setState(() {
                  _selectedMulti
                    ..clear()
                    ..addAll(next);
                }),
              ),
              const SizedBox(height: ZSpacing.s3),
              Text(
                _selectedMulti.isEmpty
                    ? '当前未选择任何筛选条件'
                    : '当前已选：${_selectedMulti.join('、')}',
                textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                style: ZTextStyles.caption.copyWith(color: t.textSecondary),
              ),
            ],
          ),
        ),
        ZShowcaseSection(
          title: s.pick('带计数与一键重置工具栏', 'Count & Reset Toolbar'),
          description: s.pick(
            '在多选组顶部提供当前生效条件数与“清空条件”快捷操作',
            'Show active filter count alongside a quick clear action',
          ),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      s.pick('已启用筛选', 'Active filters'),
                      textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                      style: ZTextStyles.body.copyWith(
                        color: t.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: ZSpacing.s2),
                    ZTag(
                      label: '$_comboCount',
                      color: _comboCount > 0
                          ? ZTagColor.primary
                          : ZTagColor.defaultColor,
                      variant: ZTagVariant.soft,
                      size: ZTagSize.sm,
                    ),
                    const Spacer(),
                    ZBaseButton(
                      label: '清空条件',
                      size: ZBaseButtonSize.sm,
                      variant: ZBaseButtonVariant.text,
                      disabled: _comboCount == 0 && _sortBy == '综合排序',
                      onPressed: _resetCombo,
                    ),
                  ],
                ),
                const SizedBox(height: ZSpacing.s2),
                Wrap(
                  spacing: ZSpacing.s2,
                  runSpacing: ZSpacing.s2,
                  children: [
                    ZFilterChip(
                      label: '仅看直飞',
                      selected: _directOnly,
                      onTap: () => setState(() => _directOnly = !_directOnly),
                    ),
                    ZFilterChip(
                      label: '免费改签',
                      selected: _refundableOnly,
                      onTap: () => setState(
                        () => _refundableOnly = !_refundableOnly,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('商旅综合筛选面板组合', 'Combined Travel Filter Panel'),
          description: s.pick(
            '模拟机票/高铁列表页的出发时段可取消单选与排序组合',
            'Combine toggleable departure slots with single-select sorting',
          ),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.pick('出发时段（再次点击可取消）', 'Departure Slot'),
                  textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                  style: ZTextStyles.caption.copyWith(
                    color: t.textSecondary,
                  ),
                ),
                const SizedBox(height: ZSpacing.s2),
                Wrap(
                  spacing: ZSpacing.s2,
                  runSpacing: ZSpacing.s2,
                  children: [
                    for (final slot in _slots)
                      ZFilterChip(
                        label: slot,
                        selected: _selectedSlot == slot,
                        onTap: () => setState(() {
                          _selectedSlot = _selectedSlot == slot ? null : slot;
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: ZSpacing.s3),
                Text(
                  s.pick('排序方式', 'Sort By'),
                  textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                  style: ZTextStyles.caption.copyWith(
                    color: t.textSecondary,
                  ),
                ),
                const SizedBox(height: ZSpacing.s2),
                Wrap(
                  spacing: ZSpacing.s2,
                  runSpacing: ZSpacing.s2,
                  children: [
                    for (final opt in ['综合排序', '价格最低', '出发最早', '历时最短'])
                      ZFilterChip(
                        label: opt,
                        selected: _sortBy == opt,
                        onTap: () => setState(() => _sortBy = opt),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
