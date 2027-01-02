import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import 'pages/business_gallery_page.dart';
import 'pages/home_catalog_page.dart';
import 'routes/app_routes.dart';

void main() {
  runApp(const ZuiExampleApp());
}

class ZuiExampleApp extends StatefulWidget {
  const ZuiExampleApp({super.key});

  @override
  State<ZuiExampleApp> createState() => _ZuiExampleAppState();
}

class _ZuiExampleAppState extends State<ZuiExampleApp> {
  final ZThemeController _themeController = ZThemeController(
    primaryColor: kExampleThemes.first.$2,
  );
  final ZLocaleController _localeController = ZLocaleController();
  late final Listenable _appListenable = Listenable.merge(
    [_themeController, _localeController],
  );

  @override
  void dispose() {
    _themeController.dispose();
    _localeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _appListenable,
      builder: (context, _) {
        return MaterialApp(
          onGenerateTitle: (context) => context.zL10n.appTitle,
          debugShowCheckedModeBanner: false,
          theme: _themeController.toMaterialTheme(),
          locale: _localeController.value,
          supportedLocales: ZLocaleController.supported,
          localizationsDelegates: ZLocalizations.localizationsDelegates,
          initialRoute: AppRoutes.home,
          onGenerateRoute: (settings) => AppRoutes.onGenerateRoute(
            settings,
            themeController: _themeController,
            homeBuilder: (_) => _ExampleHome(
              themeController: _themeController,
              localeController: _localeController,
            ),
          ),
        );
      },
    );
  }
}

class _ExampleHome extends StatefulWidget {
  const _ExampleHome({
    required this.themeController,
    required this.localeController,
  });

  final ZThemeController themeController;
  final ZLocaleController localeController;

  @override
  State<_ExampleHome> createState() => _ExampleHomeState();
}

class _ExampleHomeState extends State<_ExampleHome> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    return Scaffold(
      body: IndexedStack(
        index: _tabIndex,
        children: [
          HomeCatalogPage(
            themeController: widget.themeController,
            localeController: widget.localeController,
          ),
          BusinessGalleryPage(themeController: widget.themeController),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.widgets_outlined),
            selectedIcon: const Icon(Icons.widgets),
            label: isZh ? '基础组件' : 'Components',
          ),
          NavigationDestination(
            icon: const Icon(Icons.local_taxi_outlined),
            selectedIcon: const Icon(Icons.local_taxi),
            label: isZh ? '业务组件' : 'Business',
          ),
        ],
      ),
    );
  }
}
