import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../l10n/z_showcase_strings.dart';
import '../widgets/z_showcase_section.dart';

/// Shared stateful showcase for `ZBadge`.
class ZBadgeShowcase extends StatefulWidget {
  const ZBadgeShowcase({super.key});

  @override
  State<ZBadgeShowcase> createState() => _ZBadgeShowcaseState();
}

class _ZBadgeShowcaseState extends State<ZBadgeShowcase> {
  int _count = 3;
  bool _showZero = false;
  bool _visible = true;
  int _approvalUnread = 5;
  int _orderUnread = 12;
  int _alertUnread = 2;

  Widget _card(BuildContext context, Widget child) {
    return ZShowcaseCard(
      padding: const EdgeInsets.all(ZSpacing.s4),
      child: child,
    );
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
          title: s.pick('数字、红点与上限封顶', 'Counts, Dots & Max Cap'),
          description: s.pick(
            '支持独立胶囊与右上角叠加模式，超出 max 自动格式化为 99+',
            'Standalone pill and corner overlay with automatic max+ capping',
          ),
          child: _card(
            context,
            Wrap(
              spacing: ZSpacing.s6,
              runSpacing: ZSpacing.s4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ZBadge(
                  count: 5,
                  child: Icon(Icons.mail_outline, color: t.textPrimary),
                ),
                ZBadge(
                  count: 120,
                  max: 99,
                  child: Icon(
                    Icons.notifications_outlined,
                    color: t.textPrimary,
                  ),
                ),
                ZBadge(
                  count: 15,
                  max: 9,
                  child: Icon(Icons.inbox_outlined, color: t.textPrimary),
                ),
                ZBadge.dot(
                  child: Icon(
                    Icons.chat_bubble_outline,
                    color: t.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('5 种语义色调', 'Five Semantic Tones'),
          description: s.pick(
            '自动根据亮/暗主题与主色亮度计算高对比度前景色',
            'Auto contrast foregrounds across all 5 tones and 6 themes',
          ),
          child: _card(
            context,
            const Wrap(
              spacing: ZSpacing.s3,
              runSpacing: ZSpacing.s3,
              children: [
                ZBadge(content: '危险', tone: ZBadgeTone.danger),
                ZBadge(content: '主色', tone: ZBadgeTone.primary),
                ZBadge(content: '提醒', tone: ZBadgeTone.warning),
                ZBadge(content: '通过', tone: ZBadgeTone.success),
                ZBadge(content: '中性', tone: ZBadgeTone.neutral),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('动态增减与零值/显隐控制', 'Dynamic Count & Visibility'),
          description: s.pick(
            '切换 showZero 与 visible 验证 0 值展示及隐藏行为',
            'Toggle showZero and visible while mutating count live',
          ),
          child: _card(
            context,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: ZSpacing.s3),
                    child: ZBadge(
                      count: _count,
                      showZero: _showZero,
                      visible: _visible,
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: t.bgPage,
                          borderRadius: BorderRadius.circular(ZRadius.md),
                        ),
                        child: Icon(
                          Icons.notifications_active_outlined,
                          color: t.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
                Wrap(
                  spacing: ZSpacing.s2,
                  runSpacing: ZSpacing.s2,
                  alignment: WrapAlignment.center,
                  children: [
                    ZBaseButton(
                      label: '-1',
                      size: ZBaseButtonSize.sm,
                      type: ZBaseButtonType.secondary,
                      onPressed: () =>
                          setState(() => _count = (_count - 1).clamp(0, 999)),
                    ),
                    ZBaseButton(
                      label: '+1',
                      size: ZBaseButtonSize.sm,
                      type: ZBaseButtonType.secondary,
                      onPressed: () => setState(() => _count++),
                    ),
                    ZBaseButton(
                      label: '+50',
                      size: ZBaseButtonSize.sm,
                      type: ZBaseButtonType.secondary,
                      onPressed: () => setState(() => _count += 50),
                    ),
                    ZBaseButton(
                      label: s.pick('清零', 'Zero'),
                      size: ZBaseButtonSize.sm,
                      type: ZBaseButtonType.secondary,
                      onPressed: () => setState(() => _count = 0),
                    ),
                  ],
                ),
                const SizedBox(height: ZSpacing.s2),
                ZFormRow(
                  label: 'showZero',
                  trailing: ZSwitch(
                    value: _showZero,
                    onChanged: (v) => setState(() => _showZero = v),
                  ),
                ),
                ZFormRow(
                  label: 'visible',
                  showDivider: false,
                  trailing: ZSwitch(
                    value: _visible,
                    onChanged: (v) => setState(() => _visible = v),
                  ),
                ),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('自定义偏移与文字角标', 'Custom Offset & Text Labels'),
          description: s.pick(
            '通过 offset 微调徽标相对右上角的坐标位置',
            'Fine-tune overlay position with offset',
          ),
          child: _card(
            context,
            Wrap(
              spacing: ZSpacing.s6,
              runSpacing: ZSpacing.s4,
              children: [
                ZBadge(
                  content: 'NEW',
                  tone: ZBadgeTone.primary,
                  offset: const Offset(4, -2),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: t.bgPage,
                      borderRadius: BorderRadius.circular(ZRadius.md),
                    ),
                    child: Icon(Icons.flight_outlined, color: t.textPrimary),
                  ),
                ),
                ZBadge(
                  content: '省¥80',
                  tone: ZBadgeTone.warning,
                  offset: const Offset(10, -4),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: t.bgPage,
                      borderRadius: BorderRadius.circular(ZRadius.md),
                    ),
                    child: Icon(Icons.hotel_outlined, color: t.textPrimary),
                  ),
                ),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('搭配列表与按钮组合', 'With ListTile & Button'),
          description: s.pick(
            '在设置项、待办入口与操作按钮中自然嵌入未读数',
            'Embed unread pills inside rows and buttons',
          ),
          child: ZFormGroup(
            children: [
              const ZListTile(
                title: '待办审批',
                subtitle: '包含 3 条超标预警',
                trailing: ZBadge(count: 8, tone: ZBadgeTone.danger),
                isLink: true,
              ),
              ZFormRow(
                label: s.pick('按钮角标', 'Button Badge'),
                showDivider: false,
                trailing: ZBadge(
                  count: 2,
                  tone: ZBadgeTone.primary,
                  child: ZBaseButton(
                    label: s.pick('消息', 'Inbox'),
                    size: ZBaseButtonSize.sm,
                    type: ZBaseButtonType.secondary,
                    onPressed: () => showZToast(context, '查看消息'),
                  ),
                ),
              ),
            ],
          ),
        ),
        ZShowcaseSection(
          title: s.pick('商旅消息中心未读聚合', 'Travel Message Center'),
          description: s.pick(
            '模拟推送通知更新各分类徽标与全部已读交互',
            'Simulate push unread counters with mark-all-read action',
          ),
          child: _card(
            context,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _MsgShortcut(
                      icon: Icons.fact_check_outlined,
                      label: s.pick('审批', 'Approval'),
                      count: _approvalUnread,
                      tone: ZBadgeTone.danger,
                    ),
                    _MsgShortcut(
                      icon: Icons.receipt_long_outlined,
                      label: s.pick('订单', 'Orders'),
                      count: _orderUnread,
                      tone: ZBadgeTone.primary,
                    ),
                    _MsgShortcut(
                      icon: Icons.warning_amber_rounded,
                      label: s.pick('提醒', 'Alerts'),
                      count: _alertUnread,
                      tone: ZBadgeTone.warning,
                    ),
                  ],
                ),
                const SizedBox(height: ZSpacing.s4),
                ZBaseButton(
                  label: s.pick('全部标为已读', 'Mark All Read'),
                  size: ZBaseButtonSize.sm,
                  type: ZBaseButtonType.secondary,
                  onPressed: () => setState(() {
                    _approvalUnread = 0;
                    _orderUnread = 0;
                    _alertUnread = 0;
                  }),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MsgShortcut extends StatelessWidget {
  const _MsgShortcut({
    required this.icon,
    required this.label,
    required this.count,
    required this.tone,
  });

  final IconData icon;
  final String label;
  final int count;
  final ZBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ZBadge(
          count: count,
          tone: tone,
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: t.bgPage,
              borderRadius: BorderRadius.circular(ZRadius.md),
            ),
            child: Icon(icon, color: t.textPrimary),
          ),
        ),
        const SizedBox(height: ZSpacing.s1),
        Text(
          label,
          textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
          style: ZTextStyles.caption.copyWith(color: t.textSecondary),
        ),
      ],
    );
  }
}
