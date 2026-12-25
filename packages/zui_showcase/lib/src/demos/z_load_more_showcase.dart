import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../l10n/z_showcase_strings.dart';
import '../widgets/z_showcase_section.dart';

/// Shared stateful showcase for `ZLoadMore`.
///
/// Uses localized status labels instead of raw Dart enum names and completes
/// loading transitions via a timer so interactive previews never hang.
class ZLoadMoreShowcase extends StatefulWidget {
  const ZLoadMoreShowcase({
    super.key,
    this.loadDuration = const Duration(milliseconds: 900),
  });

  final Duration loadDuration;

  static const Key interactiveLoadMoreKey = Key('z_load_more_interactive');
  static const Key pagedLoadMoreKey = Key('z_load_more_paged');

  @override
  State<ZLoadMoreShowcase> createState() => _ZLoadMoreShowcaseState();
}

class _ZLoadMoreShowcaseState extends State<ZLoadMoreShowcase> {
  ZLoadMoreStatus _status = ZLoadMoreStatus.idle;
  int _pagedItemCount = 2;
  int _page = 1;
  bool _failOnce = true;
  ZLoadMoreStatus _pagedStatus = ZLoadMoreStatus.idle;
  Timer? _interactiveTimer;
  Timer? _pagedTimer;

  @override
  void dispose() {
    _interactiveTimer?.cancel();
    _pagedTimer?.cancel();
    super.dispose();
  }

  void _triggerInteractiveLoad({required bool fromError}) {
    _interactiveTimer?.cancel();
    setState(() => _status = ZLoadMoreStatus.loading);
    _interactiveTimer = Timer(widget.loadDuration, () {
      if (!mounted) return;
      setState(() {
        _status = fromError ? ZLoadMoreStatus.idle : ZLoadMoreStatus.noMore;
      });
    });
  }

  void _selectStatus(ZLoadMoreStatus next) {
    _interactiveTimer?.cancel();
    setState(() => _status = next);
  }

  void _fetchNextPage() {
    if (_pagedStatus == ZLoadMoreStatus.loading ||
        _pagedStatus == ZLoadMoreStatus.noMore) {
      return;
    }
    _pagedTimer?.cancel();
    setState(() => _pagedStatus = ZLoadMoreStatus.loading);
    _pagedTimer = Timer(widget.loadDuration, () {
      if (!mounted) return;
      if (_page == 1) {
        setState(() {
          _page = 2;
          _pagedItemCount = 4;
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
          _pagedItemCount = 5;
          _pagedStatus = ZLoadMoreStatus.noMore;
        });
      }
    });
  }

  void _resetPagedList() {
    _pagedTimer?.cancel();
    setState(() {
      _pagedItemCount = 2;
      _page = 1;
      _failOnce = true;
      _pagedStatus = ZLoadMoreStatus.idle;
    });
  }

  List<String> _pagedItems(ZShowcaseStrings s) {
    final all = <String>[
      s.pick('G1372 杭州东 → 北京南', 'G1372 Hangzhou East → Beijing South'),
      s.pick('MU5104 上海虹桥 → 北京首都', 'MU5104 Shanghai Hongqiao → Beijing'),
      s.pick('CA1712 杭州萧山 → 北京首都', 'CA1712 Hangzhou → Beijing Capital'),
      s.pick('G18 上海虹桥 → 北京南', 'G18 Shanghai Hongqiao → Beijing South'),
      s.pick('CZ3582 杭州萧山 → 广州白云', 'CZ3582 Hangzhou → Guangzhou Baiyun'),
    ];
    return all.take(_pagedItemCount).toList();
  }

