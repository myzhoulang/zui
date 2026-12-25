import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../l10n/z_showcase_strings.dart';
import '../widgets/z_showcase_section.dart';

/// Shared stateful showcase for `ZCountDown`.
class ZCountDownShowcase extends StatefulWidget {
  const ZCountDownShowcase({super.key});

  @override
  State<ZCountDownShowcase> createState() => _ZCountDownShowcaseState();
}

class _ZCountDownShowcaseState extends State<ZCountDownShowcase> {
  final ZCountDownController _controller = ZCountDownController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ZShowcaseStrings.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ZShowcaseSection(
          title: s.pick('基础格式与色块样式', 'Formats & Block Variant'),
          description: s.pick(
            '基于 Timer.periodic 实现，归零与卸载自动销毁',
            'Driven by Timer.periodic and cleaned up on finish/dispose',
          ),
          child: const ZShowcaseCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                ZCountDown(
                  duration: Duration(hours: 2, minutes: 15, seconds: 30),
                  autoStart: false,
                ),
                SizedBox(height: ZSpacing.s3),
                ZCountDown(
                  duration:
                      Duration(days: 1, hours: 6, minutes: 20, seconds: 8),
                  format: ZCountDownFormat.dhms,
                  variant: ZCountDownVariant.block,
                  autoStart: false,
                ),
                SizedBox(height: ZSpacing.s3),
                ZCountDown(
                  duration: Duration(minutes: 14, seconds: 59),
                  format: ZCountDownFormat.ms,
                  variant: ZCountDownVariant.block,
                  tone: ZCountDownTone.danger,
                  autoStart: false,
                ),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('控制器（开始 / 暂停 / 重置）', 'Controller'),
          child: ZShowcaseCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                ZCountDown(
                  duration: const Duration(seconds: 60),
                  format: ZCountDownFormat.seconds,
                  variant: ZCountDownVariant.block,
                  autoStart: false,
                  controller: _controller,
                ),
                const SizedBox(height: ZSpacing.s3),
                Wrap(
                  spacing: ZSpacing.s2,
                  runSpacing: ZSpacing.s2,
                  children: [
                    ZBaseButton(
                      label: s.pick('开始', 'Start'),
                      type: ZBaseButtonType.primary,
                      size: ZBaseButtonSize.sm,
                      onPressed: _controller.start,
                    ),
                    ZBaseButton(
                      label: s.pick('暂停', 'Pause'),
                      size: ZBaseButtonSize.sm,
                      onPressed: _controller.pause,
                    ),
                    ZBaseButton(
                      label: s.pick('重置', 'Reset'),
                      size: ZBaseButtonSize.sm,
                      onPressed: () =>
                          _controller.reset(const Duration(seconds: 60)),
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
