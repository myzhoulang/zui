import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../routes/app_routes.dart';
import '../widgets/demo_scaffold.dart';

/// 参考 Vant 4 Mobile 风格的组件目录导航首页。
class HomeCatalogPage extends StatelessWidget {
  const HomeCatalogPage({
    super.key,
    required this.themeController,
    required this.localeController,
  });

  final ZThemeController themeController;
  final ZLocaleController localeController;

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final l10n = context.zL10n;
    final activePrimary = themeController.primaryColor;
    final isDark = themeController.brightness == Brightness.dark;
    final isZh = localeController.value.languageCode == 'zh';

    return Scaffold(
      backgroundColor: t.bgPage,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            ZSpacing.s4,
            ZSpacing.s6,
            ZSpacing.s4,
            ZSpacing.s6,
          ),
          children: [
            _HeroHeader(isZh: isZh),
            const SizedBox(height: ZSpacing.s4),
            Container(
              padding: const EdgeInsets.all(ZSpacing.s4),
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: const BorderRadius.all(
                  Radius.circular(ZRadius.lg),
                ),
                border: Border.all(color: t.border, width: 0.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.themeSection,
                    textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                    style: ZTextStyles.caption.copyWith(color: t.textSecondary),
                  ),
                  const SizedBox(height: ZSpacing.s2),
                  Wrap(
                    spacing: ZSpacing.s2,
                    runSpacing: ZSpacing.s2,
                    children: [
                      for (final (name, color) in kExampleThemes)
                        ZFilterChip(
                          label: name,
                          selected: activePrimary == color,
                          onTap: () => unawaited(
                            themeController.setPrimaryColor(color),
                          ),
                        ),
                      ZFilterChip(
                        label: 'Dark',
                        selected: isDark,
                        onTap: () => unawaited(
                          themeController.toggleBrightness(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: ZSpacing.s3),
                  Text(
                    l10n.localeSection,
                    textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                    style: ZTextStyles.caption.copyWith(color: t.textSecondary),
                  ),
                  const SizedBox(height: ZSpacing.s2),
                  Wrap(
                    spacing: ZSpacing.s2,
                    children: [
                      ZFilterChip(
                        label: '中文',
                        selected: isZh,
                        onTap: () => unawaited(
                          localeController.setLocale(ZLocaleController.zhCN),
                        ),
                      ),
                      ZFilterChip(
                        label: 'English',
                        selected: !isZh,
                        onTap: () => unawaited(
                          localeController.setLocale(ZLocaleController.enUS),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: ZSpacing.s2),
            for (final group in AppRoutes.componentGroups) ...[
              DemoSection(
                title: group.localizedTitle(isZh),
                titlePadding: const EdgeInsets.only(
                  left: ZSpacing.s2,
                  top: ZSpacing.s4,
                  bottom: ZSpacing.s2 + 2,
                ),
                child: Column(
                  children: [
                    for (var i = 0; i < group.entries.length; i++) ...[
                      if (i > 0) const SizedBox(height: ZSpacing.s2 + 2),
                      DemoPillTile(
                        label: group.entries[i].localizedLabel(isZh),
                        onTap: () => unawaited(
                          Navigator.of(context).pushNamed(
                            group.entries[i].route,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _HeroHeader extends StatelessWidget {
  const _HeroHeader({required this.isZh});

  final bool isZh;

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: ZSpacing.s2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: t.headerGradient,
                  borderRadius: const BorderRadius.all(
                    Radius.circular(ZRadius.md),
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  'Z',
                  style: ZTextStyles.pageTitle.copyWith(
                    color: t.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: ZSpacing.s3),
              Text(
                'ZUI',
                style: ZTextStyles.display.copyWith(
                  fontSize: 28,
                  color: t.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: ZSpacing.s3),
          Text(
            isZh
                ? '轻量、可定制的 Flutter 多端组件库'
                : 'Lightweight, customizable Flutter UI library',
            textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
            style: ZTextStyles.body.copyWith(color: t.textSecondary),
          ),
        ],
      ),
    );
  }
}
