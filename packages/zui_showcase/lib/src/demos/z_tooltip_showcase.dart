import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../l10n/z_showcase_strings.dart';
import '../widgets/z_showcase_section.dart';

/// Shared showcase for `ZTooltip`.
class ZTooltipShowcase extends StatelessWidget {
  const ZTooltipShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    final s = ZShowcaseStrings.of(context);
    final t = context.zTokens;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ZShowcaseSection(
          title: s.pick('点击与长按提示', 'Tap & Long-Press Tooltips'),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: Wrap(
              spacing: ZSpacing.s4,
              runSpacing: ZSpacing.s3,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ZTooltip(
                  message: s.pick(
                    '包含税费与基建燃油费，不含自选保险',
                    'Includes taxes and fuel; insurance excluded.',
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        s.pick('点击说明', 'Tap Hint'),
                        style: ZTextStyles.body.copyWith(color: t.textPrimary),
                      ),
                      const SizedBox(width: ZSpacing.s1),
                      Icon(
                        Icons.info_outline_rounded,
                        size: 16,
                        color: t.textTertiary,
                      ),
                    ],
                  ),
                ),
                ZTooltip(
                  dark: false,
                  placement: ZOverlayPlacement.bottom,
                  message: s.pick(
                    '浅色气泡自动跟随明暗主题',
                    'Light bubble adapts to theme brightness.',
                  ),
                  child: IgnorePointer(
                    child: ZBaseButton(
                      label: s.pick('浅色提示', 'Light Tooltip'),
                      size: ZBaseButtonSize.sm,
                      type: ZBaseButtonType.secondary,
                      onPressed: () {},
                    ),
                  ),
                ),
                ZTooltip(
                  triggerOnLongPress: true,
                  autoDismissDuration: const Duration(seconds: 3),
                  message: s.pick(
                    '长按触发，3 秒后自动收起',
                    'Triggered by long press, auto-dismisses in 3s.',
                  ),
                  child: ZTag(
                    label: s.pick('长按我', 'Long Press'),
                    color: ZTagColor.primary,
                    variant: ZTagVariant.soft,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
