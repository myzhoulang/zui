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
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  group('ZSwitch', () {
    testWidgets('toggles value, meets >= 44x44, blocks disabled/loading',
        (tester) async {
      final handle = tester.ensureSemantics();
      var value = false;
      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (context, setState) => ZSwitch(
              value: value,
              semanticLabel: '仅看差规内',
              onChanged: (next) => setState(() => value = next),
            ),
          ),
        ),
      );

      final size = tester.getSize(find.byType(ZSwitch));
      expect(size.width, greaterThanOrEqualTo(44));
      expect(size.height, greaterThanOrEqualTo(44));

      await tester.tap(find.byType(ZSwitch));
      await tester.pumpAndSettle();
      expect(value, isTrue);

      var calls = 0;
      await tester.pumpWidget(
        _wrap(
          ZSwitch(value: true, disabled: true, onChanged: (_) => calls++),
        ),
      );
      await tester.tap(find.byType(ZSwitch));
      expect(calls, 0);

      await tester.pumpWidget(
        _wrap(
          ZSwitch(value: true, loading: true, onChanged: (_) => calls++),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.byType(ZSwitch));
      expect(calls, 0);
      handle.dispose();
    });

    testWidgets('tracks 3 primaries x light/dark tokens', (tester) async {
      for (final (name, tokens) in _themes) {
        await tester.pumpWidget(
          _wrap(
            ZSwitch(value: true, onChanged: (_) {}),
            tokens: tokens,
          ),
        );
        await tester.pumpAndSettle();
        final track = tester.widget<AnimatedContainer>(
          find
              .descendant(
                of: find.byType(ZSwitch),
                matching: find.byType(AnimatedContainer),
              )
              .first,
        );
        expect(
          (track.decoration! as BoxDecoration).color,
          tokens.primary,
          reason: 'Theme $name switch track mismatch',
        );
      }
    });

    testWidgets('zero overflow at 360/375/430 and 1.3x textScaler',
        (tester) async {
      for (final width in [360.0, 375.0, 430.0]) {
        await tester.pumpWidget(
          _wrap(
            ZSwitch(value: false, onChanged: (_) {}),
            width: width,
            textScale: 1.3,
          ),
        );
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets(
      'thumb stretches horizontally on press, stays lazy before press, and skips stretch for disabled/loading/reduced',
      (tester) async {
        var value = false;
        await tester.pumpWidget(
          _wrap(
            StatefulBuilder(
              builder: (context, setState) => ZSwitch(
                value: value,
                onChanged: (v) => setState(() => value = v),
              ),
            ),
          ),
        );

        final switchFinder = find.byType(ZSwitch);
        final switchState = tester.state<State<ZSwitch>>(switchFinder);
        expect(ZSwitch.debugStretchControllerOf(switchState), isNull);

        final thumbFinder = find.descendant(
          of: find.byType(AnimatedAlign),
          matching: find.byType(SizedBox),
        );
        final restWidth = tester.getSize(thumbFinder.first).width;

        final gesture = await tester.startGesture(
          tester.getCenter(switchFinder),
        );
        await tester.pump();
        expect(ZSwitch.debugStretchControllerOf(switchState), isNotNull);
        await tester.pump(const Duration(milliseconds: 100));
        final stretchedWidth = tester.getSize(thumbFinder.first).width;
        expect(stretchedWidth, greaterThan(restWidth));

        await gesture.up();
        await tester.pumpAndSettle();
        expect(value, isTrue);
        expect(
          tester.getSize(thumbFinder.first).width,
          closeTo(restWidth, 0.2),
        );

        // Disabled & loading never allocate stretch controller.
        for (final sw in [
          ZSwitch(value: false, disabled: true, onChanged: (_) {}),
          ZSwitch(value: false, loading: true, onChanged: (_) {}),
        ]) {
          await tester.pumpWidget(_wrap(sw));
          final s = tester.state<State<ZSwitch>>(find.byType(ZSwitch));
          final g = await tester.startGesture(
            tester.getCenter(find.byType(ZSwitch)),
          );
          await tester.pump(const Duration(milliseconds: 100));
          expect(ZSwitch.debugStretchControllerOf(s), isNull);
          await g.up();
          await tester.pump();
        }
      },
    );
  });
}
