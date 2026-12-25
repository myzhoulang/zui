import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

void main() {
  const domestic = [
    ZCityOption(code: 'BJS', name: '北京', groupKey: 'B', subLabel: 'PEK / PKX'),
    ZCityOption(code: 'HGH', name: '杭州', groupKey: 'H', subLabel: 'HGH'),
    ZCityOption(code: 'SHA', name: '上海', groupKey: 'S', subLabel: 'SHA / PVG'),
  ];
  const intl = [
    ZCityOption(code: 'TYO', name: '东京', groupKey: 'D', subLabel: 'HND / NRT'),
  ];

  Widget wrap(Widget child, {ZTokens? tokens, double textScale = 1.0}) {
    final t = tokens ?? ZTokens.fromPrimary(const Color(0xFF1EAD6F));
    return MaterialApp(
      theme: t.toMaterialTheme(),
      locale: ZLocaleController.zhCN,
      supportedLocales: ZLocaleController.supported,
      localizationsDelegates: ZLocalizations.localizationsDelegates,
      builder: (context, inner) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
        ),
        child: inner!,
      ),
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );
  }

  testWidgets(
      'ZCityPickerSheet searches, locates via callback, and returns city',
      (tester) async {
    ZCityOption? picked;
    var locateCalls = 0;

    await tester.pumpWidget(
      wrap(
        Builder(
          builder: (context) => ZBaseButton(
            label: '选择城市',
            onPressed: () async {
              picked = await ZCityPickerSheet.show(
                context: context,
                domesticCities: domestic,
                internationalCities: intl,
                recentCities: [domestic[1]],
                hotCities: domestic,
                onLocate: () async {
                  locateCalls++;
                  return domestic[2];
                },
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.byType(ZBaseButton));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(ZCityPicker.locateButtonKey));
    await tester.pumpAndSettle();
    expect(locateCalls, 1);

    await tester.enterText(find.byType(TextField).first, 'HGH');
    await tester.pumpAndSettle();
    await tester.tap(find.text('杭州').last);
    await tester.pumpAndSettle();
    expect(picked?.code, 'HGH');
  });

  testWidgets('ZTravelSearchCard swaps endpoints and triggers search',
      (tester) async {
    var origin = '杭州';
    var dest = '北京';
    var searched = 0;

    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => wrap(
          ZTravelSearchCard(
            origin: origin,
            destination: dest,
            dateLabel: '12月28日 周一',
            dateSubtitle: '共 2 晚',
            isBusiness: true,
            onTripTypeChanged: (_) {},
            modes: const ['单程', '往返', '多程'],
            noticeText: '预订需关联出差申请单',
            onSwap: () => setState(() {
              final tmp = origin;
              origin = dest;
              dest = tmp;
            }),
            onSearch: () => searched++,
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(ZTravelSearchCard.swapButtonKey));
    await tester.pumpAndSettle();
    expect(origin, '北京');
    expect(dest, '杭州');

    await tester.tap(find.byKey(ZTravelSearchCard.searchButtonKey));
    await tester.pump();
    expect(searched, 1);
  });

  testWidgets('ZJourneyCard and ZApprovalCard render and fire callbacks',
      (tester) async {
    var approved = 0;
    var rejected = 0;
    var journeyTapped = 0;

    await tester.pumpWidget(
      wrap(
        Column(
          children: [
            ZJourneyCard(
              headerLabel: '2026-12-28',
              statusTag:
                  buildZJourneyStatusTag('已出票', color: ZTagColor.success),
              departureTime: '08:30',
              departureStation: '杭州东',
              arrivalTime: '13:05',
              arrivalStation: '北京南',
              durationText: '4h35m',
              carrierText: 'G12 复兴号',
              priceText: '¥538',
              priceSuffix: '起',
              tags: const [
                ZTag(label: '差规内', color: ZTagColor.success, size: ZTagSize.sm),
              ],
              onTap: () => journeyTapped++,
            ),
            const SizedBox(height: ZSpacing.s3),
            ZApprovalCard(
              title: '往返机票超标申请',
              statusLabel: '待审批',
              metaItems: const [
                ZApprovalMetaItem(label: '申请人', value: '张三'),
                ZApprovalMetaItem(label: '行程', value: '杭州 → 北京'),
              ],
              warningText: '报价高于城市差标 ¥180',
              corporatePayText: '¥1,200',
              personalPayText: '¥180',
              onReject: () => rejected++,
              onApprove: () => approved++,
            ),
          ],
        ),
      ),
    );

    await tester.tap(find.byType(ZJourneyCard));
    await tester.pump();
    expect(journeyTapped, 1);

    await tester.tap(find.byKey(ZApprovalCard.rejectButtonKey));
    await tester.tap(find.byKey(ZApprovalCard.approveButtonKey));
    await tester.pump();
    expect(rejected, 1);
    expect(approved, 1);
  });

  testWidgets('ZPriceBreakdownSheet and ZPrivacyConsentDialog return results',
      (tester) async {
    bool? consented;
    var confirmed = 0;

    await tester.pumpWidget(
      wrap(
        Column(
          children: [
            Builder(
              builder: (context) => ZBaseButton(
                key: const ValueKey('open_price'),
                label: '明细',
                onPressed: () => ZPriceBreakdownSheet.show(
                  context: context,
                  groups: const [
                    ZPriceBreakdownGroup(
                      title: '机票费用',
                      items: [
                        ZPriceBreakdownItem(label: '成人票', amountText: '¥1,100'),
                        ZPriceBreakdownItem(label: '机建燃油', amountText: '¥120'),
                      ],
                    ),
                  ],
                  corporateAmountText: '¥1,000',
                  personalAmountText: '¥220',
                  totalAmountText: '¥1,220',
                  confirmText: '确认支付',
                  onConfirm: () => confirmed++,
                ),
              ),
            ),
            Builder(
              builder: (context) => ZBaseButton(
                key: const ValueKey('open_privacy'),
                label: '隐私',
                onPressed: () async {
                  consented = await ZPrivacyConsentDialog.show(
                    context: context,
                    message: '请阅读并同意',
                    links: [
                      ZConsentLink(label: '《隐私政策》', onTap: () {}),
                    ],
                    permissions: const [
                      ZPermissionItem(
                        icon: Icons.location_on_outlined,
                        title: '位置信息',
                        description: '用于定位当前出发城市',
                      ),
                    ],
                    onRequestPermissions: () async => true,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('open_price')));
    await tester.pumpAndSettle();
    expect(find.text('¥1,220'), findsOneWidget);
    await tester.tap(find.byKey(ZBottomSheet.confirmButtonKey));
    await tester.pumpAndSettle();
    expect(confirmed, 1);

    await tester.tap(find.byKey(const ValueKey('open_privacy')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ZPrivacyConsentDialog.agreeButtonKey));
    await tester.pumpAndSettle();
    expect(consented, isTrue);
  });

  testWidgets('all Wave 5 travel components pass 6-theme 360px 1.3x textScaler',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    for (final primary in [
      const Color(0xFF1EAD6F),
      const Color(0xFF5373DB),
      const Color(0xFFFADB14),
    ]) {
      for (final brightness in Brightness.values) {
        await tester.pumpWidget(
          wrap(
            Column(
              children: [
                ZTravelSearchCard(
                  origin: '杭州萧山',
                  destination: '北京首都',
                  dateLabel: '12月28日',
                  isBusiness: true,
                  onTripTypeChanged: (_) {},
                  onSwap: () {},
                  onSearch: () {},
                ),
                const SizedBox(height: ZSpacing.s3),
                const ZJourneyCard(
                  departureTime: '08:30',
                  departureStation: '杭州东站',
                  arrivalTime: '13:05',
                  arrivalStation: '北京南站',
                  durationText: '4h35m',
                  carrierText: 'G12 复兴号',
                  dayOffsetText: '+1',
                  priceText: '¥538',
                ),
                const SizedBox(height: ZSpacing.s3),
                const ZApprovalCard(
                  title: '超长企业差旅审批单标题测试',
                  statusLabel: '待审批',
                  metaItems: [
                    ZApprovalMetaItem(label: '申请人', value: '李四（研发部）'),
                  ],
                  warningText: '当前报价高于该城市住宿差标上限 ¥200',
                  corporatePayText: '¥600',
                  personalPayText: '¥200',
                ),
              ],
            ),
            tokens: ZTokens.fromPrimary(primary, brightness: brightness),
            textScale: 1.3,
          ),
        );
        await tester.pump(const Duration(milliseconds: 350));
        expect(tester.takeException(), isNull);
        expect(
          tester.getSize(find.byKey(ZTravelSearchCard.swapButtonKey)).width,
          greaterThanOrEqualTo(44),
        );
      }
    }
  });
}
