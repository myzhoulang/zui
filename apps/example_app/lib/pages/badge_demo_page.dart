import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// Badge 徽标演示页。
class BadgeDemoPage extends StatelessWidget {
  const BadgeDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  Widget build(BuildContext context) {
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    final t = context.zTokens;
    return DemoPageScaffold(
      title: isZh ? 'Badge 徽标' : 'Badge',
      themeController: themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '数字、红点与上限封顶' : 'Counts, Dots & Max Cap',
            description: isZh
                ? '支持独立胶囊与右上角叠加模式，自动按主题亮度保障对比度'
                : 'Standalone pill and corner overlay with automatic contrast',
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: const BorderRadius.all(
                  Radius.circular(ZRadius.lg),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(ZSpacing.s4),
                child: Wrap(
                  spacing: ZSpacing.s6,
                  runSpacing: ZSpacing.s4,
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
                    ZBadge.dot(
                      child: Icon(
                        Icons.chat_bubble_outline,
                        color: t.textPrimary,
                      ),
                    ),
                    const ZBadge(content: 'NEW', tone: ZBadgeTone.primary),
                    const ZBadge(content: 'HOT', tone: ZBadgeTone.warning),
                    const ZBadge(content: 'OK', tone: ZBadgeTone.success),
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
