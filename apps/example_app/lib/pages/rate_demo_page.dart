import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// Rate 评分组件演示页。
class RateDemoPage extends StatefulWidget {
  const RateDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  State<RateDemoPage> createState() => _RateDemoPageState();
}

class _RateDemoPageState extends State<RateDemoPage> {
  double _full = 4;
  double _half = 3.5;

  @override
  Widget build(BuildContext context) {
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    return DemoPageScaffold(
      title: isZh ? 'Rate 评分' : 'Rate',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '全星与半星评分' : 'Full & Half Star Rating',
            description: isZh
                ? '支持点击、横向滑动、再次点击清零与键盘方向键步进'
                : 'Supports tap, drag scrub, allowClear and keyboard stepping',
            child: ZFormGroup(
              children: [
                ZFormRow(
                  label: isZh ? '酒店卫生' : 'Cleanliness',
                  trailing: ZRate(
                    value: _full,
                    allowClear: true,
                    onChanged: (v) => setState(() => _full = v),
                  ),
                ),
                ZFormRow(
                  label: isZh ? '出行体验(半星)' : 'Trip (Half)',
                  trailing: ZRate(
                    value: _half,
                    allowHalf: true,
                    onChanged: (v) => setState(() => _half = v),
                  ),
                ),
                ZFormRow(
                  label: isZh ? '只读展示' : 'Readonly',
                  showDivider: false,
                  trailing: const ZRate(
                    value: 4.5,
                    allowHalf: true,
                    readonly: true,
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
