import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// SearchBar 搜索栏独立演示页。
class SearchBarDemoPage extends StatefulWidget {
  const SearchBarDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  State<SearchBarDemoPage> createState() => _SearchBarDemoPageState();
}

class _SearchBarDemoPageState extends State<SearchBarDemoPage> {
  final TextEditingController _liveCtrl = TextEditingController();
  String _lastQuery = '';

  @override
  void dispose() {
    _liveCtrl.dispose();
    super.dispose();
  }

  Widget _frame(Widget child) {
    return ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(ZRadius.lg)),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final isZh = Localizations.localeOf(context).languageCode == 'zh';

    return DemoPageScaffold(
      title: isZh ? 'SearchBar 搜索栏' : 'SearchBar',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '实时输入与聚焦取消' : 'Live Input & Cancel on Focus',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _frame(
                  ZSearchBar(
                    controller: _liveCtrl,
                    placeholder: '搜索机场 / 车站 / 酒店',
                    showCancelOnFocus: true,
                    clearable: true,
                    onChanged: (v) => setState(() => _lastQuery = v),
                    onSubmitted: (v) => showZToast(context, '提交搜索：$v'),
                    onCancel: () => showZToast(context, '已取消搜索'),
                  ),
                ),
                const SizedBox(height: ZSpacing.s2),
                Text(
                  _lastQuery.isEmpty ? '当前输入：空' : '当前输入：$_lastQuery',
                  textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                  style: ZTextStyles.caption.copyWith(color: t.textTertiary),
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '右侧操作与方圆形态' : 'Action Button & Rounded Shape',
            child: Column(
              children: [
                _frame(
                  ZSearchBar(
                    placeholder: '输入城市名',
                    shape: ZSearchBarShape.rounded,
                    actionText: '搜索',
                    onActionTap: () => showZToast(context, '点击右侧搜索按钮'),
                  ),
                ),
                const SizedBox(height: ZSpacing.s3),
                ZSearchBar(
                  placeholder: '悬浮白底样式（elevated）',
                  surface: ZSearchBarSurface.elevated,
                  leading: Icon(
                    Icons.location_on_outlined,
                    size: 20,
                    color: t.textSecondary,
                  ),
                  actionText: '筛选',
                  onActionTap: () => showZToast(context, '打开筛选'),
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '只读触发入口（跳搜索页）' : 'Read-Only Trigger',
            child: _frame(
              ZSearchBar(
                readOnly: true,
                placeholder: '点击跳转独立搜索页（不弹键盘）',
                onTap: () => showZToast(context, '跳转独立搜索页'),
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '加载态与禁用态' : 'Loading & Disabled',
            child: Column(
              children: [
                _frame(
                  const ZSearchBar(
                    initialValue: '杭州东',
                    loading: true,
                  ),
                ),
                const SizedBox(height: ZSpacing.s3),
                _frame(
                  const ZSearchBar(
                    placeholder: '当前不可搜索',
                    disabled: true,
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
