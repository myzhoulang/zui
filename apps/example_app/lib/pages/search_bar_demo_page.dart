import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// SearchBar 搜索栏独立演示页（覆盖实时输入、外观形态、只读入口、状态、前后缀插槽与实时过滤列表）。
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
  final TextEditingController _filterCtrl = TextEditingController();
  String _lastQuery = '';
  String _filterQuery = '';
  String _selectedCity = '杭州';

  static const _stations = [
    ('杭州东站', '高铁枢纽 · 距市中心 8km'),
    ('杭州萧山国际机场', 'T3 / T4 航站楼'),
    ('上海虹桥站', '高铁/机场一体枢纽'),
    ('北京南站', '京沪高铁终点站'),
    ('北京首都国际机场', 'T2 / T3 航站楼'),
    ('深圳北站', '华南高铁核心站点'),
  ];

  @override
  void dispose() {
    _liveCtrl.dispose();
    _filterCtrl.dispose();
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

    final matched = _stations
        .where(
          (item) =>
              _filterQuery.trim().isEmpty ||
              item.$1.contains(_filterQuery.trim()) ||
              item.$2.contains(_filterQuery.trim()),
        )
        .toList();

    return DemoPageScaffold(
      title: isZh ? 'SearchBar 搜索栏' : 'SearchBar',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '实时输入与聚焦取消' : 'Live Input & Cancel on Focus',
            description: isZh
                ? '聚焦时自动滑出“取消”按钮，并支持一键清除输入内容'
                : 'Reveals cancel button on focus with inline clear action',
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
            description: isZh
                ? '支持 pill 胶囊与 rounded 圆角矩形，及 page / elevated 背景层级'
                : 'Compare pill vs rounded shape and page vs elevated surface',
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
            description: isZh
                ? 'readOnly: true + onTap 不呼出键盘，适合首页顶部假搜索框跳转'
                : 'Acts as a navigation entry point without opening keyboard',
            child: _frame(
              ZSearchBar(
                readOnly: true,
                placeholder: '点击跳转独立搜索页（不弹键盘）',
                onTap: () => showZToast(context, '跳转独立搜索页'),
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '自定义前后缀插槽（城市切换 + 扫码）' : 'Custom Prefix & Suffix',
            description: isZh
                ? '在输入框内侧嵌入城市切换器与快捷扫码图标'
                : 'Embed city selector and quick scan icon inside the bar',
            child: _frame(
              ZSearchBar(
                placeholder: '在 $_selectedCity 内搜索协议酒店',
                leading: GestureDetector(
                  onTap: () {
                    setState(
                      () => _selectedCity = _selectedCity == '杭州' ? '上海' : '杭州',
                    );
                    showZToast(context, '已切换城市：$_selectedCity');
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _selectedCity,
                        textHeightBehavior:
                            ZTextStyles.defaultTextHeightBehavior,
                        style: ZTextStyles.caption.copyWith(
                          color: t.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Icon(
                        Icons.keyboard_arrow_down,
                        size: 16,
                        color: t.textSecondary,
                      ),
                    ],
                  ),
                ),
                suffix: GestureDetector(
                  onTap: () => showZToast(context, '打开扫一扫'),
                  child: Icon(
                    Icons.qr_code_scanner_rounded,
                    size: 18,
                    color: t.textSecondary,
                  ),
                ),
                onSubmitted: (v) => showZToast(context, '搜索 $_selectedCity：$v'),
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '常显取消按钮与字数限制' : 'Always Cancel & Max Length',
            description: isZh
                ? 'showCancel: true 始终展示取消入口，maxLength 限制输入长度'
                : 'Keep cancel visible and cap query length at 10 characters',
            child: _frame(
              ZSearchBar(
                placeholder: '最多输入 10 个字',
                showCancel: true,
                cancelText: '收起',
                maxLength: 10,
                onCancel: () => showZToast(context, '点击了收起'),
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '加载态与禁用态' : 'Loading & Disabled',
            description: isZh
                ? '搜索请求发出时展示转圈指示器，禁用态锁定输入'
                : 'Show inline spinner while searching or disable entirely',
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
          DemoSection(
            title: isZh ? '实时搜索过滤列表演示' : 'Live Filtered List',
            description: isZh
                ? '输入“杭州”“虹桥”或无匹配关键词（如 ZZZ）体验联动 ZEmptyState'
                : 'Type to filter hubs or trigger ZEmptyState when no match exists',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _frame(
                  ZSearchBar(
                    controller: _filterCtrl,
                    placeholder: '输入车站或机场关键词过滤',
                    clearable: true,
                    onChanged: (v) => setState(() => _filterQuery = v),
                  ),
                ),
                const SizedBox(height: ZSpacing.s2),
                ClipRRect(
                  borderRadius: const BorderRadius.all(
                    Radius.circular(ZRadius.lg),
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: t.surface),
                    child: matched.isEmpty
                        ? ZEmptyState(
                            preset: ZEmptyStatePreset.search,
                            compact: true,
                            description: '未找到与“$_filterQuery”匹配的站点',
                            actionLabel: '清空关键词',
                            onActionPressed: () {
                              _filterCtrl.clear();
                              setState(() => _filterQuery = '');
                            },
                          )
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (var i = 0; i < matched.length; i++)
                                ZListTile(
                                  title: matched[i].$1,
                                  subtitle: matched[i].$2,
                                  leading: const Icon(
                                    Icons.location_on_outlined,
                                  ),
                                  showDivider: i != matched.length - 1,
                                  onTap: () => showZToast(
                                    context,
                                    '已选中站点：${matched[i].$1}',
                                  ),
                                ),
                            ],
                          ),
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
