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

  void _select(BuildContext context, String label) {
    setState(() => _last = label);
    showZToast(context, ZShowcaseStrings.of(context).tappedToast(label));
  }

  @override
  Widget build(BuildContext context) {
    final s = ZShowcaseStrings.of(context);
    final t = context.zTokens;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ZShowcaseCard(
          padding: const EdgeInsets.symmetric(
            horizontal: ZSpacing.s4,
            vertical: ZSpacing.s3,
          ),
          child: Row(
            children: [
              Icon(Icons.touch_app_outlined, size: 18, color: t.primary),
              const SizedBox(width: ZSpacing.s2),
              Expanded(
                child: Text(
                  _last.isEmpty
                      ? s.pick('点击任意宫格查看反馈', 'Tap any item for feedback')
                      : s.pick('最近点击：$_last', 'Last tapped: $_last'),
                  textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                  style: ZTextStyles.caption.copyWith(color: t.textSecondary),
                ),
              ),
            ],
          ),
        ),
        ZShowcaseSection(
          title: s.pick('基础四列宫格', '4-Column Grid'),
          child: ZGrid(
            columnCount: 4,
            items: [
              ZGridItem(
                label: s.pick('机票', 'Flight'),
                icon: Icons.flight_rounded,
                onTap: () => _select(context, s.pick('机票', 'Flight')),
              ),
              ZGridItem(
                label: s.pick('火车', 'Train'),
                icon: Icons.train_rounded,
                badge: const ZBadge(dot: true),
                onTap: () => _select(context, s.pick('火车', 'Train')),
              ),
              ZGridItem(
                label: s.pick('酒店', 'Hotel'),
                icon: Icons.hotel_rounded,
                onTap: () => _select(context, s.pick('酒店', 'Hotel')),
              ),
              ZGridItem(
                label: s.pick('用车', 'Ride'),
                icon: Icons.directions_car_rounded,
                badge: const ZBadge(count: 2),
                onTap: () => _select(context, s.pick('用车', 'Ride')),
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
                onTap: () => _select(context, s.pick('审批中心', 'Approvals')),
              ),
              ZGridItem(
                label: s.pick('电子发票', 'Invoices'),
                icon: Icons.receipt_long_outlined,
                onTap: () => _select(context, s.pick('电子发票', 'Invoices')),
              ),
              ZGridItem(
                label: s.pick('差旅标准', 'Policy'),
                icon: Icons.verified_user_outlined,
                disabled: true,
              ),
            ],
          ),
        ),
        ZShowcaseSection(
          title: s.pick('正方形无边框宫格', 'Borderless Square Grid'),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s2),
            child: ZGrid(
              columnCount: 4,
              square: true,
              border: false,
              items: [
                ZGridItem(
                  label: s.pick('出差申请', 'Request'),
                  icon: Icons.edit_calendar_outlined,
                  onTap: () => _select(context, s.pick('出差申请', 'Request')),
                ),
                ZGridItem(
                  label: s.pick('费用报销', 'Expense'),
                  icon: Icons.account_balance_wallet_outlined,
                  onTap: () => _select(context, s.pick('费用报销', 'Expense')),
                ),
                ZGridItem(
                  label: s.pick('行程单', 'Itinerary'),
                  icon: Icons.map_outlined,
                  onTap: () => _select(context, s.pick('行程单', 'Itinerary')),
                ),
                ZGridItem(
                  label: s.pick('客服支持', 'Support'),
                  icon: Icons.support_agent_outlined,
                  onTap: () => _select(context, s.pick('客服支持', 'Support')),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
