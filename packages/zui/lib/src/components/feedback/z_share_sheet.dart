import 'package:flutter/material.dart';

import '../../core/l10n/z_locale_controller.dart';
import '../../core/theme/theme.dart';
import '../../internal/z_pressable.dart';
import 'z_bottom_sheet.dart';

/// [ZShareSheet] 分享渠道选项。
class ZShareOption {
  const ZShareOption({
    required this.id,
    required this.label,
    required this.icon,
    this.description,
    this.iconColor,
    this.iconBackgroundColor,
    this.disabled = false,
    this.onTap,
  });

  final String id;
  final String label;
  final Widget icon;
  final String? description;
  final Color? iconColor;
  final Color? iconBackgroundColor;
  final bool disabled;
  final VoidCallback? onTap;
}

/// 分享面板（对应 `TODOS.md NATIVE-013` 纯 Flutter 分享 Port，底层复用 [ZBottomSheet]）。
///
/// 支持单行 [options] 或多行 [rows] 横向滚动渠道矩阵，也可作为内联面板直接使用。
class ZShareSheet extends StatelessWidget {
  const ZShareSheet({
    super.key,
    this.options,
    this.rows,
    this.title,
    this.subtitle,
    this.cancelText,
    this.showCancel = true,
    this.onSelect,
    this.onCancel,
  }) : assert(
          options != null || rows != null,
          'ZShareSheet requires non-empty options or rows.',
        );

  final List<ZShareOption>? options;
  final List<List<ZShareOption>>? rows;
  final String? title;
  final String? subtitle;
  final String? cancelText;
  final bool showCancel;
  final ValueChanged<ZShareOption>? onSelect;
  final VoidCallback? onCancel;

  static Key optionKey(String id) => ValueKey<String>('z_share_option_$id');
  static const Key cancelButtonKey = ValueKey<String>('z_share_sheet_cancel');

  List<List<ZShareOption>> get _resolvedRows {
    if (rows != null && rows!.isNotEmpty) {
      return rows!;
    }
    assert(
      options != null && options!.isNotEmpty,
      'ZShareSheet requires non-empty options or rows.',
    );
    return <List<ZShareOption>>[options!];
  }

