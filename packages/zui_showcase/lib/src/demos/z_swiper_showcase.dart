import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../l10n/z_showcase_strings.dart';
import '../widgets/z_showcase_section.dart';

/// Shared stateful showcase for `ZSwiper`.
class ZSwiperShowcase extends StatefulWidget {
  const ZSwiperShowcase({super.key});

  @override
  State<ZSwiperShowcase> createState() => _ZSwiperShowcaseState();
}

class _ZSwiperShowcaseState extends State<ZSwiperShowcase> {
  final ZSwiperController _controller = ZSwiperController();
  int _current = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ZShowcaseStrings.of(context);
    final t = context.zTokens;

    final slides = <Widget>[
      ColoredBox(
        color: t.primarySoft,
        child: Center(
          child: Text(
            s.pick('商旅首页横幅 1', 'Travel Banner 1'),
            style: ZTextStyles.section.copyWith(color: t.primary),
          ),
        ),
      ),
      ColoredBox(
        color: t.warningSoft,
        child: Center(
          child: Text(
            s.pick('差规升级提醒 2', 'Policy Update 2'),
            style: ZTextStyles.section.copyWith(color: t.warning),
          ),
        ),
      ),
      ColoredBox(
        color: t.successSoft,
        child: Center(
          child: Text(
            s.pick('电子发票归集 3', 'Auto E-Invoice 3'),
            style: ZTextStyles.section.copyWith(color: t.success),
          ),
        ),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ZShowcaseSection(
          title: s.pick('基础轮播与控制器', 'Basic Swiper & Controls'),
          description: s.pick(
            '当前页：${_current + 1} / ${slides.length}',
            'Current page: ${_current + 1} / ${slides.length}',
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ZSwiper(
                controller: _controller,
                height: 140,
                loop: true,
                onPageChanged: (idx) => setState(() => _current = idx),
                children: slides,
              ),
              const SizedBox(height: ZSpacing.s3),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ZBaseButton(
                    label: s.pick('上一页', 'Prev'),
                    size: ZBaseButtonSize.sm,
                    onPressed: _controller.previous,
                  ),
                  const SizedBox(width: ZSpacing.s3),
                  ZBaseButton(
                    label: s.pick('下一页', 'Next'),
                    type: ZBaseButtonType.primary,
                    size: ZBaseButtonSize.sm,
                    onPressed: _controller.next,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