  @override
  Widget build(BuildContext context) {
    final s = ZShowcaseStrings.of(context);
    final items = _pagedItems(s);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: ZSpacing.s2,
          runSpacing: ZSpacing.s2,
          children: [
            for (final status in ZLoadMoreStatus.values)
              ZFilterChip(
                label: s.loadMoreStatusLabel(status),
                selected: _status == status,
                onTap: () => _selectStatus(status),
              ),
          ],
        ),
        ZShowcaseSection(
          title: s.pick('当前交互态', 'Interactive Preview'),
          description: s.pick(
            '使用上方筛选芯片切换任意状态，点击可加载或失败条将在模拟请求后自动完成',
            'Switch states above; tapping Load More or Retry completes automatically',
          ),
          child: ZShowcaseCard(
            child: ZLoadMore(
              key: ZLoadMoreShowcase.interactiveLoadMoreKey,
              status: _status,
              onLoadMore: () => _triggerInteractiveLoad(fromError: false),
              onRetry: () => _triggerInteractiveLoad(fromError: true),
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('真实分页列表模拟', 'Simulated Paged List'),
          description: s.pick(
            '依次体验：第 1 页加载 → 第 2 页模拟失败点击重试 → 第 3 页全部加载完成',
            'Walk through page load, simulated error retry, and completed end state',
          ),
          child: ZShowcaseCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < items.length; i++)
                  ZListTile(
                    title: items[i],
                    subtitle: s.pick(
                      '第 ${i ~/ 2 + 1} 页行程记录',
                      'Page ${i ~/ 2 + 1} itinerary record',
                    ),
                    leading: const Icon(Icons.confirmation_number_outlined),
                    showDivider: true,
                  ),
                ZLoadMore(
                  key: ZLoadMoreShowcase.pagedLoadMoreKey,
                  status: _pagedStatus,
                  idleText: s.pick(
                    '点击加载第 ${_page + 1} 页',
                    'Tap to load page ${_page + 1}',
                  ),
                  errorText: s.pick(
                    '网络抖动导致加载失败，点击重试',
                    'Network hiccup occurred, tap to retry',
                  ),
                  noMoreText: s.pick(
                    '已展示全部 ${items.length} 条行程',
                    'Showing all ${items.length} itineraries',
                  ),
                  onLoadMore: _fetchNextPage,
                  onRetry: _fetchNextPage,
                ),
                if (_pagedStatus == ZLoadMoreStatus.noMore)
                  Padding(
                    padding: const EdgeInsets.only(bottom: ZSpacing.s3),
                    child: Center(
                      child: ZBaseButton(
                        label: s.pick('重置分页演示', 'Reset Paged Demo'),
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
        ZShowcaseSection(
          title: s.pick('自定义各状态文案', 'Custom Status Text'),
          description: s.pick(
            '按业务语义覆写待加载、加载中、失败与全部加载完成提示文案',
            'Override default localized copy per state',
          ),
          child: ZShowcaseCard(
            child: Column(
              children: [
                ZLoadMore(
                  status: ZLoadMoreStatus.idle,
                  idleText: s.pick(
                    '上拉或轻触查看更多历史订单',
                    'Pull up or tap to view older orders',
                  ),
                  onLoadMore: () => showZToast(
                    context,
                    s.pick('触发加载', 'Triggered load more'),
                  ),
                ),
                ZLoadMore(
                  status: ZLoadMoreStatus.noMore,
                  noMoreText: s.pick(
                    '仅展示近 6 个月差旅记录',
                    'Showing travel records from the past 6 months',
                  ),
                ),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('隐藏两侧分割线', 'Without Divider Lines'),
          description: s.pick(
            '关闭两侧分割线，呈现极简居中文字到底提示',
            'Hide side divider lines for plain centered footer copy',
          ),
          child: ZShowcaseCard(
            child: ZLoadMore(
              status: ZLoadMoreStatus.noMore,
              showDividerLines: false,
              noMoreText: s.pick('— 我是有底线的 —', '— End of list —'),
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('全部状态一览', 'All States'),
          description: s.pick(
            '同屏对比 4 种状态的文字颜色、高度与指示器对齐',
            'Compare text color, height, and indicator alignment across all 4 states',
          ),
          child: Column(
            children: [
              for (final status in ZLoadMoreStatus.values) ...[
                ZShowcaseCard(
                  child: ZLoadMore(
                    status: status,
                    onLoadMore: () => showZToast(
                      context,
                      s.pick('触发加载更多', 'Triggered load more'),
                    ),
                    onRetry: () => showZToast(
                      context,
                      s.pick('触发重试', 'Triggered retry'),
                    ),
                  ),
                ),
                const SizedBox(height: ZSpacing.s2),
              ],
            ],
          ),
        ),
        ZShowcaseSection(
          title: s.pick('单页筛选直接到底', 'Single-Page End State'),
          description: s.pick(
            '当筛选结果不足一页时直接展示到底状态作为列表收尾',
            'Show the end state directly when results fit on a single page',
          ),
          child: ZShowcaseCard(
            child: Column(
              children: [
                ZListTile(
                  title: s.pick('仅筛选到 1 条合规方案', '1 compliant option matched'),
                  subtitle: s.pick(
                    'G20 · 08:00 杭州东 → 北京南',
                    'G20 · 08:00 Hangzhou East → Beijing South',
                  ),
                  isLink: true,
                  onTap: () => showZToast(
                    context,
                    s.pick('查看详情', 'Viewing details'),
                  ),
                ),
                ZLoadMore(
                  status: ZLoadMoreStatus.noMore,
                  noMoreText: s.pick(
                    '共 1 条结果，已全部展示',
                    '1 result total, all displayed',
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
