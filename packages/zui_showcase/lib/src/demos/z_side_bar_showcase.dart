import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../l10n/z_showcase_strings.dart';
import '../widgets/z_showcase_section.dart';

/// Shared showcase for `ZSideBar`.
class ZSideBarShowcase extends StatefulWidget {
  const ZSideBarShowcase({super.key});

  @override
  State<ZSideBarShowcase> createState() => _ZSideBarShowcaseState();
}

class _ZSideBarShowcaseState extends State<ZSideBarShowcase> {
  int _activeIndex = 0;

  @override
  Widget build(BuildContext context) {
    final s = ZShowcaseStrings.of(context);
    final t = context.zTokens;

    final items = <ZSideBarItem>[
      ZSideBarItem(label: s.pick('热门', 'Hot'), badgeDot: true),
      ZSideBarItem(label: s.pick('机票', 'Flight'), badgeCount: 3),
      ZSideBarItem(label: s.pick('酒店', 'Hotel')),
      ZSideBarItem(label: s.pick('火车', 'Train'), badgeText: s.pick('新', 'New')),
      ZSideBarItem(label: s.pick('用车', 'Ride')),
      ZSideBarItem(label: s.pick('保险', 'Insure'), disabled: true),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ZShowcaseSection(
          title: s.pick('垂直分类导航与徽标', 'Vertical Categories & Badges'),
          child: ClipRRect(
            borderRadius: const BorderRadius.all(Radius.circular(ZRadius.lg)),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: t.surface,
                border: Border.all(color: t.border, width: 0.5),
                borderRadius: const BorderRadius.all(
                  Radius.circular(ZRadius.lg),
                ),
              ),
              child: SizedBox(
                height: 320,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ZSideBar(
                      items: items,
                      activeIndex: _activeIndex,
                      onChanged: (index) =>
                          setState(() => _activeIndex = index),
                    ),
                    Expanded(
                      child: ListView(
                        padding: EdgeInsets.zero,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              ZSpacing.s4,
                              ZSpacing.s3,
                              ZSpacing.s4,
                              ZSpacing.s2,
                            ),
                            child: Text(
                              items[_activeIndex].label,
                              textHeightBehavior:
                                  ZTextStyles.defaultTextHeightBehavior,
                              style: ZTextStyles.section.copyWith(
                                color: t.textPrimary,
                              ),
                            ),
                          ),
                          for (var i = 1; i <= 4; i++)
                            ZListTile(
                              title: s.pick(
                                '${items[_activeIndex].label}服务选项 $i',
                                '${items[_activeIndex].label} Option $i',
                              ),
                              subtitle: s.pick(
                                '点击查看对应业务说明',
                                'Tap for service details',
                              ),
                              isLink: true,
                              showDivider: i < 4,
                              onTap: () => showZToast(
                                context,
                                s.tappedToast(
                                  s.pick(
                                    '${items[_activeIndex].label}服务选项 $i',
                                    '${items[_activeIndex].label} Option $i',
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
