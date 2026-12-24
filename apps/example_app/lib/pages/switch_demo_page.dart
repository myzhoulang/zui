import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// Switch 开关独立演示页。
class SwitchDemoPage extends StatefulWidget {
  const SwitchDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  State<SwitchDemoPage> createState() => _SwitchDemoPageState();
}

class _SwitchDemoPageState extends State<SwitchDemoPage> {
  bool _policyOnly = true;
  bool _autoInvoice = false;
  bool _asyncValue = true;
  bool _loading = false;

  Widget _card(BuildContext context, List<Widget> children) {
    final t = context.zTokens;
    return ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(ZRadius.lg)),
      child: DecoratedBox(
        decoration: BoxDecoration(color: t.surface),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: children,
        ),
      ),
    );
  }

  Future<void> _toggleAsync(bool next) async {
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() {
      _asyncValue = next;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isZh = Localizations.localeOf(context).languageCode == 'zh';

    return DemoPageScaffold(
      title: isZh ? 'Switch 开关' : 'Switch',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '搭配表单行使用' : 'With ZFormRow',
            child: _card(context, [
              ZFormRow(
                label: '仅看差规内',
                helperText: '自动过滤超出企业标准的方案',
                child: Align(
                  alignment: Alignment.centerRight,
                  child: ZSwitch(
                    value: _policyOnly,
                    semanticLabel: '仅看差规内',
                    onChanged: (v) => setState(() => _policyOnly = v),
                  ),
                ),
              ),
              ZFormRow(
                label: '自动开票',
                showDivider: false,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: ZSwitch(
                    value: _autoInvoice,
                    semanticLabel: '自动开票',
                    onChanged: (v) => setState(() => _autoInvoice = v),
                  ),
                ),
              ),
            ]),
          ),
          DemoSection(
            title: isZh ? '异步加载与禁用状态' : 'Loading & Disabled',
            child: _card(context, [
              ZFormRow(
                label: '同步日历提醒',
                child: Align(
                  alignment: Alignment.centerRight,
                  child: ZSwitch(
                    value: _asyncValue,
                    loading: _loading,
                    onChanged: _toggleAsync,
                  ),
                ),
              ),
              const ZFormRow(
                label: '禁用（开启态）',
                child: Align(
                  alignment: Alignment.centerRight,
                  child: ZSwitch(value: true, disabled: true),
                ),
              ),
              const ZFormRow(
                label: '禁用（关闭态）',
                showDivider: false,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: ZSwitch(value: false, disabled: true),
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}
