import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

/// 结果页语义状态。
enum ZResultStatus { success, error, warning, info }

/// 通用结果反馈页原语：直连冻结 [ZTokens]，采用 Slot 组合呈现状态图标、标题、说明、详情区与操作按钮。
class ZResult extends StatelessWidget {
  const ZResult({
    super.key,
    this.status = ZResultStatus.info,
    required this.title,
    this.description,
    this.icon,
    this.extra,
    this.primaryAction,
    this.secondaryAction,
    this.padding,
  });

  final ZResultStatus status;
  final String title;
  final String? description;
  final Widget? icon;
  final Widget? extra;
  final Widget? primaryAction;
  final Widget? secondaryAction;
  final EdgeInsetsGeometry? padding;

  (Color bg, Color fg, IconData defaultIcon) _resolveStyle(ZTokens t) {
    Color readable(Color accent) {
      final isDark = t.brightness == Brightness.dark;
      final lum = accent.computeLuminance();
      if (!isDark && lum > 0.45) {
        return Color.lerp(accent, t.textPrimary, 0.55)!;
      }
      if (isDark && lum < 0.12) {
        return Color.lerp(accent, t.textPrimary, 0.55)!;
      }
      return accent;
    }

    return switch (status) {
      ZResultStatus.success => (
          t.successSoft,
          readable(t.success),
          Icons.check_rounded,
        ),
      ZResultStatus.error => (
          t.dangerSoft,
          readable(t.danger),
          Icons.close_rounded,
        ),
      ZResultStatus.warning => (
          t.warningSoft,
          readable(t.warning),
          Icons.priority_high_rounded,
        ),
      ZResultStatus.info => (
          t.primarySoft,
          readable(t.primary),
          Icons.info_outline_rounded,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final (bg, fg, defaultIcon) = _resolveStyle(t);

    final badge = icon ??
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: bg,
            shape: BoxShape.circle,
          ),
          child: Icon(
            defaultIcon,
            size: 32,
            color: fg,
          ),
        );

    return Padding(
      padding: padding ??
          const EdgeInsets.symmetric(
            horizontal: ZSpacing.s4,
            vertical: ZSpacing.s6,
          ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(child: badge),
          const SizedBox(height: ZSpacing.s4),
          Text(
            title,
            textAlign: TextAlign.center,
            textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
            style: ZTextStyles.pageTitle.copyWith(color: t.textPrimary),
          ),
          if (description != null && description!.isNotEmpty) ...[
            const SizedBox(height: ZSpacing.s2),
            Text(
              description!,
              textAlign: TextAlign.center,
              textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
              style: ZTextStyles.body.copyWith(color: t.textSecondary),
            ),
          ],
          if (extra != null) ...[
            const SizedBox(height: ZSpacing.s4),
            extra!,
          ],
          if (primaryAction != null || secondaryAction != null) ...[
            const SizedBox(height: ZSpacing.s6),
            if (primaryAction != null) primaryAction!,
            if (primaryAction != null && secondaryAction != null)
              const SizedBox(height: ZSpacing.s3),
            if (secondaryAction != null) secondaryAction!,
          ],
        ],
      ),
    );
  }
}
