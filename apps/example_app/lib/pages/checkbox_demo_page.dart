import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// Checkbox 复选框独立演示页。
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
  bool _agreed = true;
  Set<String> _prefs = {'invoice', 'refund'};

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
      title: isZh ? 'Checkbox 复选框' : 'Checkbox',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '基础与半选/禁用态' : 'Basic, Indeterminate & Disabled',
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
                    value: true,
                    disabled: true,
                    label: '已选禁用',
                  ),
                ],
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '复选框组（圆形）' : 'Checkbox Group (Circle)',
            child: _card(
              context,
              ZCheckboxGroup<String>(
                values: _prefs,
                shape: ZCheckboxShape.circle,
                options: const [
                  ZCheckboxOption(value: 'invoice', label: '自动开具电子发票'),
                  ZCheckboxOption(value: 'refund', label: '优先可退改班次'),
                  ZCheckboxOption(value: 'quiet', label: '静音车厢'),
                  ZCheckboxOption(
                    value: 'vip',
                    label: '贵宾候车室（暂无权限）',
                    disabled: true,
                  ),
                ],
                onChanged: (next) => setState(() => _prefs = next),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
