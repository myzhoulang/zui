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
  double textScale = 1.0,
  double width = 375,
}) {
  final effectiveTokens = tokens ?? _themes.first.$2;
  return MaterialApp(
    theme: effectiveTokens.toMaterialTheme(),
    locale: ZLocaleController.zhCN,
    supportedLocales: ZLocaleController.supported,
    localizationsDelegates: ZLocalizations.localizationsDelegates,
    home: MediaQuery(
      data: MediaQueryData(
        size: Size(width, 812),
        textScaler: TextScaler.linear(textScale),
      ),
      child: Scaffold(
        body: Center(
          child: SizedBox(
            width: width,
            child: child,
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('ZTag', () {
    testWidgets('renders all colors, variants, sizes, shapes, and icon',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          SingleChildScrollView(
            child: Wrap(
              spacing: ZSpacing.s2,
              runSpacing: ZSpacing.s2,
              children: [
                for (final color in ZTagColor.values)
                  for (final variant in ZTagVariant.values)
                    ZTag(
                      label: '${color.name}-${variant.name}',
                      color: color,
                      variant: variant,
                    ),
                const ZTag(
                  label: '小号',
                  size: ZTagSize.sm,
                  shape: ZTagShape.pill,
                  icon: Icon(Icons.verified),
                ),
                const ZTag(
                  label: '中号',
                  size: ZTagSize.md,
                  shape: ZTagShape.mark,
                ),
                const ZTag(
                  label: '大号',
                  size: ZTagSize.lg,
                  shape: ZTagShape.rounded,
                ),
              ],
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.byIcon(Icons.verified), findsOneWidget);
      expect(find.text('primary-solid'), findsOneWidget);
      expect(find.text('danger-outlined'), findsOneWidget);
    });

    testWidgets('handles onTap, onClose, both together, and disabled blocking',
        (tester) async {
      var tapCount = 0;
      var closeCount = 0;

      await tester.pumpWidget(
        _wrap(
          ZTag(
            label: '可点击可关闭',
            color: ZTagColor.primary,
            closable: true,
            onTap: () => tapCount++,
            onClose: () => closeCount++,
          ),
        ),
      );

      final closeSize = tester.getSize(find.byKey(ZTag.closeButtonKey));
      expect(closeSize.width, greaterThanOrEqualTo(44));
      expect(closeSize.height, greaterThanOrEqualTo(44));

      await tester.tap(find.byKey(ZTag.closeButtonKey));
      expect(closeCount, 1);
      expect(tapCount, 0);

      await tester.tapAt(
        tester.getTopLeft(find.byType(ZTag)) + const Offset(10, 22),
      );
      expect(tapCount, 1);
      expect(closeCount, 1);

      await tester.pumpWidget(
        _wrap(
          ZTag(
            label: '已禁用',
            closable: true,
            disabled: true,
            onTap: () => tapCount++,
            onClose: () => closeCount++,
          ),
        ),
      );

      await tester.tap(find.byKey(ZTag.closeButtonKey));
      await tester.tapAt(
        tester.getTopLeft(find.byType(ZTag)) + const Offset(10, 22),
      );
      expect(tapCount, 1);
      expect(closeCount, 1);
    });

    testWidgets('guarantees >= 44x44 touch target for interactive & closable',
        (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _wrap(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ZTag(
                label: '点击',
                size: ZTagSize.sm,
                onTap: () {},
              ),
              ZTag(
                label: '关闭',
                size: ZTagSize.sm,
                closable: true,
                onClose: () {},
              ),
            ],
          ),
        ),
      );

      final tapSize = tester.getSize(find.byType(ZTag).first);
      expect(tapSize.width, greaterThanOrEqualTo(44));
      expect(tapSize.height, greaterThanOrEqualTo(44));

      final closeSize = tester.getSize(find.byKey(ZTag.closeButtonKey));
      expect(closeSize.width, greaterThanOrEqualTo(44));
      expect(closeSize.height, greaterThanOrEqualTo(44));

      final tapSemantics = tester.getSemantics(find.byType(ZTag).first);
      expect(tapSemantics.flagsCollection.isButton, isTrue);
      handle.dispose();
    });

    testWidgets('applies contrastOn foreground across 3 primaries x light/dark',
        (tester) async {
      for (final (name, tokens) in _themes) {
        await tester.pumpWidget(
          _wrap(
            const ZTag(
              label: '主色实心',
              color: ZTagColor.primary,
              variant: ZTagVariant.solid,
            ),
            tokens: tokens,
          ),
        );
        await tester.pumpAndSettle();

        final text = tester.widget<Text>(find.text('主色实心'));
        expect(
          text.style?.color,
          ZTokens.contrastOn(tokens.primary),
          reason: 'Theme $name solid primary tag contrast mismatch',
        );
      }
    });

    testWidgets(
        'zero overflow at 360/375/430 widths and 1.3x textScaler with long copy',
        (tester) async {
      const longLabel = '超长商旅合规审批标签说明文字用于测试截断与跨端弹性布局零溢出';
      for (final width in [360.0, 375.0, 430.0]) {
        await tester.pumpWidget(
          _wrap(
            const Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ZTag(
                  label: longLabel,
                  color: ZTagColor.primary,
                  icon: Icon(Icons.verified_outlined),
                  closable: true,
                ),
                SizedBox(height: ZSpacing.s2),
                ZTag(
                  label: longLabel,
                  size: ZTagSize.lg,
                  shape: ZTagShape.pill,
                  color: ZTagColor.danger,
                  variant: ZTagVariant.outlined,
                ),
              ],
            ),
            width: width,
            textScale: 1.3,
          ),
        );
        expect(
          tester.takeException(),
          isNull,
          reason: 'Unexpected overflow at width=$width, textScale=1.3',
        );
      }
    });

    testWidgets(
      'collapses smoothly when visible flips to false and hides immediately under disableAnimations',
      (tester) async {
        var visible = true;
        late StateSetter setHostState;
        await tester.pumpWidget(
          _wrap(
            StatefulBuilder(
              builder: (context, setState) {
                setHostState = setState;
                return ZTag(
                  label: '可隐藏标签',
                  visible: visible,
                );
              },
            ),
          ),
        );
        expect(find.text('可隐藏标签'), findsOneWidget);
        expect(find.byType(SizeTransition), findsNothing);

        setHostState(() => visible = false);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 40));
        expect(find.byType(SizeTransition), findsOneWidget);
        expect(find.text('可隐藏标签'), findsOneWidget);

        await tester.pumpAndSettle();
        expect(find.text('可隐藏标签'), findsNothing);

        // Under disableAnimations: hides immediately without SizeTransition.
        var reducedVisible = true;
        late StateSetter setReducedState;
        await tester.pumpWidget(
          MaterialApp(
            theme: _themes.first.$2.toMaterialTheme(),
            home: MediaQuery(
              data: const MediaQueryData(disableAnimations: true),
              child: Scaffold(
                body: StatefulBuilder(
                  builder: (context, setState) {
                    setReducedState = setState;
                    return ZTag(
                      label: '无动效标签',
                      visible: reducedVisible,
                    );
                  },
                ),
              ),
            ),
          ),
        );
        setReducedState(() => reducedVisible = false);
        await tester.pump();
        expect(find.text('无动效标签'), findsNothing);
      },
    );

    testWidgets('honors custom ZMotionScheme exitFast duration',
        (tester) async {
      final customTokens = ZTokens.fromPrimary(
        const Color(0xFF1EAD6F),
        motion: ZMotionScheme.standard.copyWith(
          fast: const Duration(milliseconds: 300),
          exitFast: const Duration(milliseconds: 220),
        ),
      );
      var visible = true;
      late StateSetter setHostState;
      await tester.pumpWidget(
        MaterialApp(
          theme: customTokens.toMaterialTheme(),
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                setHostState = setState;
                return ZTag(label: '自定义时长', visible: visible);
              },
            ),
          ),
        ),
      );

      setHostState(() => visible = false);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      // Still visible past default 100ms exitFast because custom exitFast is 220ms.
      expect(find.text('自定义时长'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('自定义时长'), findsNothing);
    });
  });
}
