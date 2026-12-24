import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

final _themes = <(String, ZTokens)>[
  ('green-light', ZTokens.fromPrimary(const Color(0xFF1EAD6F))),
  (
    'green-dark',
    ZTokens.fromPrimary(const Color(0xFF1EAD6F), brightness: Brightness.dark),
  ),
  ('blue-light', ZTokens.fromPrimary(const Color(0xFF5373DB))),
  (
    'blue-dark',
    ZTokens.fromPrimary(const Color(0xFF5373DB), brightness: Brightness.dark),
  ),
  ('yellow-light', ZTokens.fromPrimary(const Color(0xFFFADB14))),
  (
    'yellow-dark',
    ZTokens.fromPrimary(const Color(0xFFFADB14), brightness: Brightness.dark),
  ),
];

Widget _wrap(
  Widget child, {
  ZTokens? tokens,
  double width = 375,
  double textScale = 1.0,
}) {
  final effectiveTokens = tokens ?? _themes.first.$2;
  return MaterialApp(
    theme: effectiveTokens.toMaterialTheme(),
    builder: (context, innerChild) => MediaQuery(
      data: MediaQueryData(
        size: Size(width, 812),
        textScaler: TextScaler.linear(textScale),
      ),
      child: innerChild!,
    ),
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  group('ZSkeleton & ZSkeletonGroup', () {
    testWidgets('renders static and animated bones and transitions to child',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          const ZSkeleton(
            loading: true,
            animate: false,
            width: 120,
            height: 20,
            child: Text('真实内容'),
          ),
        ),
      );
      expect(find.text('真实内容'), findsNothing);

      await tester.pumpWidget(
        _wrap(
          const ZSkeleton(
            loading: false,
            animate: false,
            width: 120,
            height: 20,
            child: Text('真实内容'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('真实内容'), findsOneWidget);

      await tester.pumpWidget(
        _wrap(
          const ZSkeleton(
            loading: true,
            animate: true,
            shape: ZSkeletonShape.circle,
            height: 44,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders all presets cleanly across 3 primaries x light/dark',
        (tester) async {
      for (final (name, tokens) in _themes) {
        await tester.pumpWidget(
          _wrap(
            const Column(
              children: [
                ZSkeletonGroup(
                  preset: ZSkeletonPreset.listItem,
                  count: 1,
                  animate: false,
                ),
                SizedBox(height: ZSpacing.s3),
                ZSkeletonGroup(
                  preset: ZSkeletonPreset.card,
                  count: 1,
                  animate: false,
                ),
                SizedBox(height: ZSpacing.s3),
                ZSkeletonGroup(
                  preset: ZSkeletonPreset.form,
                  count: 2,
                  animate: false,
                ),
              ],
            ),
            tokens: tokens,
          ),
        );
        expect(
          tester.takeException(),
          isNull,
          reason: 'Theme $name skeleton failed',
        );
      }
    });

    testWidgets('zero overflow at 360/375/430 and 1.3x textScaler',
        (tester) async {
      for (final width in [360.0, 375.0, 430.0]) {
        await tester.pumpWidget(
          _wrap(
            const Padding(
              padding: EdgeInsets.all(ZSpacing.s4),
              child: ZSkeletonGroup(
                preset: ZSkeletonPreset.card,
                count: 2,
                animate: false,
              ),
            ),
            width: width,
            textScale: 1.3,
          ),
        );
        expect(tester.takeException(), isNull);
      }
    });
  });
}
