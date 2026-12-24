import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

/// 参考 Vant 4 Mobile 风格的组件演示页通用脚手架。
class DemoPageScaffold extends StatelessWidget {
  const DemoPageScaffold({
    super.key,
    required this.title,
    required this.body,
    this.themeController,
    this.scrollable = true,
    this.padding,
  });

  final String title;
  final Widget body;
  final ZThemeController? themeController;
  final bool scrollable;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final controller = themeController;
    final isDark = t.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: t.bgPage,
      appBar: AppBar(
        title: Text(
          title,
          style: ZTextStyles.pageTitle.copyWith(color: t.textPrimary),
        ),
        centerTitle: true,
        backgroundColor: t.surface,
        foregroundColor: t.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(0.5),
          child: ColoredBox(
            color: t.border,
            child: const SizedBox(width: double.infinity, height: 0.5),
          ),
        ),
        actions: controller == null
            ? null
            : [
                IconButton(
                  tooltip: isDark ? '切换亮色' : '切换暗色',
                  icon: Icon(
                    isDark
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined,
                  ),
                  onPressed: () => unawaited(controller.toggleBrightness()),
                ),
              ],
      ),
      body: scrollable
          ? SingleChildScrollView(
              padding: padding ??
                  const EdgeInsets.fromLTRB(
                    ZSpacing.s4,
                    ZSpacing.s4,
                    ZSpacing.s4,
                    ZSpacing.s6 * 2,
                  ),
              child: body,
            )
          : body,
    );
  }
}

/// 演示页分组区块（Vant 4 / Ant Design 风格的小标题 + 可选说明 + 内容区）。
class DemoSection extends StatelessWidget {
  const DemoSection({
    super.key,
    required this.title,
    required this.child,
    this.description,
    this.titlePadding,
    this.contentPadding,
  });

  final String title;
  final String? description;
  final Widget child;
  final EdgeInsetsGeometry? titlePadding;
  final EdgeInsetsGeometry? contentPadding;

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: titlePadding ??
              const EdgeInsets.only(top: ZSpacing.s4, bottom: ZSpacing.s3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                style: ZTextStyles.body.copyWith(color: t.textSecondary),
              ),
              if (description != null) ...[
                const SizedBox(height: ZSpacing.s1),
                Text(
                  description!,
                  textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                  style: ZTextStyles.caption.copyWith(color: t.textTertiary),
                ),
              ],
            ],
          ),
        ),
        Padding(
          padding: contentPadding ?? EdgeInsets.zero,
          child: child,
        ),
      ],
    );
  }
}

/// Vant 4 风格的圆角胶囊列表项（可用于导航入口与反馈触发项）。
class DemoPillTile extends StatelessWidget {
  const DemoPillTile({
    super.key,
    required this.label,
    required this.onTap,
    this.subtitle,
  });

  final String label;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    return Material(
      color: t.surface,
      borderRadius: const BorderRadius.all(Radius.circular(ZRadius.pill)),
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(ZRadius.pill)),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ZSpacing.s4 + 4,
            vertical: ZSpacing.s3 + 2,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                      style: ZTextStyles.body.copyWith(
                        fontWeight: FontWeight.w600,
                        color: t.textPrimary,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        textHeightBehavior:
                            ZTextStyles.defaultTextHeightBehavior,
                        style: ZTextStyles.caption.copyWith(
                          color: t.textTertiary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: t.textTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