  /// 通过 [showZBottomSheet] 弹出分享面板，返回用户点击的 [ZShareOption]（取消则返回 `null`）。
  static Future<ZShareOption?> show({
    required BuildContext context,
    List<ZShareOption>? options,
    List<List<ZShareOption>>? rows,
    String? title,
    String? subtitle,
    String? cancelText,
    bool showCancel = true,
    bool barrierDismissible = true,
    bool enableDrag = true,
    bool useSafeArea = true,
    bool useRootNavigator = false,
    ValueChanged<ZShareOption>? onSelect,
  }) {
    return showZShareSheet(
      context: context,
      options: options,
      rows: rows,
      title: title,
      subtitle: subtitle,
      cancelText: cancelText,
      showCancel: showCancel,
      barrierDismissible: barrierDismissible,
      enableDrag: enableDrag,
      useSafeArea: useSafeArea,
      useRootNavigator: useRootNavigator,
      onSelect: onSelect,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final bs = t.bottomSheet;
    final effectiveCancelText = cancelText ?? context.zL10n.actionCancel;
    final resolvedRows = _resolvedRows;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: bs.bg,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(ZRadius.lg),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null || subtitle != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                ZSpacing.s4,
                ZSpacing.s4,
                ZSpacing.s4,
                ZSpacing.s2,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (title != null)
                    Text(
                      title!,
                      textAlign: TextAlign.center,
                      textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                      style: ZTextStyles.section.copyWith(
                        color: t.textPrimary,
                      ),
                    ),
                  if (subtitle != null) ...[
                    const SizedBox(height: ZSpacing.s1),
                    Text(
                      subtitle!,
                      textAlign: TextAlign.center,
                      textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                      style: ZTextStyles.caption.copyWith(
                        color: t.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          _ZShareRows(
            rows: resolvedRows,
            onSelect: (option) {
              option.onTap?.call();
              onSelect?.call(option);
            },
          ),
          if (showCancel) ...[
            SizedBox(
              height: bs.cancelGapHeight,
              child: ColoredBox(color: bs.cancelGapBg),
            ),
            ZPressable(
              key: ZShareSheet.cancelButtonKey,
              normalColor: bs.bg,
              pressedColor: bs.actionPressedBg,
              minHeight: bs.actionMinHeight,
              onTap: onCancel ?? () {},
              child: Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: bs.paddingH,
                    vertical: bs.paddingV,
                  ),
                  child: Text(
                    effectiveCancelText,
                    textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                    style: ZTextStyles.section.copyWith(
                      color: bs.cancelTextColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 顶层门面函数，基于 [showZBottomSheet] 弹出分享面板。
Future<ZShareOption?> showZShareSheet({
  required BuildContext context,
  List<ZShareOption>? options,
  List<List<ZShareOption>>? rows,
  String? title,
  String? subtitle,
  String? cancelText,
  bool showCancel = true,
  bool barrierDismissible = true,
  bool enableDrag = true,
  bool useSafeArea = true,
  bool useRootNavigator = false,
  ValueChanged<ZShareOption>? onSelect,
}) {
  assert(
    (options != null && options.isNotEmpty) ||
        (rows != null && rows.isNotEmpty),
    'showZShareSheet requires non-empty options or rows.',
  );
  final resolvedRows =
      (rows != null && rows.isNotEmpty) ? rows : <List<ZShareOption>>[options!];
  final effectiveCancelText = cancelText ?? context.zL10n.actionCancel;

  return showZBottomSheet<ZShareOption>(
    context: context,
    title: title,
    subtitle: subtitle,
    showCloseButton: false,
    barrierDismissible: barrierDismissible,
    enableDrag: enableDrag,
    useSafeArea: useSafeArea,
    useRootNavigator: useRootNavigator,
    builder: (sheetContext) {
      return _ZShareRows(
        rows: resolvedRows,
        onSelect: (option) {
          option.onTap?.call();
          onSelect?.call(option);
          Navigator.of(sheetContext).pop<ZShareOption>(option);
        },
      );
    },
    footer: showCancel
        ? Builder(
            builder: (footerContext) {
              final bs = footerContext.zTokens.bottomSheet;
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: bs.cancelGapHeight,
                    child: ColoredBox(color: bs.cancelGapBg),
                  ),
                  ZPressable(
                    key: ZShareSheet.cancelButtonKey,
                    normalColor: bs.bg,
                    pressedColor: bs.actionPressedBg,
                    minHeight: bs.actionMinHeight,
                    onTap: () => Navigator.of(footerContext).maybePop(),
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: bs.paddingH,
                          vertical: bs.paddingV,
                        ),
                        child: Text(
                          effectiveCancelText,
                          textHeightBehavior:
                              ZTextStyles.defaultTextHeightBehavior,
                          style: ZTextStyles.section.copyWith(
                            color: bs.cancelTextColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          )
        : null,
  );
}

class _ZShareRows extends StatelessWidget {
  const _ZShareRows({
    required this.rows,
    required this.onSelect,
  });

  final List<List<ZShareOption>> rows;
  final ValueChanged<ZShareOption> onSelect;

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var r = 0; r < rows.length; r++) ...[
          if (r > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: ZSpacing.s4),
              child: SizedBox(
                height: 0.5,
                child: ColoredBox(color: t.border),
              ),
            ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: ZSpacing.s3,
              vertical: ZSpacing.s4,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < rows[r].length; i++) ...[
                  if (i > 0) const SizedBox(width: ZSpacing.s2),
                  _ZShareOptionTile(
                    option: rows[r][i],
                    onSelect: onSelect,
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _ZShareOptionTile extends StatelessWidget {
  const _ZShareOptionTile({
    required this.option,
    required this.onSelect,
  });

  final ZShareOption option;
  final ValueChanged<ZShareOption> onSelect;

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final disabled = option.disabled;
    final iconBg =
        disabled ? t.disabledBg : (option.iconBackgroundColor ?? t.bgPage);
    final iconFg =
        disabled ? t.disabledText : (option.iconColor ?? t.textPrimary);
    final labelColor = disabled ? t.disabledText : t.textPrimary;

    return SizedBox(
      width: 76,
      child: ZPressable(
        key: ZShareSheet.optionKey(option.id),
        disabled: disabled,
        borderRadius: const BorderRadius.all(Radius.circular(ZRadius.md)),
        pressedOpacity: 0.65,
        semanticLabel: option.label,
        onTap: disabled ? null : () => onSelect(option),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: ZSpacing.s1),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 48,
                height: 48,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: iconBg,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: IconTheme(
                      data: IconThemeData(size: 24, color: iconFg),
                      child: option.icon,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: ZSpacing.s2),
              Text(
                option.label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                style: ZTextStyles.caption.copyWith(color: labelColor),
              ),
              if (option.description != null &&
                  option.description!.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  option.description!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                  style: ZTextStyles.tag.copyWith(
                    color: disabled ? t.disabledText : t.textTertiary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
