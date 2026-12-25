import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../l10n/z_showcase_strings.dart';
import '../widgets/z_showcase_section.dart';

/// Shared stateful showcase for `ZCheckbox` and `ZCheckboxGroup`.
class ZCheckboxShowcase extends StatefulWidget {
  const ZCheckboxShowcase({super.key});

  static const Key cityCountTagKey = Key('z_checkbox_showcase_city_count');
  static const Key filterReadoutKey = Key('z_checkbox_showcase_filter_readout');

  @override
  State<ZCheckboxShowcase> createState() => _ZCheckboxShowcaseState();
}

class _ZCheckboxShowcaseState extends State<ZCheckboxShowcase> {
  static const List<String> _allCities = <String>[
    'hangzhou',
    'shanghai',
    'beijing',
    'shenzhen',
  ];

  bool _agreed = true;
  bool _partialIndeterminate = true;
  bool _partialChecked = false;
  Set<String> _selectedCities = <String>{'hangzhou', 'shanghai'};
  Set<String> _shapePrefs = <String>{'invoice', 'refund'};
  Set<String> _dirTags = <String>{'direct'};
  Set<String> _addonServices = <String>{'insurance'};

  String _cityLabel(ZShowcaseStrings s, String city) => switch (city) {
        'hangzhou' => s.pick('杭州', 'Hangzhou'),
        'shanghai' => s.pick('上海', 'Shanghai'),
        'beijing' => s.pick('北京', 'Beijing'),
        'shenzhen' => s.pick('深圳', 'Shenzhen'),
        _ => city,
      };

  String _filterLabel(ZShowcaseStrings s, String tag) => switch (tag) {
        'direct' => s.pick('仅看直飞', 'Direct Only'),
        'morning' => s.pick('上午出发', 'Morning'),
        'meal' => s.pick('含餐食', 'Meal Included'),
        _ => tag,
      };

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final s = ZShowcaseStrings.of(context);

