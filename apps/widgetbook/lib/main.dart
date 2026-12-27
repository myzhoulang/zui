import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:zui/zui.dart';
import 'package:zui_showcase/zui_showcase.dart';

void main() {
  runApp(const ZuiWidgetbookApp());
}

class ZuiWidgetbookApp extends StatelessWidget {
  const ZuiWidgetbookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Widgetbook.material(
      addons: [
        MaterialThemeAddon(
          themes: [
            WidgetbookTheme(
              name: 'Emerald Green',
              data: ZTokens.fromPrimary(const Color(0xFF1EAD6F))
                  .toMaterialTheme(),
            ),
            WidgetbookTheme(
              name: 'Cobalt Blue',
              data: ZTokens.fromPrimary(const Color(0xFF5373DB))
                  .toMaterialTheme(),
            ),
            WidgetbookTheme(
              name: 'Cobalt Blue (Dark)',
              data: ZTokens.fromPrimary(
                const Color(0xFF5373DB),
                brightness: Brightness.dark,
              ).toMaterialTheme(),
            ),
            WidgetbookTheme(
              name: 'Sunburst Yellow',
              data: ZTokens.fromPrimary(const Color(0xFFFADB14))
                  .toMaterialTheme(),
            ),
            WidgetbookTheme(
              name: 'Sunburst Yellow (Dark)',
              data: ZTokens.fromPrimary(
                const Color(0xFFFADB14),
                brightness: Brightness.dark,
              ).toMaterialTheme(),
            ),
            WidgetbookTheme(
              name: 'Royal Purple',
              data: ZTokens.fromPrimary(const Color(0xFF722ED1))
                  .toMaterialTheme(),
            ),
            WidgetbookTheme(
              name: 'Dark Mode',
              data: ZTokens.fromPrimary(
                const Color(0xFF1EAD6F),
                brightness: Brightness.dark,
              ).toMaterialTheme(),
            ),
          ],
        ),
        LocalizationAddon(
          locales: ZLocaleController.supported,
          localizationsDelegates: ZLocalizations.localizationsDelegates,
          initialLocale: ZLocaleController.zhCN,
        ),
      ],
      directories: buildWidgetbookDirectories(),
    );
  }
}

/// Converts [ZShowcaseCatalog.allStories] into a [WidgetbookFolder] hierarchy
/// and appends Widgetbook-only knob stories.
List<WidgetbookNode> buildWidgetbookDirectories() {
  final folderMap = <String, Map<String, List<WidgetbookUseCase>>>{
    ZShowcaseCatalog.componentsFolder: <String, List<WidgetbookUseCase>>{},
    ZShowcaseCatalog.travelFeaturesFolder: <String, List<WidgetbookUseCase>>{},
    ZShowcaseCatalog.businessFolder: <String, List<WidgetbookUseCase>>{},
  };

  for (final story in ZShowcaseCatalog.allStories) {
    final components = folderMap.putIfAbsent(
      story.folder,
      () => <String, List<WidgetbookUseCase>>{},
    );
    final useCases = components.putIfAbsent(
      story.componentName,
      () => <WidgetbookUseCase>[],
    );
    useCases.add(
      WidgetbookUseCase(
        name: story.useCaseName,
        builder: (context) => _wrapStory(context, story),
      ),
    );
  }

  // Append custom knob-driven stories that depend on Widgetbook knobs.
  final businessComponents = folderMap.putIfAbsent(
    ZShowcaseCatalog.businessFolder,
    () => <String, List<WidgetbookUseCase>>{},
  );
  businessComponents
      .putIfAbsent('CenterPickupPin', () => <WidgetbookUseCase>[])
      .add(
        WidgetbookUseCase(
          name: 'Interactive',
          builder: _buildCenterPickupPinStory,
        ),
      );

  return <WidgetbookNode>[
    for (final folderEntry in folderMap.entries)
      WidgetbookFolder(
        name: folderEntry.key,
        children: <WidgetbookNode>[
          for (final compEntry in folderEntry.value.entries)
            WidgetbookComponent(
              name: compEntry.key,
              useCases: compEntry.value,
            ),
        ],
      ),
  ];
}

Widget _wrapStory(BuildContext context, ZShowcaseStory story) {
  final child = story.builder(context);
  if (!story.scrollable) {
    return child;
  }
  return SingleChildScrollView(
    padding: story.padding ?? const EdgeInsets.all(ZSpacing.s4),
    child: child,
  );
}

Widget _buildCenterPickupPinStory(BuildContext context) {
  final s = ZShowcaseStrings.of(context);
  return Center(
    child: CenterPickupPin(
      title: context.knobs.string(
        label: 'Title',
        initialValue: s.pick(
          '西湖文化广场南门',
          'West Lake Square South Gate',
        ),
      ),
      subtitle: context.knobs.string(
        label: 'Subtitle',
        initialValue: s.pick(
          '推荐上车点 · 步行 40m',
          'Recommended pickup · 40m walk',
        ),
      ),
      isDragging: context.knobs.boolean(
        label: 'Dragging',
      ),
    ),
  );
}
