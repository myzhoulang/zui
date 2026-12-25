import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../l10n/z_showcase_strings.dart';
import '../widgets/z_showcase_section.dart';

/// Shared stateful showcase for `ZSwitch`.
class ZSwitchShowcase extends StatefulWidget {
  const ZSwitchShowcase({
    super.key,
    this.asyncDuration = const Duration(milliseconds: 1200),
  });

  final Duration asyncDuration;

  static const Key basicReadoutKey = Key('z_switch_showcase_readout');

  @override
  State<ZSwitchShowcase> createState() => _ZSwitchShowcaseState();
}

class _ZSwitchShowcaseState extends State<ZSwitchShowcase> {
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

  void _toggleAsync(BuildContext context, bool next) {
    final s = ZShowcaseStrings.of(context);
    _asyncTimer?.cancel();
    setState(() => _loading = true);
    _asyncTimer = Timer(widget.asyncDuration, () {
      if (!mounted) return;
      setState(() {
        _asyncValue = next;
        _loading = false;
      });
      showZToast(
        context,
        next
            ? s.pick('已开启日历同步', 'Calendar sync enabled')
            : s.pick('已关闭日历同步', 'Calendar sync disabled'),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final s = ZShowcaseStrings.of(context);
    final onText = s.pick('开', 'On');
    final offText = s.pick('关', 'Off');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ZShowcaseSection(
          title: s.pick('基础独立开关', 'Basic Standalone'),
          description: s.pick(
            '独立使用自带 ≥44×44 触控热区，支持受控切换与状态读数',
            'Standalone switches with >=44px touch targets and live readout',
          ),
          child: ZShowcaseCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.all(ZSpacing.s4),
                  child: Row(
                    children: [
                      ZSwitch(
                        value: _basicA,
                        semanticLabel: s.pick('开关 A', 'Switch A'),
                        onChanged: (v) => setState(() => _basicA = v),
                      ),
                      const SizedBox(width: ZSpacing.s4),
                      ZSwitch(
                        value: _basicB,
                        semanticLabel: s.pick('开关 B', 'Switch B'),
                        onChanged: (v) => setState(() => _basicB = v),
                      ),
                      const Spacer(),
                      ZBaseButton(
                        label: s.pick('全部取反', 'Toggle All'),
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
                      s.pick(
                        '当前状态：A=${_basicA ? onText : offText} / B=${_basicB ? onText : offText}',
                        'State: A=${_basicA ? onText : offText} / B=${_basicB ? onText : offText}',
                      ),
                      key: ZSwitchShowcase.basicReadoutKey,
                      textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                      style:
                          ZTextStyles.caption.copyWith(color: t.textSecondary),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('搭配表单行使用', 'With ZFormRow'),
          description: s.pick(
            '最常见的移动端设置列表排布，自动与标签基线对齐',
            'Standard mobile settings row layout paired with ZFormRow',
          ),
          child: ZShowcaseCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ZFormRow(
                  label: s.pick('仅看差规内', 'Policy Only'),
                  helperText: s.pick(
                    '自动过滤超出企业标准的方案',
                    'Automatically filter out over-policy options',
                  ),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: ZSwitch(
                      value: _policyOnly,
                      semanticLabel: s.pick('仅看差规内', 'Policy Only'),
                      onChanged: (v) => setState(() => _policyOnly = v),
                    ),
                  ),
                ),
                ZFormRow(
                  label: s.pick('自动开票', 'Auto Invoice'),
                  showDivider: false,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: ZSwitch(
                      value: _autoInvoice,
                      semanticLabel: s.pick('自动开票', 'Auto Invoice'),
                      onChanged: (v) => setState(() => _autoInvoice = v),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('异步切换加载态', 'Async Loading'),
          description: s.pick(
            '模拟接口保存中（1.2s），加载期间禁止重复点击',
            'Simulate an API save while blocking duplicate taps',
          ),
          child: ZShowcaseCard(
            child: ZFormRow(
              label: s.pick('同步日历提醒', 'Sync Calendar Reminders'),
              helperText: _loading
                  ? s.pick('正在同步到系统日历...', 'Syncing to system calendar...')
                  : s.pick('变更将在确认后生效', 'Changes take effect once confirmed'),
              showDivider: false,
              child: Align(
                alignment: Alignment.centerRight,
                child: ZSwitch(
                  value: _asyncValue,
                  loading: _loading,
                  onChanged: (v) => _toggleAsync(context, v),
                ),
              ),
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('禁用态对比', 'Disabled State'),
          description: s.pick(
            '同时保留开启和关闭的视觉区分，便于只读设置展示',
            'Disabled switches distinguish on and off states clearly',
          ),
          child: ZShowcaseCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ZFormRow(
                  label: s.pick('禁用（开启态）', 'Disabled (On)'),
                  child: const Align(
                    alignment: Alignment.centerRight,
                    child: ZSwitch(value: true, disabled: true),
                  ),
                ),
                ZFormRow(
                  label: s.pick('禁用（关闭态）', 'Disabled (Off)'),
                  showDivider: false,
                  child: const Align(
                    alignment: Alignment.centerRight,
                    child: ZSwitch(value: false, disabled: true),
                  ),
                ),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('联动控制关联表单行', 'Linked Sub-Settings'),
          description: s.pick(
            '总开关关闭时自动禁用子渠道开关，适合消息通知偏好配置',
            'Master switch dynamically toggles child settings rows',
          ),
          child: ZShowcaseCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ZFormRow(
                  label: s.pick('行程变动提醒', 'Trip Change Alerts'),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: ZSwitch(
                      value: _enableReminder,
                      onChanged: (v) => setState(() => _enableReminder = v),
                    ),
                  ),
                ),
                ZFormRow(
                  label: s.pick('短信通知', 'SMS Notifications'),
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
                  label: s.pick('邮件抄送行政', 'CC Admin by Email'),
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
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('搭配状态角标（ZTag）', 'Paired with ZTag Status'),
          description: s.pick(
            '用语义标签直观反馈当前策略是否已经生效',
            'Show active policy status using a companion ZTag',
          ),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: Row(
              children: [
                Text(
                  s.pick('超标自动拦截', 'Block Over-Policy'),
                  textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                  style: ZTextStyles.body.copyWith(color: t.textPrimary),
                ),
                const SizedBox(width: ZSpacing.s2),
                ZTag(
                  label: _policyOnly
                      ? s.pick('已启用', 'Active')
                      : s.pick('仅提醒', 'Warn Only'),
                  color: _policyOnly ? ZTagColor.success : ZTagColor.warning,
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
        ),
      ],
    );
  }
}
