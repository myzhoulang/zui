import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../l10n/z_showcase_strings.dart';
import '../widgets/z_showcase_section.dart';

/// Shared showcase for `ZGrid`.
class ZGridShowcase extends StatefulWidget {
  const ZGridShowcase({super.key});

  @override
  State<ZGridShowcase> createState() => _ZGridShowcaseState();
}

class _ZGridShowcaseState extends State<ZGridShowcase> {
  String _last = '';

  @override
  Widget build(BuildContext context) {
    final s = ZShowcaseStrings.of(context);
    final t = context.zTokens;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ZShowcaseSection(
          title: s.pick('基础四列宫格', '4-Column Grid'),
          description: _last.isEmpty
              ? s.pick('点击任意宫格查看反馈', 'Tap any item for feedback')
              : s.pick('最近点击：$_last', 'Last tapped: $_last'),
          child: ZGrid(
            columnCount: 4,
            items: [
              ZGridItem(
                label: s.pick('机票', 'Flight'),
                icon: Icons.flight_rounded,
                onTap: () => setState(() => _last = s.pick('机票', 'Flight')),
              ),
              ZGridItem(
                label: s.pick('火车', 'Train'),
                icon: Icons.train_rounded,
                badge: const ZBadge(dot: true),
                onTap: () => setState(() => _last = s.pick('火车', 'Train')),
              ),
              ZGridItem(
                label: s.pick('酒店', 'Hotel'),
                icon: Icons.hotel_rounded,
                onTap: () => setState(() => _last = s.pick('酒店', 'Hotel')),
              ),
              ZGridItem(
                label: s.pick('用车', 'Ride'),
                icon: Icons.directions_car_rounded,
                badge: const ZBadge(count: 2),
                onTap: () => setState(() => _last = s.pick('用车', 'Ride')),
              ),
            ],
          ),
        ),
        ZShowcaseSection(
          title: s.pick('卡片间距宫格', 'Gutter Cards'),
          child: ZGrid(
            columnCount: 3,
            gutter: ZSpacing.s2,
            items: [
              ZGridItem(
                label: s.pick('审批中心', 'Approvals'),
                icon: Icons.fact_check_outlined,
                onTap: () {},
              ),
              ZGridItem(
                label: s.pick('电子发票', 'Invoices'),
                icon: Icons.receipt_long_outlined,
                onTap: () {},
              ),
              ZGridItem(
                label: s.pick('差旅标准', 'Policy'),
                icon: Icons.verified_user_outlined,
                disabled: true,
              ),
            ],
          ),
        ),
        if (_last.isNotEmpty)
          Text(
            s.pick('当前选中业务：$_last', 'Selected service: $_last'),
            textAlign: TextAlign.center,
            style: ZTextStyles.caption.copyWith(color: t.textSecondary),
          ),
      ],
    );
  }
}
