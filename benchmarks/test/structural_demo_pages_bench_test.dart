import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';
import 'package:zui_benchmarks/zui_benchmarks.dart';
import 'package:zui_example_app/pages/business_gallery_page.dart';
import 'package:zui_example_app/pages/home_catalog_page.dart';
import 'package:zui_example_app/routes/app_routes.dart';
import 'package:zui_showcase/zui_showcase.dart';

const String _kOutPath = String.fromEnvironment('ZUI_PERF_OUT');
const String _kFilter = String.fromEnvironment('ZUI_PERF_FILTER');

Widget _buildDemoApp({
  required ZThemeController themeController,
  required ZLocaleController localeController,
  required String initialRoute,
  required GlobalKey pageScopeKey,
  WidgetBuilder? overrideHome,
}) {
  return ListenableBuilder(
    listenable: Listenable.merge([themeController, localeController]),
    builder: (context, _) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: themeController.toMaterialTheme(),
        locale: localeController.value,
        supportedLocales: ZLocaleController.supported,
        localizationsDelegates: ZLocalizations.localizationsDelegates,
        onGenerateInitialRoutes: (_) {
          final route = AppRoutes.onGenerateRoute(
            RouteSettings(name: initialRoute),
            themeController: themeController,
            homeBuilder: overrideHome ??
                (_) => HomeCatalogPage(
                      themeController: themeController,
                      localeController: localeController,
                    ),
          );
          if (route is MaterialPageRoute<void>) {
            return <Route<dynamic>>[
              MaterialPageRoute<void>(
                settings: RouteSettings(name: initialRoute),
                builder: (ctx) => KeyedSubtree(
                  key: pageScopeKey,
                  child: route.builder(ctx),
                ),
              ),
            ];
          }
          return <Route<dynamic>>[route!];
        },
        onGenerateRoute: (settings) => AppRoutes.onGenerateRoute(
          settings,
          themeController: themeController,
          homeBuilder: overrideHome ??
              (_) => HomeCatalogPage(
                    themeController: themeController,
                    localeController: localeController,
                  ),
        ),
      );
    },
  );
}

void main() {
  final results = <String, Map<String, int>>{};

  Future<void> measureDemoRoute(
    WidgetTester tester, {
    required String scenarioId,
    required String route,
    Widget Function(BuildContext context, ZThemeController theme)? overrideHome,
    bool measureScroll = false,
  }) async {
    if (!matchesPerfFilter(scenarioId, _kFilter)) {
      return;
    }

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;

    final theme = ZThemeController(primaryColor: kExampleThemes.first.$2);
    final locale = ZLocaleController();
    final scopeKey = GlobalKey();

    try {
      await tester.pumpWidget(
        _buildDemoApp(
          themeController: theme,
          localeController: locale,
          initialRoute: route,
          pageScopeKey: scopeKey,
          overrideHome:
              overrideHome == null ? null : (ctx) => overrideHome(ctx, theme),
        ),
      );
      // Use fixed duration pumps rather than pumpAndSettle so pages with
      // continuous animations (skeleton shimmer, marquee, spinner) complete.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      final scope = scopeKey.currentContext! as Element;
      final snapshot = inspectSubtree(scope);

      final themeSwitchRebuilds = await countRebuilds(
        () async {
          unawaited(theme.toggleBrightness());
          await tester.pump();
        },
        scope: scope,
      );

      final extra = <String, int>{
        'themeSwitchRebuilds': themeSwitchRebuilds,
      };

      if (measureScroll) {
        final scrollable = find.byType(Scrollable);
        if (scrollable.evaluate().isNotEmpty) {
          final scrollRebuilds = await countRebuilds(
            () async {
              await tester.drag(scrollable.first, const Offset(0, -500));
              await tester.pump();
              await tester.pump(const Duration(milliseconds: 200));
            },
            scope: scope,
          );
          extra['scrollRebuilds'] = scrollRebuilds;
        }
      }

      results[scenarioId] = snapshot.toMetricMap(extra: extra);

      // Tear down the route cleanly so pending timers/animations don't leak.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    } finally {
      theme.dispose();
      locale.dispose();
      tester.view.reset();
    }
  }

  tearDownAll(() {
    if (_kOutPath.isNotEmpty) {
      final git = readGitIdentity();
      final report = PerfReport(
        generatedAt: DateTime.now().toUtc().toIso8601String(),
        gitCommit: git.commit,
        gitDirty: git.dirty,
        structural: results,
      );
      report.writeToFile(_kOutPath);
    }
  });

  group('Layer 1B: Full demo page catalog structural audit', () {
    testWidgets('demo/home_catalog & demo/business_gallery', (tester) async {
      await measureDemoRoute(
        tester,
        scenarioId: 'demo/home_catalog',
        route: AppRoutes.home,
        measureScroll: true,
      );

      await measureDemoRoute(
        tester,
        scenarioId: 'demo/business_gallery',
        route: AppRoutes.home,
        overrideHome: (_, theme) => BusinessGalleryPage(themeController: theme),
        measureScroll: true,
      );
    });

    testWidgets('all ZShowcaseCatalog demo routes', (tester) async {
      for (final group in ZShowcaseCatalog.componentGroups) {
        for (final entry in group.entries) {
          final cleanRoute = entry.route.startsWith('/')
              ? entry.route.substring(1)
              : entry.route;
          final scenarioId = 'demo/$cleanRoute';
          await measureDemoRoute(
            tester,
            scenarioId: scenarioId,
            route: entry.route,
            measureScroll: entry.route == AppRoutes.travelBookingFlow,
          );
        }
      }
    });
  });
}
