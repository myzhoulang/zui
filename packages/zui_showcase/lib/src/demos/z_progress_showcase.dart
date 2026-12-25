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

  @override
  Widget build(BuildContext context) {
    final s = ZShowcaseStrings.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ZShowcaseSection(
          title: s.pick('线性进度与语义状态', 'Linear & Status'),
          child: const ZShowcaseCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ZProgress(value: 0.45, animate: false),
                SizedBox(height: ZSpacing.s3),
                ZProgress(
                  value: 1.0,
                  status: ZProgressStatus.success,
                  animate: false,
                ),
                SizedBox(height: ZSpacing.s3),
                ZProgress(
                  value: 0.72,
                  status: ZProgressStatus.warning,
                  animate: false,
                ),
                SizedBox(height: ZSpacing.s3),
                ZProgress(
                  value: 0.25,
                  status: ZProgressStatus.danger,
                  animate: false,
                ),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('环形进度与交互调节', 'Circular & Interactive'),
          child: ZShowcaseCard(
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
                      animate: false,
                    ),
                    const ZProgress(
                      value: 0.85,
                      type: ZProgressType.circle,
                      status: ZProgressStatus.success,
                      animate: false,
                    ),
                    const ZProgress(
                      value: 0.5,
                      type: ZProgressType.circle,
                      status: ZProgressStatus.warning,
                      animate: false,
                    ),
                  ],
                ),
                const SizedBox(height: ZSpacing.s4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ZBaseButton(
                      label: '-15%',
                      size: ZBaseButtonSize.sm,
                      onPressed: () => _step(-0.15),
                    ),
                    const SizedBox(width: ZSpacing.s3),
                    ZBaseButton(
                      label: '+15%',
                      type: ZBaseButtonType.primary,
                      size: ZBaseButtonSize.sm,
                      onPressed: () => _step(0.15),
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
