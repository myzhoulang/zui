import 'package:flutter/material.dart';
import 'package:zui/zui.dart';
import 'package:zui_showcase/zui_showcase.dart';

import '../widgets/demo_scaffold.dart';

/// Switch 开关独立演示页，挂载共享的 `ZSwitchShowcase`。
class SwitchDemoPage extends StatelessWidget {
  const SwitchDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  Widget build(BuildContext context) {
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    final entry =
        ZShowcaseCatalog.entryForRoute(ZShowcaseCatalog.switchControl);

    return DemoPageScaffold(
      title: entry.localizedLabel(isZh),
      themeController: themeController,
      body: const ZSwitchShowcase(),
    );
  }
}
