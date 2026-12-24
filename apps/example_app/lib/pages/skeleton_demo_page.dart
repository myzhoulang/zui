import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// Skeleton 骨架屏独立演示页。
class SkeletonDemoPage extends StatefulWidget {
  const SkeletonDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  State<SkeletonDemoPage> createState() => _SkeletonDemoPageState();
}

class _SkeletonDemoPageState extends State<SkeletonDemoPage> {
  bool _loading = true;
  bool _animate = true;

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final isZh = Localizations.localeOf(context).languageCode == 'zh';

    return DemoPageScaffold(
      title: isZh ? 'Skeleton 骨架屏' : 'Skeleton',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: ZSpacing.s2,
            children: [
              ZFilterChip(
                label: _loading ? '加载中（显示骨架）' : '已加载（显示内容）',
                selected: _loading,
                onTap: () => setState(() => _loading = !_loading),
              ),
              ZFilterChip(
                label: _animate ? '流光动画开' : '静态占位',
                selected: _animate,
                onTap: () => setState(() => _animate = !_animate),
              ),
            ],
          ),
          DemoSection(
            title: isZh ? '列表预设（listItem）' : 'List Item Preset',
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: const BorderRadius.all(
                  Radius.circular(ZRadius.lg),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(ZSpacing.s4),
                child: ZSkeletonGroup(
                  loading: _loading,
                  animate: _animate,
                  preset: ZSkeletonPreset.listItem,
                  count: 2,
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ZListTile(
                        title: '杭州东 → 北京南',
                        subtitle: 'G20 · 二等座有票',
                        value: '¥538',
                        leading: Icon(Icons.train_outlined),
                        isLink: true,
                      ),
                      ZListTile(
                        title: '上海虹桥 → 深圳北',
                        subtitle: 'D905 · 动卧余票紧张',
                        value: '¥820',
                        leading: Icon(Icons.train_outlined),
                        isLink: true,
                        showDivider: false,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '卡片预设（card）' : 'Card Preset',
            child: ZSkeletonGroup(
              loading: _loading,
              animate: _animate,
              preset: ZSkeletonPreset.card,
              count: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: t.surface,
                  borderRadius: const BorderRadius.all(
                    Radius.circular(ZRadius.lg),
                  ),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(ZSpacing.s4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '差旅审批单已通过',
                        textHeightBehavior:
                            ZTextStyles.defaultTextHeightBehavior,
                        style: ZTextStyles.section,
                      ),
                      SizedBox(height: ZSpacing.s2),
                      Text(
                        '您的出差申请已完成审批，可在订单中心直接出票。',
                        textHeightBehavior:
                            ZTextStyles.defaultTextHeightBehavior,
                        style: ZTextStyles.body,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '表单预设（form）' : 'Form Preset',
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: const BorderRadius.all(
                  Radius.circular(ZRadius.lg),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(ZSpacing.s4),
                child: ZSkeletonGroup(
                  loading: _loading,
                  animate: _animate,
                  preset: ZSkeletonPreset.form,
                  count: 3,
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ZFormRow(label: '出差人', value: '张三'),
                      ZFormRow(label: '成本中心', value: '研发部'),
                      ZFormRow(
                        label: '预算上限',
                        value: '¥1,200',
                        showDivider: false,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
