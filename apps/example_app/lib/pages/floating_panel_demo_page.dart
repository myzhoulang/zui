import 'package:flutter/material.dart';
import 'package:zui/zui.dart';
import 'package:zui_showcase/zui_showcase.dart';

import '../widgets/demo_scaffold.dart';

/// FloatingPanel 浮动面板独立演示页，挂载共享的 `ZFloatingPanelShowcase`。
class FloatingPanelDemoPage extends StatelessWidget {
  const FloatingPanelDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  Widget build(BuildContext context) {
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    final entry =
        ZShowcaseCatalog.entryForRoute(ZShowcaseCatalog.floatingPanel);

    return DemoPageScaffold(
      title: entry.localizedLabel(isZh),
      themeController: themeController,
      body: const ZFloatingPanelShowcase(),
    );
  }
}
