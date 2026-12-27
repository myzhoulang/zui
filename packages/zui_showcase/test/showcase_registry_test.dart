import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';
import 'package:zui_showcase/zui_showcase.dart';

Widget _wrapForTest({
  required Locale locale,
  required Widget child,
  required bool scrollable,
  required bool usesOwnScaffold,
  EdgeInsetsGeometry? padding,
}) {
  final Widget content;
  if (usesOwnScaffold) {
    content = ZShowcaseHost(
      onToggleBrightness: () {},
      child: child,
    );
  } else {
    content = Scaffold(
      body: scrollable
          ? SingleChildScrollView(
              padding: padding ?? const EdgeInsets.all(ZSpacing.s4),
              child: child,
            )
          : child,
    );
  }

  return MaterialApp(
    locale: locale,
    supportedLocales: ZLocaleController.supported,
    localizationsDelegates: ZLocalizations.localizationsDelegates,
    theme: ZTokens.fromPrimary(const Color(0xFF1EAD6F)).toMaterialTheme(),
    home: content,
  );
}

void main() {
  test(
      'every catalog entry (except travelBookingFlow) registers builder and stories',
      () {
    for (final entry in ZShowcaseCatalog.allEntries) {
      if (entry.route == ZShowcaseCatalog.travelBookingFlow) {
        continue;
      }
      expect(
        entry.builder,
        isNotNull,
        reason: 'Missing primary builder for route ${entry.route}',
      );
      expect(
        entry.stories,
        isNotEmpty,
        reason: 'Missing Widgetbook stories for route ${entry.route}',
      );
    }
  });

  test('multi-component entries expose individual Widgetbook stories', () {
    final pickerEntry = ZShowcaseCatalog.entryForRoute(ZShowcaseCatalog.picker);
    expect(
      pickerEntry.stories.map((s) => s.componentName),
      containsAll(<String>['ZPicker', 'ZDateTimePickerSheet']),
    );

    final passcodeEntry =
        ZShowcaseCatalog.entryForRoute(ZShowcaseCatalog.passcodeKeyboard);
    expect(
      passcodeEntry.stories.map((s) => s.componentName),
      containsAll(<String>['ZPasscodeInput', 'ZNumberKeyboard']),
    );

    final travelEntry =
        ZShowcaseCatalog.entryForRoute(ZShowcaseCatalog.travelComponents);
    expect(travelEntry.stories, hasLength(6));
    expect(
      travelEntry.stories.map((s) => s.folder).toSet(),
      equals(<String>{ZShowcaseCatalog.travelFeaturesFolder}),
    );
  });

  group('Registered showcase entries build cleanly in zh_CN and en_US', () {
    final registeredEntries = ZShowcaseCatalog.allEntries
        .where((e) => e.builder != null)
        .toList(growable: false);

    for (final entry in registeredEntries) {
      for (final locale in ZLocaleController.supported) {
        testWidgets(
          '${entry.route} builds without errors (${locale.toLanguageTag()})',
          (tester) async {
            tester.view.physicalSize = const Size(800, 900);
            tester.view.devicePixelRatio = 1.0;
            addTearDown(tester.view.resetPhysicalSize);
            addTearDown(tester.view.resetDevicePixelRatio);

            await tester.pumpWidget(
              _wrapForTest(
                locale: locale,
                scrollable: entry.scrollable,
                usesOwnScaffold: entry.usesOwnScaffold,
                padding: entry.padding,
                child: Builder(builder: entry.builder!),
              ),
            );
            await tester.pump(const Duration(milliseconds: 50));

            expect(
              tester.takeException(),
              isNull,
              reason:
                  'Exception while rendering ${entry.route} in ${locale.toLanguageTag()}',
            );

            // Unmount cleanly so repeating animations/timers dispose before test ends.
            await tester.pumpWidget(const SizedBox.shrink());
            await tester.pump();
          },
        );
      }
    }
  });

  group('Registered Widgetbook stories build cleanly in zh_CN and en_US', () {
    for (final story in ZShowcaseCatalog.allStories) {
      for (final locale in ZLocaleController.supported) {
        testWidgets(
          '${story.folder}/${story.componentName}/${story.useCaseName} (${locale.toLanguageTag()})',
          (tester) async {
            tester.view.physicalSize = const Size(800, 900);
            tester.view.devicePixelRatio = 1.0;
            addTearDown(tester.view.resetPhysicalSize);
            addTearDown(tester.view.resetDevicePixelRatio);

            final usesOwnScaffold = story.componentName ==
                    ZShowcaseCatalog.travelPageSkeletonTitleEn ||
                story.componentName == ZShowcaseCatalog.rideHailingFlowTitleEn;

            await tester.pumpWidget(
              _wrapForTest(
                locale: locale,
                scrollable: story.scrollable,
                usesOwnScaffold: usesOwnScaffold,
                padding: story.padding,
                child: Builder(builder: story.builder),
              ),
            );
            await tester.pump(const Duration(milliseconds: 50));

            expect(
              tester.takeException(),
              isNull,
              reason:
                  'Exception while rendering ${story.componentName}/${story.useCaseName} in ${locale.toLanguageTag()}',
            );

            await tester.pumpWidget(const SizedBox.shrink());
            await tester.pump();
          },
        );
      }
    }
  });
}
