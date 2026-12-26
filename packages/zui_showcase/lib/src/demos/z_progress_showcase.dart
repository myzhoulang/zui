import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../l10n/z_showcase_strings.dart';
import '../widgets/z_showcase_section.dart';

/// Shared stateful showcase for `ZProgress`.
class ZProgressShowcase extends StatefulWidget {
  const ZProgressShowcase({super.key});

  @override
  State<ZProgressShowcase> createState() => _ZProgressShowcaseState();
}

class _ZProgressShowcaseState extends State<ZProgressShowcase> {
  double _progress = 0.6;

  void _step(double delta) {
    setState(() => _progress = (_progress + delta).clamp(0.0, 1.0));
  }

  void _set(double target) {
    setState(() => _progress = target.clamp(0.0, 1.0));
  }

  @override
  Widget build(BuildContext context) {
    final s = ZShowcaseStrings.of(context);
    final t = context.zTokens;

    Widget labeledBar(String label, Widget bar) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
            style: ZTextStyles.caption.copyWith(color: t.textTertiary),
          ),
          const SizedBox(height: ZSpacing.s1),
          bar,
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ZShowcaseSection(
          title: s.pick('线性进度与语义状态', 'Linear & Status'),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                labeledBar(
                  s.pick('默认进度', 'Default'),
                  const ZProgress(value: 0.45),
                ),
                const SizedBox(height: ZSpacing.s3),
                labeledBar(
                  s.pick('审批已完成', 'Completed'),
                  const ZProgress(
                    value: 1.0,
                    status: ZProgressStatus.success,
                  ),
                ),
                const SizedBox(height: ZSpacing.s3),
                labeledBar(
                  s.pick('预算预警', 'Budget Warning'),
                  const ZProgress(
                    value: 0.72,
                    status: ZProgressStatus.warning,
                  ),
                ),
                const SizedBox(height: ZSpacing.s3),
                labeledBar(
                  s.pick('超出差标上限', 'Over Limit'),
                  const ZProgress(
                    value: 0.25,
                    status: ZProgressStatus.danger,
                  ),
                ),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('环形进度与交互调节', 'Circular & Interactive'),
          description: s.pick(
            '切换百分比时自动平滑过渡，支持自定义中心文案',
            'Animates smoothly between values and supports a custom center slot',
          ),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Wrap(
                  spacing: ZSpacing.s4,
                  runSpacing: ZSpacing.s3,
                  alignment: WrapAlignment.center,
                  children: [
                    ZProgress(
                      value: _progress,
                      type: ZProgressType.circle,
                    ),
                    const ZProgress(
                      value: 0.85,
                      type: ZProgressType.circle,
                      status: ZProgressStatus.success,
                    ),
                    ZProgress(
                      value: 0.5,
                      type: ZProgressType.circle,
                      status: ZProgressStatus.warning,
                      center: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '50%',
                            textHeightBehavior:
                                ZTextStyles.defaultTextHeightBehavior,
                            style: ZTextStyles.body.copyWith(
                              color: t.textPrimary,
                              fontWeight: FontWeight.w600,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          Text(
                            s.pick('已用额度', 'Used'),
                            textHeightBehavior:
                                ZTextStyles.defaultTextHeightBehavior,
                            style: ZTextStyles.tag.copyWith(
                              color: t.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: ZSpacing.s4),
                Wrap(
                  spacing: ZSpacing.s2,
                  runSpacing: ZSpacing.s2,
                  alignment: WrapAlignment.center,
                  children: [
                    ZBaseButton(
                      label: '0%',
                      size: ZBaseButtonSize.sm,
                      onPressed: () => _set(0.0),
                    ),
                    ZBaseButton(
                      label: '-15%',
                      size: ZBaseButtonSize.sm,
                      onPressed: () => _step(-0.15),
                    ),
                    ZBaseButton(
                      label: '+15%',
                      type: ZBaseButtonType.primary,
                      size: ZBaseButtonSize.sm,
                      onPressed: () => _step(0.15),
                    ),
                    ZBaseButton(
                      label: '100%',
                      size: ZBaseButtonSize.sm,
                      onPressed: () => _set(1.0),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
