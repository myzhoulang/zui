import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// Checkbox 复选框独立演示页（覆盖基础、半选、全选联动、形状、方向、禁用与自定义插槽）。
class CheckboxDemoPage extends StatefulWidget {
  const CheckboxDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  State<CheckboxDemoPage> createState() => _CheckboxDemoPageState();
}

class _CheckboxDemoPageState extends State<CheckboxDemoPage> {
  static const _allCities = ['hangzhou', 'shanghai', 'beijing', 'shenzhen'];
  static const _cityLabels = {
    'hangzhou': '杭州',
    'shanghai': '上海',
    'beijing': '北京',
    'shenzhen': '深圳',
  };

  bool _agreed = true;
  Set<String> _selectedCities = {'hangzhou', 'shanghai'};
  Set<String> _shapePrefs = {'invoice', 'refund'};
  Set<String> _dirTags = {'direct'};
  Set<String> _addonServices = {'insurance'};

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

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final isZh = Localizations.localeOf(context).languageCode == 'zh';

    final allChecked = _selectedCities.length == _allCities.length;
    final indeterminate = _selectedCities.isNotEmpty &&
        _selectedCities.length < _allCities.length;

    return DemoPageScaffold(
      title: isZh ? 'Checkbox 复选框' : 'Checkbox',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '基础与半选/禁用态' : 'Basic, Indeterminate & Disabled',
            description: isZh
                ? '展示选中、半选、未选禁用及已选禁用四种状态'
                : 'Checked, indeterminate, unchecked disabled and checked disabled',
            child: _card(
              context,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ZCheckbox(
                    value: _agreed,
                    label: '同意企业差旅政策与报销授权',
                    description: '提交订单时将自动校验差标',
                    onChanged: (v) => setState(() => _agreed = v),
                  ),
                  const SizedBox(height: ZSpacing.s2),
                  ZCheckbox(
                    value: false,
                    indeterminate: true,
                    label: '半选状态（indeterminate）',
                    onChanged: (_) {},
                  ),
                  const SizedBox(height: ZSpacing.s2),
                  const ZCheckbox(
                    value: false,
                    disabled: true,
                    label: '未选禁用',
                  ),
                  const SizedBox(height: ZSpacing.s2),
                  const ZCheckbox(
                    value: true,
                    disabled: true,
                    label: '已选禁用',
                  ),
                ],
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '全选与半选联动（Check All）' : 'Check All Linkage',
            description: isZh
                ? 'Ant Design 经典全选模式，点击“全选城市”一键切换全部子项'
                : 'Classic select-all checkbox driving a ZCheckboxGroup',
            child: _card(
              context,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: ZCheckbox(
                          value: allChecked,
                          indeterminate: indeterminate,
                          label: '全选常用出差城市',
                          onChanged: (_) {
                            setState(() {
                              if (allChecked) {
                                _selectedCities = {};
                              } else {
                                _selectedCities = Set<String>.from(_allCities);
                              }
                            });
                          },
                        ),
                      ),
                      ZTag(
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
                        ZCheckboxOption(
                          value: city,
                          label: _cityLabels[city]!,
                        ),
                    ],
                    onChanged: (next) => setState(() => _selectedCities = next),
                  ),
                ],
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '形状对比（方形 vs 圆形）' : 'Shapes (Rounded vs Circle)',
            description: isZh
                ? '默认 rounded 圆角方形，也支持移动端常见的 circle 圆形勾选框'
                : 'Compare rounded square and circle checkbox shapes',
            child: _card(
              context,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ZCheckboxGroup<String>(
                    values: _shapePrefs,
                    shape: ZCheckboxShape.circle,
                    direction: Axis.horizontal,
                    spacing: ZSpacing.s4,
                    options: const [
                      ZCheckboxOption(value: 'invoice', label: '电子发票'),
                      ZCheckboxOption(value: 'refund', label: '可退改优先'),
                      ZCheckboxOption(value: 'quiet', label: '静音车厢'),
                    ],
                    onChanged: (next) => setState(() => _shapePrefs = next),
                  ),
                  const SizedBox(height: ZSpacing.s3),
                  ZCheckboxGroup<String>(
                    values: _shapePrefs,
                    shape: ZCheckboxShape.rounded,
                    direction: Axis.horizontal,
                    spacing: ZSpacing.s4,
                    options: const [
                      ZCheckboxOption(value: 'invoice', label: '电子发票'),
                      ZCheckboxOption(value: 'refund', label: '可退改优先'),
                      ZCheckboxOption(value: 'quiet', label: '静音车厢'),
                    ],
                    onChanged: (next) => setState(() => _shapePrefs = next),
                  ),
                ],
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '横向与竖向复选框组' : 'Horizontal & Vertical Groups',
            description: isZh
                ? '切换 direction 属性适配紧凑筛选栏或长列表表单'
                : 'Switch between horizontal wrap and vertical list layouts',
            child: _card(
              context,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ZCheckboxGroup<String>(
                    values: _dirTags,
                    max: 2,
                    onExceedMax: () => showZToast(context, '最多只能选择 2 项'),
                    direction: Axis.horizontal,
                    spacing: ZSpacing.s4,
                    options: const [
                      ZCheckboxOption(value: 'direct', label: '仅看直飞'),
                      ZCheckboxOption(value: 'morning', label: '上午出发'),
                      ZCheckboxOption(value: 'meal', label: '含餐食'),
                    ],
                    onChanged: (next) => setState(() => _dirTags = next),
                  ),
                  const SizedBox(height: ZSpacing.s2),
                  Text(
                    _dirTags.isEmpty
                        ? '当前未勾选任何筛选条件'
                        : '当前已选：${_dirTags.join('、')}',
                    textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                    style: ZTextStyles.caption.copyWith(color: t.textSecondary),
                  ),
                ],
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '局部选项禁用与整组禁用' : 'Partial & Group Disabled',
            description: isZh
                ? '可只锁定部分无权限选项，或直接通过组级 disabled 冻结全部选项'
                : 'Disable individual options or the entire group',
            child: _card(
              context,
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ZCheckboxGroup<String>(
                    values: {'basic'},
                    options: [
                      ZCheckboxOption(value: 'basic', label: '基础行程险（必含）'),
                      ZCheckboxOption(
                        value: 'vip',
                        label: '贵宾候车室（暂无权限）',
                        disabled: true,
                      ),
                    ],
                    disabled: true,
                  ),
                ],
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '自定义标签插槽（labelWidget）' : 'Custom Label Slot',
            description: isZh
                ? '在勾选框右侧自由组合 ZTag 角标、价格说明等富文本内容'
                : 'Compose tags and pricing next to checkboxes with labelWidget',
            child: _card(
              context,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ZCheckbox(
                    value: _addonServices.contains('insurance'),
                    description: '最高赔付 ¥1,200，航班延误自动理赔',
                    labelWidget: const Wrap(
                      spacing: ZSpacing.s2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text('航意延误险'),
                        ZTag(
                          label: '推荐',
                          color: ZTagColor.success,
                          variant: ZTagVariant.soft,
                          size: ZTagSize.sm,
                        ),
                        ZTag(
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
                    description: '覆盖全国 42 座重点枢纽机场及高铁站',
                    labelWidget: const Wrap(
                      spacing: ZSpacing.s2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text('快速安检与休息室'),
                        ZTag(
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
      ),
    );
  }
}
