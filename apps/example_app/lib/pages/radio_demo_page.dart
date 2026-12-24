import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// Radio 单选框独立演示页。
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
    final isZh = Localizations.localeOf(context).languageCode == 'zh';

    return DemoPageScaffold(
      title: isZh ? 'Radio 单选框' : 'Radio',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '横向单选组' : 'Horizontal Group',
            child: _card(
              context,
              ZRadioGroup<String>(
                value: _seat,
                direction: Axis.horizontal,
                options: const [
                  ZRadioOption(value: 'second', label: '二等座'),
                  ZRadioOption(value: 'first', label: '一等座'),
                  ZRadioOption(value: 'business', label: '商务座', disabled: true),
                ],
                onChanged: (v) => setState(() => _seat = v),
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '竖向单选组（带说明文案）' : 'Vertical Group with Description',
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
                ],
                onChanged: (v) => setState(() => _billing = v),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
