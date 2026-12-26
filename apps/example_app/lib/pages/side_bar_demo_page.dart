import 'package:flutter/material.dart';
import 'package:zui/zui.dart';
import 'package:zui_showcase/zui_showcase.dart';

import '../widgets/demo_scaffold.dart';

/// SideBar 侧边导航独立演示页，挂载共享的 `ZSideBarShowcase`。
class SideBarDemoPage extends StatelessWidget {
  const SideBarDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  Widget build(BuildContext context) {
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    final entry = ZShowcaseCatalog.entryForRoute(ZShowcaseCatalog.sideBar);

    return DemoPageScaffold(
      title: entry.localizedLabel(isZh),
      themeController: themeController,
      body: const ZSideBarShowcase(),
    );
  }
}
