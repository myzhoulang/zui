import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// Skeleton 骨架屏独立演示页（覆盖基础形状、流光开关、加载过渡与全部 3 种预设）。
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

  Widget _card(BuildContext context, Widget child) {
    final t = context.zTokens;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: const BorderRadius.all(Radius.circular(ZRadius.lg)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(ZSpacing.s4),
        child: child,
      ),
    );
  }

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
            runSpacing: ZSpacing.s2,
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
            title: isZh ? '基础骨架形状（4 Shapes）' : 'Basic Shapes',
            description: isZh
                ? '组合 rect、rounded、pill 与 circle 搭建任意自定义占位布局'
                : 'Combine rect, rounded, pill, and circle primitives',
            child: _card(
              context,
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ZSkeleton(
                    width: 48,
                    height: 48,
                    shape: ZSkeletonShape.circle,
                    animate: _animate,
                  ),
                  const SizedBox(width: ZSpacing.s3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ZSkeleton(
                          width: 120,
                          height: 16,
                          shape: ZSkeletonShape.rect,
                          animate: _animate,
                        ),
                        const SizedBox(height: ZSpacing.s2),
                        ZSkeleton(
                          width: double.infinity,
                          height: 14,
                          shape: ZSkeletonShape.rounded,
                          animate: _animate,
                        ),
                        const SizedBox(height: ZSpacing.s2),
                        ZSkeleton(
                          width: 96,
                          height: 22,
                          shape: ZSkeletonShape.pill,
                          animate: _animate,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '流光动画 vs 静态占位对比' : 'Shimmer vs Static',
            description: isZh
                ? '低端机或减少动态效果偏好下可显式关闭 animate 保持低开销'
                : 'Turn animate off when reduced motion is preferred',
            child: _card(
              context,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isZh ? '流光动画（animate: true）' : 'Animated (true)',
                    textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                    style: ZTextStyles.caption.copyWith(color: t.textSecondary),
                  ),
                  const SizedBox(height: ZSpacing.s2),
                  const ZSkeleton(
                    width: double.infinity,
                    height: 18,
                    animate: true,
                  ),
                  const SizedBox(height: ZSpacing.s3),
                  Text(
                    isZh ? '静态占位（animate: false）' : 'Static (false)',
                    textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                    style: ZTextStyles.caption.copyWith(color: t.textSecondary),
                  ),
                  const SizedBox(height: ZSpacing.s2),
                  const ZSkeleton(
                    width: double.infinity,
                    height: 18,
                    animate: false,
                  ),
                ],
              ),
            ),
          ),
          DemoSection(
            title:
                isZh ? '单块加载平滑过渡（AnimatedSwitcher）' : 'Smooth Loading Toggle',
            description: isZh
                ? '切换顶部“加载中”芯片，观察骨架淡出并替换为真实行程文本'
                : 'Toggle the top chip to cross-fade from bone to real content',
            child: _card(
              context,
              ZSkeleton(
                width: double.infinity,
                height: 24,
                loading: _loading,
                animate: _animate,
                child: Text(
                  'G1372 杭州东 08:30 → 北京南 12:48 · 二等座 ¥553',
                  textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                  style: ZTextStyles.body.copyWith(color: t.textPrimary),
                ),
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '列表预设（listItem）' : 'List Item Preset',
            description: isZh
                ? '支持带头像与无头像两种商旅列表骨架结构'
                : 'Supports both avatar and plain list skeleton layouts',
            child: _card(
              context,
              ZSkeletonGroup(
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
          DemoSection(
            title: isZh ? '卡片预设（card）' : 'Card Preset',
            description: isZh
                ? '内置标题、两行摘要与双按钮胶囊底部的完整卡片骨架'
                : 'Full card placeholder including title, copy, and dual pill actions',
            child: ZSkeletonGroup(
              loading: _loading,
              animate: _animate,
              preset: ZSkeletonPreset.card,
              count: 1,
              child: _card(
                context,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '差旅审批单已通过',
                      textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                      style: ZTextStyles.section.copyWith(color: t.textPrimary),
                    ),
                    const SizedBox(height: ZSpacing.s2),
                    Text(
                      '您的出差申请已完成审批，可在订单中心直接出票。',
                      textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                      style: ZTextStyles.body.copyWith(color: t.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '表单预设（form）' : 'Form Preset',
            description: isZh
                ? '左标签右输入的表单加载占位，避免数据到达后高度跳动'
                : 'Label-and-value placeholder preventing layout jump on load',
            child: _card(
              context,
              ZSkeletonGroup(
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
        ],
      ),
    );
  }
}
