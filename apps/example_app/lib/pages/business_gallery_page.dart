import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zui/zui.dart';
import 'package:zui_showcase/zui_showcase.dart';

import '../routes/app_routes.dart';

class BusinessGalleryPage extends StatelessWidget {
  const BusinessGalleryPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    final isDark = t.brightness == Brightness.dark;
    final travelComponentsEntry =
        ZShowcaseCatalog.entryForRoute(ZShowcaseCatalog.travelComponents);

    return Scaffold(
      backgroundColor: t.bgPage,
      appBar: AppBar(
        title: Text(isZh ? '业务组件演示' : 'Business Components'),
        centerTitle: true,
        backgroundColor: t.surface,
        foregroundColor: t.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: isDark
                ? (isZh ? '切换亮色' : 'Light mode')
                : (isZh ? '切换暗色' : 'Dark mode'),
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
            onPressed: () => unawaited(themeController.toggleBrightness()),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(0.5),
          child: ColoredBox(
            color: t.border,
            child: const SizedBox(width: double.infinity, height: 0.5),
          ),
        ),
      ),
      body: ZRideFlowShowcase(
        header: ZListTile(
          title: travelComponentsEntry.localizedLabel(isZh),
          subtitle: isZh
              ? '城市选择 / 检索卡 / 行程卡 / 审批卡 / 费用明细 / 隐私弹窗'
              : 'City picker, search, journey, approval, price & privacy',
          leading: const Icon(Icons.business_center_outlined),
          tag: const ZTag(label: 'FIGMA', color: ZTagColor.success),
          isLink: true,
          showDivider: false,
          onTap: () => unawaited(
            Navigator.of(context).pushNamed(
              AppRoutes.travelComponents,
            ),
          ),
        ),
      ),
    );
  }
}
