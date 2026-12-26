import 'package:flutter/material.dart';
import 'package:zui/zui.dart';
import 'package:zui_showcase/zui_showcase.dart';

import '../widgets/demo_scaffold.dart';

/// Tooltip 文字提示独立演示页，挂载共享的 `ZTooltipShowcase`。
class TooltipDemoPage extends StatelessWidget {
  const TooltipDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  Widget build(BuildContext context) {
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    final entry = ZShowcaseCatalog.entryForRoute(ZShowcaseCatalog.tooltip);

    return DemoPageScaffold(
      title: entry.localizedLabel(isZh),
      themeController: themeController,
      body: const ZTooltipShowcase(),
    );
  }
}
