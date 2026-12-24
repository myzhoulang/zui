import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// Switch 开关独立演示页（覆盖基础、表单行、异步加载、禁用、联动控制与状态角标）。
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
  bool _basicA = true;
  bool _basicB = false;
  bool _policyOnly = true;
  bool _autoInvoice = false;
  bool _asyncValue = true;
  bool _loading = false;
  bool _enableReminder = true;
  bool _notifySms = false;
  bool _notifyMail = true;
  Timer? _asyncTimer;

  @override
  void dispose() {
    _asyncTimer?.cancel();
    super.dispose();
  }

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

  void _toggleAsync(bool next) {
    _asyncTimer?.cancel();
    setState(() => _loading = true);
    _asyncTimer = Timer(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      setState(() {
        _asyncValue = next;
        _loading = false;
      });
      showZToast(context, next ? '已开启日历同步' : '已关闭日历同步');
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final isZh = Localizations.localeOf(context).languageCode == 'zh';

    return DemoPageScaffold(
      title: isZh ? 'Switch 开关' : 'Switch',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '基础独立开关' : 'Basic Standalone',
            description: isZh
                ? '独立使用自带 ≥44×44 触控热区，支持受控切换与状态读数'
                : 'Standalone switches with >=44px touch targets and readout',
            child: _card(context, [
              Padding(
                padding: const EdgeInsets.all(ZSpacing.s4),
                child: Row(
                  children: [
                    ZSwitch(
                      value: _basicA,
                      semanticLabel: '开关 A',
                      onChanged: (v) => setState(() => _basicA = v),
                    ),
                    const SizedBox(width: ZSpacing.s4),
                    ZSwitch(
                      value: _basicB,
                      semanticLabel: '开关 B',
                      onChanged: (v) => setState(() => _basicB = v),
                    ),
                    const Spacer(),
                    ZBaseButton(
                      label: '全部取反',
                      size: ZBaseButtonSize.sm,
                      variant: ZBaseButtonVariant.outlined,
                      onPressed: () {
                        setState(() {
                          _basicA = !_basicA;
                          _basicB = !_basicB;
                        });
                      },
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  ZSpacing.s4,
                  0,
                  ZSpacing.s4,
                  ZSpacing.s3,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '当前状态：A=${_basicA ? "开" : "关"} / B=${_basicB ? "开" : "关"}',
                    textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                    style: ZTextStyles.caption.copyWith(color: t.textSecondary),
                  ),
                ),
              ),
            ]),
          ),
          DemoSection(
            title: isZh ? '搭配表单行使用' : 'With ZFormRow',
            description: isZh
                ? '最常见的移动端设置列表排布，自动与标签基线对齐'
                : 'Standard mobile settings row layout paired with ZFormRow',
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
            title: isZh ? '异步切换加载态' : 'Async Loading',
            description: isZh
                ? '模拟接口保存中（1.2s），loading 期间禁止重复点击'
                : 'Simulate a 1.2s API call while blocking duplicate taps',
            child: _card(context, [
              ZFormRow(
                label: '同步日历提醒',
                helperText: _loading ? '正在同步到系统日历...' : '变更将在确认后生效',
                showDivider: false,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: ZSwitch(
                    value: _asyncValue,
                    loading: _loading,
                    onChanged: _toggleAsync,
                  ),
                ),
              ),
            ]),
          ),
          DemoSection(
            title: isZh ? '禁用态对比' : 'Disabled State',
            description: isZh
                ? '同时保留开启和关闭的视觉区分，便于只读设置展示'
                : 'Disabled switches distinguish on and off states clearly',
            child: _card(context, const [
              ZFormRow(
                label: '禁用（开启态）',
                child: Align(
                  alignment: Alignment.centerRight,
                  child: ZSwitch(value: true, disabled: true),
                ),
              ),
              ZFormRow(
                label: '禁用（关闭态）',
                showDivider: false,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: ZSwitch(value: false, disabled: true),
                ),
              ),
            ]),
          ),
          DemoSection(
            title: isZh ? '联动控制关联表单行' : 'Linked Sub-Settings',
            description: isZh
                ? '总开关关闭时自动禁用子渠道开关，适合消息通知偏好配置'
                : 'Master switch dynamically toggles child settings rows',
            child: _card(context, [
              ZFormRow(
                label: '行程变动提醒',
                child: Align(
                  alignment: Alignment.centerRight,
                  child: ZSwitch(
                    value: _enableReminder,
                    onChanged: (v) => setState(() => _enableReminder = v),
                  ),
                ),
              ),
              ZFormRow(
                label: '短信通知',
                disabled: !_enableReminder,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: ZSwitch(
                    value: _notifySms,
                    disabled: !_enableReminder,
                    onChanged: (v) => setState(() => _notifySms = v),
                  ),
                ),
              ),
              ZFormRow(
                label: '邮件抄送行政',
                disabled: !_enableReminder,
                showDivider: false,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: ZSwitch(
                    value: _notifyMail,
                    disabled: !_enableReminder,
                    onChanged: (v) => setState(() => _notifyMail = v),
                  ),
                ),
              ),
            ]),
          ),
          DemoSection(
            title: isZh ? '搭配状态角标（ZTag）' : 'Paired with ZTag Status',
            description: isZh
                ? '用语义标签直观反馈当前策略是否已经生效'
                : 'Show active policy status using a companion ZTag',
            child: _card(context, [
              Padding(
                padding: const EdgeInsets.all(ZSpacing.s4),
                child: Row(
                  children: [
                    Text(
                      '超标自动拦截',
                      textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                      style: ZTextStyles.body.copyWith(color: t.textPrimary),
                    ),
                    const SizedBox(width: ZSpacing.s2),
                    ZTag(
                      label: _policyOnly ? '已启用' : '仅提醒',
                      color:
                          _policyOnly ? ZTagColor.success : ZTagColor.warning,
                      variant: ZTagVariant.soft,
                      size: ZTagSize.sm,
                    ),
                    const Spacer(),
                    ZSwitch(
                      value: _policyOnly,
                      onChanged: (v) => setState(() => _policyOnly = v),
                    ),
                  ],
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}
