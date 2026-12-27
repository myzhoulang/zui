import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

/// Lightweight section container used by shared showcase demos so they adapt
/// cleanly to both full-page `DemoPageScaffold` layouts and Widgetbook canvases.
class ZShowcaseSection extends StatelessWidget {
  const ZShowcaseSection({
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

/// Surface card container for grouping showcase items.
class ZShowcaseCard extends StatelessWidget {
  const ZShowcaseCard({
    super.key,
    required this.child,
    this.padding,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final content =
        padding != null ? Padding(padding: padding!, child: child) : child;
    return ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(ZRadius.lg)),
      child: DecoratedBox(
        decoration: BoxDecoration(color: t.surface),
        child: content,
      ),
    );
  }
}

/// Pill-shaped action tile used by trigger-based showcase demos.
class ZShowcasePillTile extends StatelessWidget {
  const ZShowcasePillTile({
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

/// Optional host capabilities injected by apps (such as brightness toggling)
/// for self-scaffolded showcases.
class ZShowcaseHost extends InheritedWidget {
  const ZShowcaseHost({
    super.key,
    this.onToggleBrightness,
    required super.child,
  });

  final VoidCallback? onToggleBrightness;

  static ZShowcaseHost? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ZShowcaseHost>();
  }

  @override
  bool updateShouldNotify(ZShowcaseHost oldWidget) {
    return onToggleBrightness != oldWidget.onToggleBrightness;
  }
}
