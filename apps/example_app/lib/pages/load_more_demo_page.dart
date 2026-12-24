import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// LoadMore 加载更多独立演示页。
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

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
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
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: const BorderRadius.all(
                  Radius.circular(ZRadius.lg),
                ),
              ),
              child: ZLoadMore(
                status: _status,
                onLoadMore: () =>
                    setState(() => _status = ZLoadMoreStatus.loading),
                onRetry: () =>
                    setState(() => _status = ZLoadMoreStatus.loading),
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '全部状态一览' : 'All States',
            child: Column(
              children: [
                for (final s in ZLoadMoreStatus.values) ...[
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: t.surface,
                      borderRadius: const BorderRadius.all(
                        Radius.circular(ZRadius.lg),
                      ),
                    ),
                    child: ZLoadMore(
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
        ],
      ),
    );
  }
}
