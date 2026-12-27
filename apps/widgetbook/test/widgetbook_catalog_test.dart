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
}
