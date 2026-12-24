import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// ListTile 列表项独立演示页（覆盖标准、尺寸对比、图标头像、单选列表、加载禁用及长文案截断）。
class ListTileDemoPage extends StatefulWidget {
  const ListTileDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  State<ListTileDemoPage> createState() => _ListTileDemoPageState();
}

class _ListTileDemoPageState extends State<ListTileDemoPage> {
  int _selectedIdx = 0;
  int _selectedCityIdx = 1;

  static const _cities = [
    ('杭州', '华东研发中心 · 常用出发地'),
    ('北京', '总部园区 · 朝阳区'),
    ('上海', '虹桥商务区'),
  ];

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

  Widget _avatarCircle(BuildContext context, String text) {
    final t = context.zTokens;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.primary.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: SizedBox(
        width: 36,
        height: 36,
        child: Center(
          child: Text(
            text,
            textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
            style: ZTextStyles.body.copyWith(
              color: t.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final isZh = Localizations.localeOf(context).languageCode == 'zh';

    return DemoPageScaffold(
      title: isZh ? 'ListTile 列表项' : 'ListTile',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '标准列表与徽章/标签' : 'Standard, Tag & Badge',
            description: isZh
                ? '组合左侧图标、标题内联标签、右侧数值、红点与数字徽标'
                : 'Combine leading icons, inline tags, values, dots, and badges',
            child: _card(context, [
              ZListTile(
                title: '杭州东 → 北京南',
                subtitle: 'G20 · 08:00 - 12:32',
                value: '¥538',
                leading: const Icon(Icons.train_outlined),
                tag: const ZTag(label: '差规内', color: ZTagColor.success),
                isLink: true,
                onTap: () => showZToast(context, '打开车次详情'),
              ),
              ZListTile(
                title: '待审批消息',
                subtitle: '有 3 条差旅申请等待处理',
                leading: const Icon(Icons.notifications_outlined),
                badge: '3',
                isLink: true,
                onTap: () => showZToast(context, '打开审批中心'),
              ),
              ZListTile(
                title: '系统通知',
                dot: true,
                leading: const Icon(Icons.campaign_outlined),
                isLink: true,
                showDivider: false,
                onTap: () => showZToast(context, '打开系统通知'),
              ),
            ]),
          ),
          DemoSection(
            title: isZh ? '尺寸对比（md 紧凑 vs lg 宽敞）' : 'Sizes (md vs lg)',
            description: isZh
                ? 'lg 提升最小高度与标题字号，适合一级业务入口或支付方式选择'
                : 'Compare standard md height against spacious lg rows',
            child: _card(context, [
              ZListTile(
                title: '标准行（md）',
                subtitle: '默认信息密度，适用于设置与明细',
                value: '已开启',
                size: ZListTileSize.md,
                isLink: true,
                onTap: () => showZToast(context, '点击 md 行'),
              ),
              ZListTile(
                title: '宽敞行（lg）',
                subtitle: '突出主标题，适用于核心订单与方案',
                value: '查看详情',
                size: ZListTileSize.lg,
                isLink: true,
                showDivider: false,
                onTap: () => showZToast(context, '点击 lg 行'),
              ),
            ]),
          ),
          DemoSection(
            title: isZh ? '前缀图标与头像样式' : 'Leading Icons & Avatars',
            description: isZh
                ? 'leading 支持任意图标、圆形头像或自定义缩略徽标'
                : 'Pass icons or circular avatar widgets to leading',
            child: _card(context, [
              ZListTile(
                title: '张伟',
                subtitle: '身份证 3301**********1024 · 默认乘机人',
                leading: _avatarCircle(context, '张'),
                tag: const ZTag(
                  label: '本人',
                  color: ZTagColor.primary,
                  size: ZTagSize.sm,
                ),
                isLink: true,
                onTap: () => showZToast(context, '编辑乘机人：张伟'),
              ),
              ZListTile(
                title: '李明',
                subtitle: '部门同行人 · 财务部',
                leading: _avatarCircle(context, '李'),
                isLink: true,
                showDivider: false,
                onTap: () => showZToast(context, '编辑乘机人：李明'),
              ),
            ]),
          ),
          DemoSection(
            title: isZh ? '可选中列表（单选切换）' : 'Selectable List',
            description: isZh
                ? '通过 selected 高亮当前项，搭配右侧勾选图标实现单选列表'
                : 'Highlight the active item using selected and trailing icon',
            child: _card(context, [
              for (var i = 0; i < 2; i++)
                ZListTile(
                  title: i == 0 ? '企业公对公月结' : '个人垫付后报销',
                  subtitle: i == 0 ? '推荐 · 自动开票' : '需上传行程单',
                  size: ZListTileSize.lg,
                  selected: _selectedIdx == i,
                  trailing: _selectedIdx == i
                      ? Icon(Icons.check_circle_rounded, color: t.primary)
                      : null,
                  onTap: () => setState(() => _selectedIdx = i),
                ),
              for (var i = 0; i < _cities.length; i++)
                ZListTile(
                  title: _cities[i].$1,
                  subtitle: _cities[i].$2,
                  selected: _selectedCityIdx == i,
                  showDivider: i != _cities.length - 1,
                  trailing: _selectedCityIdx == i
                      ? Icon(Icons.check_rounded, color: t.primary)
                      : null,
                  onTap: () {
                    setState(() => _selectedCityIdx = i);
                    showZToast(context, '已设为默认城市：${_cities[i].$1}');
                  },
                ),
            ]),
          ),
          DemoSection(
            title: isZh ? '加载态与禁用态' : 'Loading & Disabled',
            description: isZh
                ? 'loading 自动显示右侧转圈并拦截点击，disabled 降低对比度并禁点'
                : 'Loading disables interaction with spinner; disabled dims copy',
            child: _card(context, [
              const ZListTile(
                title: '账单同步中',
                subtitle: '正在拉取最新月结对账单',
                loading: true,
              ),
              ZListTile(
                title: '历史已归档行程',
                subtitle: '归档超过 180 天不可修改或申请开票',
                disabled: true,
                isLink: true,
                showDivider: false,
                onTap: () => showZToast(context, '不会触发'),
              ),
            ]),
          ),
          DemoSection(
            title: isZh ? '长中文文案与截断策略' : 'Long Copy Truncation',
            description: isZh
                ? '验证多行标题、长副标题与右侧长数值在窄屏下优雅省略不溢出'
                : 'Verify ellipsis handling for long titles, subtitles, and values',
            child: _card(context, [
              ZListTile(
                title: '华东区年度客户答谢峰会暨供应链数字化升级专项出差行程单',
                subtitle: '包含杭州至北京往返高铁、两晚协议酒店及接送机用车报销凭证汇总明细信息',
                value: '待行政总监审批确认中',
                titleMaxLines: 2,
                subtitleMaxLines: 1,
                isLink: true,
                showDivider: false,
                onTap: () => showZToast(context, '查看完整行程单'),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}
