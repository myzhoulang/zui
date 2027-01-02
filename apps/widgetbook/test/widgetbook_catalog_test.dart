import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:zui_showcase/zui_showcase.dart';
import 'package:zui_widgetbook/main.dart';

void main() {
  test(
      'buildWidgetbookDirectories maps all registry stories plus CenterPickupPin',
      () {
    final directories = buildWidgetbookDirectories();
    final folders = directories.whereType<WidgetbookFolder>().toList();

    expect(
      folders.map((f) => f.name).toList(),
      equals(<String>[
        ZShowcaseCatalog.componentsFolder,
        ZShowcaseCatalog.travelFeaturesFolder,
        ZShowcaseCatalog.businessFolder,
      ]),
    );

    final totalUseCases = folders
        .expand((f) => f.children ?? const <WidgetbookNode>[])
        .whereType<WidgetbookComponent>()
        .expand((c) => c.useCases)
        .length;

    // All stories from ZShowcaseCatalog.allStories + 1 custom CenterPickupPin story.
    expect(totalUseCases, equals(ZShowcaseCatalog.allStories.length + 1));

    final travelFolder = folders.firstWhere(
      (f) => f.name == ZShowcaseCatalog.travelFeaturesFolder,
    );
    final travelComponentNames = (travelFolder.children ?? const [])
        .whereType<WidgetbookComponent>()
        .map((c) => c.name)
        .toList();
    expect(
      travelComponentNames,
      equals(<String>[
        'ZCityPickerSheet',
        'ZTravelSearchCard',
        'ZJourneyCard',
        'ZApprovalCard',
        'ZPriceBreakdownSheet',
        'ZPrivacyConsentDialog',
      ]),
    );

    final businessFolder = folders.firstWhere(
      (f) => f.name == ZShowcaseCatalog.businessFolder,
    );
    final businessComponentNames = (businessFolder.children ?? const [])
        .whereType<WidgetbookComponent>()
        .map((c) => c.name)
        .toList();
    expect(
      businessComponentNames,
      containsAll(<String>[
        ZShowcaseCatalog.rideHailingFlowTitleEn,
        'CenterPickupPin',
      ]),
    );
  });

  testWidgets('ZuiWidgetbookApp reuses identical static themes across rebuilds',
      (tester) async {
    await tester.pumpWidget(const ZuiWidgetbookApp(key: ValueKey('first')));
    final firstWidgetbook = tester.widget<Widgetbook>(find.byType(Widgetbook));
    final firstThemeAddon =
        firstWidgetbook.addons!.whereType<MaterialThemeAddon>().single;

    await tester.pumpWidget(const ZuiWidgetbookApp(key: ValueKey('second')));
    final secondWidgetbook = tester.widget<Widgetbook>(find.byType(Widgetbook));
    final secondThemeAddon =
        secondWidgetbook.addons!.whereType<MaterialThemeAddon>().single;

    expect(identical(firstThemeAddon.themes, secondThemeAddon.themes), isTrue);
    expect(firstThemeAddon.themes, hasLength(7));
  });
}
