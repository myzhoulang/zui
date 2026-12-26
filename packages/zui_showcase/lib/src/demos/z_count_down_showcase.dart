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
  bool _running = false;
  bool _finished = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _start() {
    setState(() {
      _running = true;
      _finished = false;
    });
    _controller.start();
  }

  void _pause() {
    setState(() => _running = false);
    _controller.pause();
  }

  void _reset(Duration duration) {
    setState(() {
      _running = false;
      _finished = false;
    });
    _controller.reset(duration);
  }

  @override
  Widget build(BuildContext context) {
    final s = ZShowcaseStrings.of(context);
    final t = context.zTokens;

    Widget row(String label, Widget countDown) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
            style: ZTextStyles.body.copyWith(color: t.textSecondary),
          ),
          countDown,
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ZShowcaseSection(
          title: s.pick('基础格式与色块样式', 'Formats & Block Variant'),
          description: s.pick(
            '进入页面即实时倒计时，适配活动限购与待支付订单提醒',
            'Runs live on entry for flash offers and payment expiry timers',
          ),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                row(
                  s.pick('时分秒', 'HH:MM:SS'),
                  const ZCountDown(
                    duration: Duration(hours: 2, minutes: 15, seconds: 30),
                  ),
                ),
                const SizedBox(height: ZSpacing.s3),
                row(
                  s.pick('天时分秒色块', 'DD:HH:MM:SS Blocks'),
                  const ZCountDown(
                    duration:
                        Duration(days: 1, hours: 6, minutes: 20, seconds: 8),
                    format: ZCountDownFormat.dhms,
                    variant: ZCountDownVariant.block,
                  ),
                ),
                const SizedBox(height: ZSpacing.s3),
                row(
                  s.pick('紧急支付倒计时', 'Payment Expiry'),
                  const ZCountDown(
                    duration: Duration(minutes: 14, seconds: 59),
                    format: ZCountDownFormat.ms,
                    variant: ZCountDownVariant.block,
                    tone: ZCountDownTone.danger,
                  ),
                ),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('控制器（开始 / 暂停 / 重置）', 'Controller'),
          description: s.pick(
            '可随时启动、暂停、重置，或体验 5 秒归零回调',
            'Start, pause, reset, or run a 5-second finish callback demo',
          ),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    ZCountDown(
                      duration: const Duration(seconds: 60),
                      format: ZCountDownFormat.seconds,
                      variant: ZCountDownVariant.block,
                      autoStart: false,
                      controller: _controller,
                      onFinish: () {
                        if (!mounted) return;
                        setState(() {
                          _running = false;
                          _finished = true;
                        });
                        showZToast(
                          context,
                          s.pick('倒计时已结束', 'Countdown finished'),
                        );
                      },
                    ),
                    const SizedBox(width: ZSpacing.s3),
                    ZTag(
                      label: _finished
                          ? s.pick('已结束', 'Finished')
                          : (_running
                              ? s.pick('运行中', 'Running')
                              : s.pick('已暂停', 'Paused')),
                      color: _finished
                          ? ZTagColor.success
                          : (_running
                              ? ZTagColor.primary
                              : ZTagColor.defaultColor),
                      variant: ZTagVariant.soft,
                      size: ZTagSize.sm,
                    ),
                  ],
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
                      onPressed: _start,
                    ),
                    ZBaseButton(
                      label: s.pick('暂停', 'Pause'),
                      size: ZBaseButtonSize.sm,
                      onPressed: _pause,
                    ),
                    ZBaseButton(
                      label: s.pick('重置 60s', 'Reset 60s'),
                      size: ZBaseButtonSize.sm,
                      onPressed: () => _reset(const Duration(seconds: 60)),
                    ),
                    ZBaseButton(
                      label: s.pick('设 5s 体验结束', '5s Quick Finish'),
                      size: ZBaseButtonSize.sm,
                      onPressed: () {
                        _reset(const Duration(seconds: 5));
                        _start();
                      },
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