    final allChecked = _selectedCities.length == _allCities.length;
    final indeterminate = _selectedCities.isNotEmpty &&
        _selectedCities.length < _allCities.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ZShowcaseSection(
          title: s.pick('基础与半选/禁用态', 'Basic, Indeterminate & Disabled'),
          description: s.pick(
            '展示选中、半选、未选禁用及已选禁用四种状态',
            'Checked, indeterminate, unchecked disabled and checked disabled',
          ),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ZCheckbox(
                  value: _agreed,
                  label: s.pick(
                    '同意企业差旅政策与报销授权',
                    'Agree to corporate travel policy',
                  ),
                  description: s.pick(
                    '提交订单时将自动校验差标',
                    'Policy compliance is checked automatically on submit',
                  ),
                  onChanged: (v) => setState(() => _agreed = v),
                ),
                const SizedBox(height: ZSpacing.s2),
                ZCheckbox(
                  value: _partialChecked,
                  indeterminate: _partialIndeterminate,
                  label: s.pick('半选状态（可点击切换）', 'Indeterminate (tap to cycle)'),
                  onChanged: (_) {
                    setState(() {
                      if (_partialIndeterminate) {
                        _partialIndeterminate = false;
                        _partialChecked = true;
                      } else if (_partialChecked) {
                        _partialChecked = false;
                      } else {
                        _partialIndeterminate = true;
                      }
                    });
                  },
                ),
                const SizedBox(height: ZSpacing.s2),
                ZCheckbox(
                  value: false,
                  disabled: true,
                  label: s.pick('未选禁用', 'Unchecked Disabled'),
                ),
                const SizedBox(height: ZSpacing.s2),
                ZCheckbox(
                  value: true,
                  disabled: true,
                  label: s.pick('已选禁用', 'Checked Disabled'),
                ),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('全选与半选联动（Check All）', 'Check All Linkage'),
          description: s.pick(
            '经典全选模式，点击“全选常用出差城市”一键切换全部子项',
            'Classic select-all checkbox driving a ZCheckboxGroup',
          ),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: ZCheckbox(
                        value: allChecked,
                        indeterminate: indeterminate,
                        label: s.pick('全选常用出差城市', 'Select All Travel Cities'),
                        onChanged: (_) {
                          setState(() {
                            if (allChecked) {
                              _selectedCities = <String>{};
                            } else {
                              _selectedCities = Set<String>.from(_allCities);
                            }
                          });
                        },
                      ),
                    ),
                    ZTag(
                      key: ZCheckboxShowcase.cityCountTagKey,
                      label: '${_selectedCities.length}/${_allCities.length}',
                      color: ZTagColor.primary,
                      variant: ZTagVariant.soft,
                      size: ZTagSize.sm,
                    ),
                  ],
                ),
                Divider(height: ZSpacing.s4, color: t.border),
                ZCheckboxGroup<String>(
                  values: _selectedCities,
                  direction: Axis.horizontal,
                  spacing: ZSpacing.s4,
                  options: [
                    for (final city in _allCities)
                      ZCheckboxOption<String>(
                        value: city,
                        label: _cityLabel(s, city),
                      ),
                  ],
                  onChanged: (next) => setState(() => _selectedCities = next),
                ),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('形状对比（方形 vs 圆形）', 'Shapes (Rounded vs Circle)'),
          description: s.pick(
            '默认圆角方形，也支持移动端常见的圆形勾选框',
            'Compare rounded square and circle checkbox shapes',
          ),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ZCheckboxGroup<String>(
                  values: _shapePrefs,
                  shape: ZCheckboxShape.circle,
                  direction: Axis.horizontal,
                  spacing: ZSpacing.s4,
                  options: [
                    ZCheckboxOption<String>(
                      value: 'invoice',
                      label: s.pick('电子发票', 'E-Invoice'),
                    ),
                    ZCheckboxOption<String>(
                      value: 'refund',
                      label: s.pick('可退改优先', 'Refundable'),
                    ),
                    ZCheckboxOption<String>(
                      value: 'quiet',
                      label: s.pick('静音车厢', 'Quiet Car'),
                    ),
                  ],
                  onChanged: (next) => setState(() => _shapePrefs = next),
                ),
                const SizedBox(height: ZSpacing.s3),
                ZCheckboxGroup<String>(
                  values: _shapePrefs,
                  shape: ZCheckboxShape.rounded,
                  direction: Axis.horizontal,
                  spacing: ZSpacing.s4,
                  options: [
                    ZCheckboxOption<String>(
                      value: 'invoice',
                      label: s.pick('电子发票', 'E-Invoice'),
                    ),
                    ZCheckboxOption<String>(
                      value: 'refund',
                      label: s.pick('可退改优先', 'Refundable'),
                    ),
                    ZCheckboxOption<String>(
                      value: 'quiet',
                      label: s.pick('静音车厢', 'Quiet Car'),
                    ),
                  ],
                  onChanged: (next) => setState(() => _shapePrefs = next),
                ),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('横向与竖向复选框组', 'Horizontal & Vertical Groups'),
          description: s.pick(
            '切换排列方向并支持最多选择数量限制（最多 2 项）',
            'Switch layout direction and enforce a max selection limit (max 2)',
          ),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ZCheckboxGroup<String>(
                  values: _dirTags,
                  max: 2,
                  onExceedMax: () => showZToast(
                    context,
                    s.pick('最多只能选择 2 项', 'You can select up to 2 items'),
                  ),
                  direction: Axis.horizontal,
                  spacing: ZSpacing.s4,
                  options: [
                    ZCheckboxOption<String>(
                      value: 'direct',
                      label: _filterLabel(s, 'direct'),
                    ),
                    ZCheckboxOption<String>(
                      value: 'morning',
                      label: _filterLabel(s, 'morning'),
                    ),
                    ZCheckboxOption<String>(
                      value: 'meal',
                      label: _filterLabel(s, 'meal'),
                    ),
                  ],
                  onChanged: (next) => setState(() => _dirTags = next),
                ),
                const SizedBox(height: ZSpacing.s2),
                Text(
                  _dirTags.isEmpty
                      ? s.pick('当前未勾选任何筛选条件', 'No filters selected')
                      : s.pick(
                          '当前已选：${_dirTags.map((e) => _filterLabel(s, e)).join('、')}',
                          'Selected: ${_dirTags.map((e) => _filterLabel(s, e)).join(', ')}',
                        ),
                  key: ZCheckboxShowcase.filterReadoutKey,
                  textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                  style: ZTextStyles.caption.copyWith(color: t.textSecondary),
                ),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('局部选项禁用与整组禁用', 'Partial & Group Disabled'),
          description: s.pick(
            '可只锁定部分无权限选项，或直接通过组级禁用冻结全部选项',
            'Disable individual options or the entire group',
          ),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: ZCheckboxGroup<String>(
              values: const <String>{'basic'},
              options: [
                ZCheckboxOption<String>(
                  value: 'basic',
                  label: s.pick('基础行程险（必含）', 'Basic Trip Insurance (Included)'),
                ),
                ZCheckboxOption<String>(
                  value: 'vip',
                  label: s.pick('贵宾候车室（暂无权限）', 'VIP Lounge (Unavailable)'),
                  disabled: true,
                ),
              ],
              disabled: true,
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('自定义标签插槽（labelWidget）', 'Custom Label Slot'),
          description: s.pick(
            '在勾选框右侧自由组合 ZTag 角标、价格说明等富文本内容',
            'Compose tags and pricing next to checkboxes with labelWidget',
          ),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ZCheckbox(
                  value: _addonServices.contains('insurance'),
                  description: s.pick(
                    '最高赔付 ¥1,200，航班延误自动理赔',
                    'Up to ¥1,200 payout with automatic delay claims',
                  ),
                  labelWidget: Wrap(
                    spacing: ZSpacing.s2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(s.pick('航意延误险', 'Flight Delay Insurance')),
                      ZTag(
                        label: s.pick('推荐', 'Recommended'),
                        color: ZTagColor.success,
                        variant: ZTagVariant.soft,
                        size: ZTagSize.sm,
                      ),
                      const ZTag(
                        label: '+¥30',
                        color: ZTagColor.warning,
                        variant: ZTagVariant.outlined,
                        size: ZTagSize.sm,
                      ),
                    ],
                  ),
                  onChanged: (v) {
                    setState(() {
                      final next = Set<String>.from(_addonServices);
                      v ? next.add('insurance') : next.remove('insurance');
                      _addonServices = next;
                    });
                  },
                ),
                const SizedBox(height: ZSpacing.s2),
                ZCheckbox(
                  value: _addonServices.contains('lounge'),
                  description: s.pick(
                    '覆盖全国 42 座重点枢纽机场及高铁站',
                    'Access across 42 major airport and rail hubs',
                  ),
                  labelWidget: Wrap(
                    spacing: ZSpacing.s2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(s.pick('快速安检与休息室', 'Fast-Track & Lounge')),
                      const ZTag(
                        label: '+¥68',
                        color: ZTagColor.defaultColor,
                        variant: ZTagVariant.soft,
                        size: ZTagSize.sm,
                      ),
                    ],
                  ),
                  onChanged: (v) {
                    setState(() {
                      final next = Set<String>.from(_addonServices);
                      v ? next.add('lounge') : next.remove('lounge');
                      _addonServices = next;
                    });
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
