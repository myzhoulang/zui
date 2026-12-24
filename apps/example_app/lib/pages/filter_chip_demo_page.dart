import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// FilterChip 筛选标签独立演示页。
class FilterChipDemoPage extends StatefulWidget {
  const FilterChipDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  State<FilterChipDemoPage> createState() => _FilterChipDemoPageState();
}

class _FilterChipDemoPageState extends State<FilterChipDemoPage> {
  bool _basicA = true;
  bool _basicB = false;
  bool _iconCompliant = true;
  bool _iconWarning = false;

  static const _singleOptions = ['全部', '快车', '专车', '出租车'];
  String _selectedSingle = _singleOptions.first;

  static const _multiOptions = ['可开发票', '免费退改', '含早', '靠近地铁', '极速确认'];
  final Set<String> _selectedMulti = {'可开发票', '靠近地铁'};

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final isZh = Localizations.localeOf(context).languageCode == 'zh';

    return DemoPageScaffold(
      title: isZh ? 'FilterChip 筛选标签' : 'FilterChip',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '基础用法' : 'Basic Usage',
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
          DemoSection(
            title: isZh ? '带图标与自定义图标色' : 'Icons & Custom Color',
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
          DemoSection(
            title: isZh ? '单选组' : 'Single Select',
            child: Wrap(
              spacing: ZSpacing.s2,
              runSpacing: ZSpacing.s2,
              children: [
                for (final option in _singleOptions)
                  ZFilterChip(
                    label: option,
                    selected: _selectedSingle == option,
                    onTap: () => setState(() => _selectedSingle = option),
                  ),
              ],
            ),
          ),
          DemoSection(
            title: isZh
                ? '多选组（已选 ${_selectedMulti.length} 项）'
                : 'Multi Select (${_selectedMulti.length} selected)',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: ZSpacing.s2,
                  runSpacing: ZSpacing.s2,
                  children: [
                    for (final option in _multiOptions)
                      ZFilterChip(
                        label: option,
                        selected: _selectedMulti.contains(option),
                        onTap: () => setState(() {
                          if (!_selectedMulti.remove(option)) {
                            _selectedMulti.add(option);
                          }
                        }),
                      ),
                  ],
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
        ],
      ),
    );
  }
}
