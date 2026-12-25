import 'package:flutter/material.dart';
import 'package:zui/zui.dart';
import 'package:zui_showcase/zui_showcase.dart';

import '../widgets/demo_scaffold.dart';

/// Avatar 头像独立演示页，挂载共享的 `ZAvatarShowcase`。
class AvatarDemoPage extends StatelessWidget {
  const AvatarDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  Widget build(BuildContext context) {
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    final entry = ZShowcaseCatalog.entryForRoute(ZShowcaseCatalog.avatar);

    return DemoPageScaffold(
      title: entry.localizedLabel(isZh),
      themeController: themeController,
      body: const ZAvatarShowcase(),
    );
  }
}
