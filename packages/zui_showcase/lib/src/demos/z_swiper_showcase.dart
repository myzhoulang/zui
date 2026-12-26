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
  bool _loop = true;
  bool _autoplay = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildBanner({
    required Color bg,
    required Color accent,
    required IconData icon,
    required String tag,
    required String title,
    required String subtitle,
    required ZTokens t,
    EdgeInsetsGeometry margin = EdgeInsets.zero,
  }) {
    return Padding(
      padding: margin,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(ZRadius.lg),
          border: Border.all(color: accent.withValues(alpha: 0.22), width: 0.5),
        ),
        child: Padding(
          padding: const EdgeInsets.all(ZSpacing.s4),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ZTag(
                      label: tag,
                      color: ZTagColor.primary,
                      variant: ZTagVariant.soft,
                      size: ZTagSize.sm,
                    ),
                    const SizedBox(height: ZSpacing.s2),
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                      style: ZTextStyles.section.copyWith(color: t.textPrimary),
                    ),
                    const SizedBox(height: ZSpacing.s1),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                      style: ZTextStyles.caption.copyWith(
                        color: t.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: ZSpacing.s3),
              SizedBox(
                width: 52,
                height: 52,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: t.surface,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 26, color: accent),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = ZShowcaseStrings.of(context);
    final t = context.zTokens;

    final slides = <Widget>[
      _buildBanner(
        bg: t.primarySoft,
        accent: t.primary,
        icon: Icons.flight_takeoff_rounded,
        tag: s.pick('差旅优选', 'Featured'),
        title: s.pick('商旅机票企业协议价', 'Corporate Airfare Deals'),
        subtitle: s.pick('直连航司退改规则透明', 'Transparent carrier fare rules'),
        t: t,
      ),
      _buildBanner(
        bg: t.warningSoft,
        accent: t.warning,
        icon: Icons.policy_outlined,
        tag: s.pick('规则更新', 'Policy'),
        title: s.pick('差旅标准自动提醒', 'Auto Policy Alerts'),
        subtitle: s.pick('超标部分支持个人补差支付', 'Personal pay for excess fares'),
        t: t,
      ),
      _buildBanner(
        bg: t.successSoft,
        accent: t.success,
        icon: Icons.receipt_long_rounded,
        tag: s.pick('无纸化报销', 'Expense'),
        title: s.pick('电子发票自动归集', 'Automatic E-Invoices'),
        subtitle: s.pick('行程结束后自动推送报销单', 'Synced right after your trip'),
        t: t,
      ),
    ];

    final peekSlides = <Widget>[
      _buildBanner(
        bg: t.primarySoft,
        accent: t.primary,
        icon: Icons.train_rounded,
        tag: s.pick('高铁', 'Rail'),
        title: s.pick('杭州东 → 北京南', 'Hangzhou E → Beijing S'),
        subtitle: s.pick('G12 复兴号 · 4h35m', 'G12 · 4h35m'),
        t: t,
        margin: const EdgeInsets.only(right: ZSpacing.s2),
      ),
      _buildBanner(
        bg: t.successSoft,
        accent: t.success,
        icon: Icons.hotel_rounded,
        tag: s.pick('酒店', 'Hotel'),
        title: s.pick('西湖协议酒店', 'West Lake Partner Hotel'),
        subtitle: s.pick('含双早 · 免费取消', 'Breakfast incl. · Free cancel'),
        t: t,
        margin: const EdgeInsets.only(right: ZSpacing.s2),
      ),
      _buildBanner(
        bg: t.warningSoft,
        accent: t.warning,
        icon: Icons.directions_car_rounded,
        tag: s.pick('用车', 'Ride'),
        title: s.pick('机场接送专车', 'Airport Transfer'),
        subtitle: s.pick('企业月结免垫付', 'Corporate monthly billing'),
        t: t,
        margin: const EdgeInsets.only(right: ZSpacing.s2),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ZShowcaseSection(
          title: s.pick('基础轮播与控制器', 'Basic Swiper & Controls'),
          description: s.pick(
            '当前页：${_current + 1} / ${slides.length}，支持手势滑动、循环与自动轮播',
            'Page ${_current + 1} / ${slides.length}; swipe, loop, or autoplay',
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: ZSpacing.s2,
                runSpacing: ZSpacing.s2,
                children: [
                  ZFilterChip(
                    label: s.pick('循环播放', 'Loop'),
                    selected: _loop,
                    onTap: () => setState(() => _loop = !_loop),
                  ),
                  ZFilterChip(
                    label: s.pick('自动轮播', 'Autoplay'),
                    selected: _autoplay,
                    onTap: () => setState(() => _autoplay = !_autoplay),
                  ),
                ],
              ),
              const SizedBox(height: ZSpacing.s3),
              ZSwiper(
                controller: _controller,
                height: 140,
                loop: _loop,
                autoplay: _autoplay,
                autoplayInterval: const Duration(seconds: 3),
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
        ZShowcaseSection(
          title: s.pick('卡片露出预览（多页联动）', 'Peek Card Carousel'),
          child: ZSwiper(
            height: 124,
            viewportFraction: 0.86,
            borderRadius: BorderRadius.zero,
            showIndicators: false,
            children: peekSlides,
          ),
        ),
      ],
    );
  }
}
