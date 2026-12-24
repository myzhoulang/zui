import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// LoadMore 加载更多独立演示页（覆盖交互态、真实分页、自定义文案、无分割线、全状态与单页场景）。
class LoadMoreDemoPage extends StatefulWidget {
  const LoadMoreDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  State<LoadMoreDemoPage> createState() => _LoadMoreDemoPageState();
}

class _LoadMoreDemoPageState extends State<LoadMoreDemoPage> {
  ZLoadMoreStatus _status = ZLoadMoreStatus.idle;
  final List<String> _items = ['G1372 杭州东 → 北京南', 'MU5104 上海虹桥 → 北京首都'];
  int _page = 1;
  bool _failOnce = true;
  ZLoadMoreStatus _pagedStatus = ZLoadMoreStatus.idle;
  Timer? _loadTimer;

  @override
  void dispose() {
    _loadTimer?.cancel();
    super.dispose();
  }

  Widget _card(BuildContext context, Widget child) {
    final t = context.zTokens;
    return ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(ZRadius.lg)),
      child: DecoratedBox(
        decoration: BoxDecoration(color: t.surface),
        child: child,
      ),
    );
  }

  void _fetchNextPage() {
    if (_pagedStatus == ZLoadMoreStatus.loading ||
        _pagedStatus == ZLoadMoreStatus.noMore) {
      return;
    }
    _loadTimer?.cancel();
    setState(() => _pagedStatus = ZLoadMoreStatus.loading);
    _loadTimer = Timer(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      if (_page == 1) {
        setState(() {
          _page = 2;
          _items.addAll(['CA1712 杭州萧山 → 北京首都', 'G18 上海虹桥 → 北京南']);
          _pagedStatus = ZLoadMoreStatus.idle;
        });
      } else if (_failOnce) {
        setState(() {
          _failOnce = false;
          _pagedStatus = ZLoadMoreStatus.error;
        });
      } else {
        setState(() {
          _page = 3;
          _items.addAll(['CZ3582 杭州萧山 → 广州白云']);
          _pagedStatus = ZLoadMoreStatus.noMore;
        });
      }
    });
  }

  void _resetPagedList() {
    _loadTimer?.cancel();
    setState(() {
      _items
        ..clear()
        ..addAll(['G1372 杭州东 → 北京南', 'MU5104 上海虹桥 → 北京首都']);
      _page = 1;
      _failOnce = true;
      _pagedStatus = ZLoadMoreStatus.idle;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isZh = Localizations.localeOf(context).languageCode == 'zh';

    return DemoPageScaffold(
      title: isZh ? 'LoadMore 加载更多' : 'LoadMore',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: ZSpacing.s2,
            runSpacing: ZSpacing.s2,
            children: [
              for (final s in ZLoadMoreStatus.values)
                ZFilterChip(
                  label: s.name,
                  selected: _status == s,
                  onTap: () => setState(() => _status = s),
                ),
            ],
          ),
          DemoSection(
            title: isZh ? '当前交互态' : 'Interactive Preview',
            description: isZh
                ? '使用上方筛选芯片切换任意状态，点击 idle 或 error 条可触发加载'
                : 'Switch states above and tap idle or error to trigger actions',
            child: _card(
              context,
              ZLoadMore(
                status: _status,
                onLoadMore: () =>
                    setState(() => _status = ZLoadMoreStatus.loading),
                onRetry: () =>
                    setState(() => _status = ZLoadMoreStatus.loading),
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '真实分页列表模拟' : 'Simulated Paged List',
            description: isZh
                ? '依次体验：第 1 页加载 → 第 2 页模拟失败点击重试 → 第 3 页到底 noMore'
                : 'Walk through load, error retry, and noMore end state',
            child: _card(
              context,
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < _items.length; i++)
                    ZListTile(
                      title: _items[i],
                      subtitle: '第 ${i ~/ 2 + 1} 页行程记录',
                      leading: const Icon(Icons.confirmation_number_outlined),
                      showDivider: true,
                    ),
                  ZLoadMore(
                    status: _pagedStatus,
                    idleText: '点击加载第 ${_page + 1} 页',
                    errorText: '网络抖动导致加载失败，点击重试',
                    noMoreText: '已展示全部 ${_items.length} 条行程',
                    onLoadMore: _fetchNextPage,
                    onRetry: _fetchNextPage,
                  ),
                  if (_pagedStatus == ZLoadMoreStatus.noMore)
                    Padding(
                      padding: const EdgeInsets.only(bottom: ZSpacing.s3),
                      child: Center(
                        child: ZBaseButton(
                          label: '重置分页演示',
                          size: ZBaseButtonSize.sm,
                          variant: ZBaseButtonVariant.outlined,
                          onPressed: _resetPagedList,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '自定义各状态文案' : 'Custom Status Text',
            description: isZh
                ? '按业务语义覆写 idle / loading / error / noMore 提示文案'
                : 'Override default localized copy per state',
            child: _card(
              context,
              Column(
                children: [
                  ZLoadMore(
                    status: ZLoadMoreStatus.idle,
                    idleText: '上拉或轻触查看更多历史订单',
                    onLoadMore: () => showZToast(context, '触发加载'),
                  ),
                  const ZLoadMore(
                    status: ZLoadMoreStatus.noMore,
                    noMoreText: '仅展示近 6 个月差旅记录',
                  ),
                ],
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '隐藏两侧分割线' : 'Without Divider Lines',
            description: isZh
                ? '设置 showDividerLines: false 呈现极简居中文字到底提示'
                : 'Set showDividerLines: false for plain centered footer copy',
            child: _card(
              context,
              const ZLoadMore(
                status: ZLoadMoreStatus.noMore,
                showDividerLines: false,
                noMoreText: '— 我是有底线的 —',
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '全部状态一览' : 'All States',
            description: isZh
                ? '同屏对比 4 种状态的文字颜色、高度与指示器对齐'
                : 'Side-by-side overview of all 4 ZLoadMoreStatus states',
            child: Column(
              children: [
                for (final s in ZLoadMoreStatus.values) ...[
                  _card(
                    context,
                    ZLoadMore(
                      status: s,
                      onLoadMore: () => showZToast(context, '触发加载更多'),
                      onRetry: () => showZToast(context, '触发重试'),
                    ),
                  ),
                  const SizedBox(height: ZSpacing.s2),
                ],
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '单页筛选直接到底' : 'Single-Page End State',
            description: isZh
                ? '当筛选结果不足一页时直接展示 noMore 作为列表收尾'
                : 'Use noMore directly when results fit on a single page',
            child: _card(
              context,
              Column(
                children: [
                  ZListTile(
                    title: '仅筛选到 1 条合规方案',
                    subtitle: 'G20 · 08:00 杭州东 → 北京南',
                    isLink: true,
                    onTap: () => showZToast(context, '查看详情'),
                  ),
                  const ZLoadMore(
                    status: ZLoadMoreStatus.noMore,
                    noMoreText: '共 1 条结果，已全部展示',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
