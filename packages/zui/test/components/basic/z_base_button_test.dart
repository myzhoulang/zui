import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

final _greenTokens = ZTokens.fromPrimary(const Color(0xFF1EAD6F));
final _blueTokens = ZTokens.fromPrimary(const Color(0xFF5373DB));

Widget _wrap(Widget child, {ZTokens? tokens}) {
  return MaterialApp(
    theme: ThemeData(extensions: [tokens ?? _greenTokens]),
    home: Scaffold(body: Center(child: child)),
  );
}

Material _buttonMaterial(WidgetTester tester, [Finder? scope]) {
  final root = scope ?? find.byType(ZBaseButton);
  return tester.widget<Material>(
    find.descendant(of: root, matching: find.byType(Material)).first,
  );
}

Text _buttonText(WidgetTester tester, String text) {
  return tester.widget<Text>(find.text(text));
}

void main() {
  group('ZBaseButton types, color & variant', () {
    testWidgets('defaults to primary solid defaultShape button',
        (tester) async {
      await tester.pumpWidget(
        _wrap(ZBaseButton(label: '提交', onPressed: () {})),
      );
      final t = _greenTokens.button;
      final material = _buttonMaterial(tester);
      expect(material.color, t.primaryBg);
      final shape = material.shape! as OutlinedBorder;
      expect(shape.side, BorderSide.none);
      final container = tester.widget<AnimatedContainer>(
        find
            .descendant(
              of: find.byType(ZBaseButton),
              matching: find.byType(AnimatedContainer),
            )
            .first,
      );
      final decoration = container.decoration! as ShapeDecoration;
      final outerShape = decoration.shape as RoundedRectangleBorder;
      final radius = outerShape.borderRadius.resolve(TextDirection.ltr);
      expect(radius.topLeft, Radius.circular(t.radiusDefaultMd));
      expect(radius.bottomRight, Radius.circular(t.radiusDefaultMd));
      expect(_buttonText(tester, '提 交').style?.color, t.primaryText);
      expect(tester.getSize(find.byType(ZBaseButton)).height, t.heightMd);
    });

    testWidgets('renders all ZBaseButtonType shortcuts', (tester) async {
      final t = _greenTokens.button;
      await tester.pumpWidget(
        _wrap(
          Column(
            children: [
              ZBaseButton(
                label: 'primary',
                type: ZBaseButtonType.primary,
                onPressed: () {},
              ),
              ZBaseButton(
                label: 'secondary',
                type: ZBaseButtonType.secondary,
                onPressed: () {},
              ),
              ZBaseButton(
                label: 'default',
                type: ZBaseButtonType.defaultType,
                onPressed: () {},
              ),
              ZBaseButton(
                label: 'dashed',
                type: ZBaseButtonType.dashed,
                onPressed: () {},
              ),
              ZBaseButton(
                label: 'text',
                type: ZBaseButtonType.text,
                onPressed: () {},
              ),
              ZBaseButton(
                label: 'link',
                type: ZBaseButtonType.link,
                onPressed: () {},
              ),
            ],
          ),
        ),
      );

      expect(
        _buttonMaterial(
          tester,
          find.widgetWithText(ZBaseButton, 'primary'),
        ).color,
        t.primaryBg,
      );
      final secMat = _buttonMaterial(
        tester,
        find.widgetWithText(ZBaseButton, 'secondary'),
      );
      expect(secMat.color, t.defaultBg);
      expect((secMat.shape! as OutlinedBorder).side.color, t.secondaryBorder);

      final defMat = _buttonMaterial(
        tester,
        find.widgetWithText(ZBaseButton, 'default'),
      );
      expect(defMat.color, t.defaultBg);
      expect((defMat.shape! as OutlinedBorder).side.color, t.defaultBorder);

      final dashedMat = _buttonMaterial(
        tester,
        find.widgetWithText(ZBaseButton, 'dashed'),
      );
      expect((dashedMat.shape! as OutlinedBorder).side.color, t.defaultBorder);

      expect(
        _buttonMaterial(
          tester,
          find.widgetWithText(ZBaseButton, 'text'),
        ).color,
        Colors.transparent,
      );
      expect(
        _buttonMaterial(
          tester,
          find.widgetWithText(ZBaseButton, 'link'),
        ).color,
        Colors.transparent,
      );
      expect(_buttonText(tester, 'link').style?.color, t.primaryBg);
    });

    testWidgets('supports decoupled color x variant and precedence', (
      tester,
    ) async {
      final t = _greenTokens.button;
      await tester.pumpWidget(
        _wrap(
          Column(
            children: [
              // explicit color overrides danger
              ZBaseButton(
                label: 'success-override',
                danger: true,
                color: ZBaseButtonColor.success,
                variant: ZBaseButtonVariant.filled,
                onPressed: () {},
              ),
              // explicit variant overrides type
              ZBaseButton(
                label: 'warning-outlined',
                type: ZBaseButtonType.primary,
                color: ZBaseButtonColor.warning,
                variant: ZBaseButtonVariant.outlined,
                onPressed: () {},
              ),
              ZBaseButton(
                label: 'default-solid',
                color: ZBaseButtonColor.defaultColor,
                variant: ZBaseButtonVariant.solid,
                onPressed: () {},
              ),
              ZBaseButton(
                label: 'default-filled',
                color: ZBaseButtonColor.defaultColor,
                variant: ZBaseButtonVariant.filled,
                onPressed: () {},
              ),
            ],
          ),
        ),
      );

      final successMat = _buttonMaterial(
        tester,
        find.widgetWithText(ZBaseButton, 'success-override'),
      );
      expect(successMat.color, t.successSoftBg);
      expect(_buttonText(tester, 'success-override').style?.color, t.successBg);

      final warningMat = _buttonMaterial(
        tester,
        find.widgetWithText(ZBaseButton, 'warning-outlined'),
      );
      expect(warningMat.color, t.defaultBg);
      expect((warningMat.shape! as OutlinedBorder).side.color, t.warningBg);

      final defSolidMat = _buttonMaterial(
        tester,
        find.widgetWithText(ZBaseButton, 'default-solid'),
      );
      expect(defSolidMat.color, t.defaultSolidBg);
      expect(
        _buttonText(tester, 'default-solid').style?.color,
        t.defaultSolidText,
      );

      expect(
        _buttonMaterial(
          tester,
          find.widgetWithText(ZBaseButton, 'default-filled'),
        ).color,
        t.defaultFilledBg,
      );
    });

    testWidgets('danger applies across button types', (tester) async {
      final t = _greenTokens.button;
      await tester.pumpWidget(
        _wrap(
          Column(
            children: [
              ZBaseButton(label: 'dp', danger: true, onPressed: () {}),
              ZBaseButton(
                label: 'dd',
                type: ZBaseButtonType.defaultType,
                danger: true,
                onPressed: () {},
              ),
              ZBaseButton(
                label: 'dds',
                type: ZBaseButtonType.dashed,
                danger: true,
                onPressed: () {},
              ),
              ZBaseButton(
                label: 'dt',
                type: ZBaseButtonType.text,
                danger: true,
                onPressed: () {},
              ),
              ZBaseButton(
                label: 'dl',
                type: ZBaseButtonType.link,
                danger: true,
                onPressed: () {},
              ),
            ],
          ),
        ),
      );

      expect(
        _buttonMaterial(tester, find.widgetWithText(ZBaseButton, 'dp')).color,
        t.dangerBg,
      );
      expect(_buttonText(tester, 'dd').style?.color, t.dangerBg);
      expect(_buttonText(tester, 'dds').style?.color, t.dangerBg);
      expect(_buttonText(tester, 'dt').style?.color, t.dangerBg);
      expect(_buttonText(tester, 'dl').style?.color, t.dangerBg);
    });

    testWidgets('ghost uses transparent bg and inverted border/text', (
      tester,
    ) async {
      final t = _greenTokens.button;
      await tester.pumpWidget(
        _wrap(
          Column(
            children: [
              ZBaseButton(
                label: 'ghost-primary',
                ghost: true,
                onPressed: () {},
              ),
              ZBaseButton(
                label: 'ghost-default',
                type: ZBaseButtonType.defaultType,
                ghost: true,
                onPressed: () {},
              ),
              ZBaseButton(
                label: 'ghost-disabled',
                ghost: true,
                disabled: true,
                onPressed: () {},
              ),
            ],
          ),
        ),
      );

      final gp = _buttonMaterial(
        tester,
        find.widgetWithText(ZBaseButton, 'ghost-primary'),
      );
      expect(gp.color, Colors.transparent);
      expect((gp.shape! as OutlinedBorder).side.color, t.primaryBg);
      expect(_buttonText(tester, 'ghost-primary').style?.color, t.primaryBg);

      final gd = _buttonMaterial(
        tester,
        find.widgetWithText(ZBaseButton, 'ghost-default'),
      );
      expect(gd.color, Colors.transparent);
      expect((gd.shape! as OutlinedBorder).side.color, t.ghostDefaultColor);

      final gdis = _buttonMaterial(
        tester,
        find.widgetWithText(ZBaseButton, 'ghost-disabled'),
      );
      expect(gdis.color, Colors.transparent);
      expect((gdis.shape! as OutlinedBorder).side.color, t.ghostDisabledColor);
    });
  });

  group('ZBaseButton sizes, shapes, icons & layout', () {
    testWidgets('supports sm, md, lg heights', (tester) async {
      final t = _greenTokens.button;
      await tester.pumpWidget(
        _wrap(
          Column(
            children: [
              ZBaseButton(
                label: 'sm',
                size: ZBaseButtonSize.sm,
                onPressed: () {},
              ),
              ZBaseButton(
                label: 'md',
                size: ZBaseButtonSize.md,
                onPressed: () {},
              ),
              ZBaseButton(
                label: 'lg',
                size: ZBaseButtonSize.lg,
                onPressed: () {},
              ),
            ],
          ),
        ),
      );

      expect(
        tester.getSize(find.widgetWithText(ZBaseButton, 'sm')).height,
        t.heightSm,
      );
      expect(
        tester.getSize(find.widgetWithText(ZBaseButton, 'md')).height,
        t.heightMd,
      );
      expect(
        tester.getSize(find.widgetWithText(ZBaseButton, 'lg')).height,
        t.heightLg,
      );
    });

    testWidgets('supports circle, defaultShape, and icon-only square', (
      tester,
    ) async {
      final t = _greenTokens.button;
      await tester.pumpWidget(
        _wrap(
          Row(
            children: [
              ZBaseButton(
                key: const Key('circle'),
                icon: const Icon(Icons.search),
                shape: ZBaseButtonShape.circle,
                size: ZBaseButtonSize.md,
                onPressed: () {},
              ),
              ZBaseButton(
                key: const Key('square'),
                icon: const Icon(Icons.add),
                shape: ZBaseButtonShape.defaultShape,
                size: ZBaseButtonSize.sm,
                onPressed: () {},
              ),
            ],
          ),
        ),
      );

      final circleSize = tester.getSize(find.byKey(const Key('circle')));
      expect(circleSize.width, t.heightMd);
      expect(circleSize.height, t.heightMd);

      final squareSize = tester.getSize(find.byKey(const Key('square')));
      expect(squareSize.width, t.heightSm);
      expect(squareSize.height, t.heightSm);
    });

    testWidgets('positions icon at start or end and supports custom child', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          Column(
            children: [
              ZBaseButton(
                label: 'Start',
                icon: const Icon(Icons.search),
                iconPosition: ZBaseButtonIconPosition.start,
                onPressed: () {},
              ),
              ZBaseButton(
                label: 'End',
                icon: const Icon(Icons.arrow_forward),
                iconPosition: ZBaseButtonIconPosition.end,
                onPressed: () {},
              ),
              ZBaseButton(
                onPressed: () {},
                child: const Text('Custom'),
              ),
            ],
          ),
        ),
      );

      expect(
        tester.getCenter(find.byIcon(Icons.search)).dx,
        lessThan(tester.getCenter(find.text('Start')).dx),
      );
      expect(
        tester.getCenter(find.byIcon(Icons.arrow_forward)).dx,
        greaterThan(tester.getCenter(find.text('End')).dx),
      );
      expect(find.text('Custom'), findsOneWidget);
    });

    testWidgets('block expands to parent width while default hugs content', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          SizedBox(
            width: 300,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ZBaseButton(
                  label: 'Full',
                  block: true,
                  onPressed: () {},
                ),
                ZBaseButton(
                  label: 'Hug',
                  block: false,
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      );

      expect(
        tester.getSize(find.widgetWithText(ZBaseButton, 'Full')).width,
        300,
      );
      expect(
        tester.getSize(find.widgetWithText(ZBaseButton, 'Hug')).width,
        lessThan(300),
      );
    });

    testWidgets('autoInsertSpace formats only two Chinese characters', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          Column(
            children: [
              ZBaseButton(label: '确定', onPressed: () {}),
              ZBaseButton(
                label: '取消',
                autoInsertSpace: false,
                onPressed: () {},
              ),
              ZBaseButton(label: '去预订', onPressed: () {}),
              ZBaseButton(label: 'OK', onPressed: () {}),
            ],
          ),
        ),
      );

      expect(find.text('确 定'), findsOneWidget);
      expect(find.text('取消'), findsOneWidget);
      expect(find.text('去预订'), findsOneWidget);
      expect(find.text('OK'), findsOneWidget);
    });
  });

  group('ZBaseButton loading, disabled, href, group & theme', () {
    testWidgets('loading shows spinner, keeps label, and blocks tap', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        _wrap(
          ZBaseButton(
            label: '保存',
            loading: true,
            onPressed: () => taps++,
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('保 存'), findsOneWidget);
      await tester.tap(find.byType(ZBaseButton));
      expect(taps, 0);
    });

    testWidgets('loadingDelay delays spinner and cancels cleanly on stop', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          ZBaseButton(
            label: '查询',
            loading: true,
            loadingDelay: const Duration(milliseconds: 300),
            onPressed: () {},
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsNothing);
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byType(CircularProgressIndicator), findsNothing);

      // Stop loading before delay finishes; no pending timer should remain.
      await tester.pumpWidget(
        _wrap(
          ZBaseButton(
            label: '查询',
            loading: false,
            loadingDelay: const Duration(milliseconds: 300),
            onPressed: () {},
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(CircularProgressIndicator), findsNothing);

      // Now verify delayed spinner does appear when loading stays true.
      await tester.pumpWidget(
        _wrap(
          ZBaseButton(
            label: '查询',
            loading: true,
            loadingDelay: const Duration(milliseconds: 300),
            loadingIcon: const Icon(Icons.hourglass_top),
            onPressed: () {},
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byIcon(Icons.hourglass_top), findsOneWidget);
    });

    testWidgets('disabled and null onPressed block taps', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _wrap(
          Column(
            children: [
              ZBaseButton(
                label: 'disabled-flag',
                disabled: true,
                onPressed: () => taps++,
              ),
              const ZBaseButton(
                label: 'null-callback',
                onPressed: null,
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.widgetWithText(ZBaseButton, 'disabled-flag'));
      await tester.tap(find.widgetWithText(ZBaseButton, 'null-callback'));
      expect(taps, 0);
    });

    testWidgets('href triggers onHrefTap and exposes link semantics', (
      tester,
    ) async {
      String? tappedUrl;
      await tester.pumpWidget(
        _wrap(
          ZBaseButton(
            label: '官网',
            type: ZBaseButtonType.link,
            href: 'https://example.com',
            onHrefTap: (url) => tappedUrl = url,
            onPressed: null,
          ),
        ),
      );

      await tester.tap(find.byType(ZBaseButton));
      expect(tappedUrl, 'https://example.com');

      final semantics = tester.widget<Semantics>(
        find
            .descendant(
              of: find.byType(ZBaseButton),
              matching: find.byType(Semantics),
            )
            .first,
      );
      expect(semantics.properties.link, isTrue);
    });

    testWidgets('ZBaseButtonGroup shares size/disabled and joins corners', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        _wrap(
          ZBaseButtonGroup(
            size: ZBaseButtonSize.sm,
            shape: ZBaseButtonShape.defaultShape,
            disabled: true,
            children: [
              ZBaseButton(label: '左', onPressed: () => taps++),
              ZBaseButton(label: '中', onPressed: () => taps++),
              ZBaseButton(label: '右', onPressed: () => taps++),
            ],
          ),
        ),
      );

      for (final label in ['左', '中', '右']) {
        final finder = find.widgetWithText(ZBaseButton, label);
        expect(
          tester.getSize(finder).height,
          _greenTokens.button.heightSm,
        );
        await tester.tap(finder);
      }
      expect(taps, 0);

      final leftShape = _buttonMaterial(
        tester,
        find.widgetWithText(ZBaseButton, '左'),
      ).shape! as OutlinedBorder;
      final midShape = _buttonMaterial(
        tester,
        find.widgetWithText(ZBaseButton, '中'),
      ).shape! as OutlinedBorder;
      final rightShape = _buttonMaterial(
        tester,
        find.widgetWithText(ZBaseButton, '右'),
      ).shape! as OutlinedBorder;

      final leftOuter =
          leftShape.getOuterPath(const Rect.fromLTWH(0, 0, 40, 32));
      final midOuter = midShape.getOuterPath(const Rect.fromLTWH(0, 0, 40, 32));
      final rightOuter =
          rightShape.getOuterPath(const Rect.fromLTWH(0, 0, 40, 32));
      // Inner corners are sharp (contain point near (39.5, 0.5) / (0.5, 0.5)), outer corners are rounded.
      expect(leftOuter.contains(const Offset(0.2, 0.2)), isFalse);
      expect(leftOuter.contains(const Offset(39.8, 0.2)), isTrue);
      expect(midOuter.contains(const Offset(0.2, 0.2)), isTrue);
      expect(midOuter.contains(const Offset(39.8, 0.2)), isTrue);
      expect(rightOuter.contains(const Offset(0.2, 0.2)), isTrue);
      expect(rightOuter.contains(const Offset(39.8, 0.2)), isFalse);
    });

    testWidgets('updates colors when theme switches between brands', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          ZBaseButton(label: 'Brand', onPressed: () {}),
          tokens: _greenTokens,
        ),
      );
      expect(_buttonMaterial(tester).color, _greenTokens.button.primaryBg);

      await tester.pumpWidget(
        _wrap(
          ZBaseButton(label: 'Brand', onPressed: () {}),
          tokens: _blueTokens,
        ),
      );
      await tester.pumpAndSettle();
      expect(_buttonMaterial(tester).color, _blueTokens.button.primaryBg);
    });
  });

  group('ZBaseButton border regressions', () {
    testWidgets(
      'outlined and dashed buttons paint single un-inset border with expected radius',
      (tester) async {
        final t = _greenTokens.button;
        await tester.pumpWidget(
          _wrap(
            Column(
              children: [
                ZBaseButton(
                  label: 'Secondary',
                  type: ZBaseButtonType.secondary,
                  onPressed: () {},
                ),
                ZBaseButton(
                  label: 'Dashed',
                  type: ZBaseButtonType.dashed,
                  onPressed: () {},
                ),
                ZBaseButton(
                  label: 'Pill',
                  type: ZBaseButtonType.secondary,
                  shape: ZBaseButtonShape.round,
                  onPressed: () {},
                ),
              ],
            ),
          ),
        );

        for (final (label, expectedRadius) in [
          ('Secondary', t.radiusDefaultMd),
          ('Dashed', t.radiusDefaultMd),
          ('Pill', t.heightMd / 2),
        ]) {
          final btnFinder = find.widgetWithText(ZBaseButton, label);
          final materialFinder = find
              .descendant(
                of: btnFinder,
                matching: find.byType(Material),
              )
              .first;
          final animContainerFinder = find
              .descendant(
                of: btnFinder,
                matching: find.byType(AnimatedContainer),
              )
              .first;

          // Material is NOT inset by 1px from outer ShapeDecoration.
          expect(tester.getRect(materialFinder), tester.getRect(btnFinder));

          // Outer AnimatedContainer carries no border side (no duplicate border paint).
          final container = tester.widget<AnimatedContainer>(
            animContainerFinder,
          );
          final decoration = container.decoration! as ShapeDecoration;
          final outerShape = decoration.shape as RoundedRectangleBorder;
          expect(outerShape.side, BorderSide.none);

          // defaultShape uses radiusDefaultMd; round clamps to height / 2 (not 999.0).
          final radius = outerShape.borderRadius.resolve(TextDirection.ltr);
          expect(radius.topLeft, Radius.circular(expectedRadius));
          expect(radius.bottomRight, Radius.circular(expectedRadius));
        }
      },
    );

    testWidgets(
      'dashed buttons render cleanly across round, defaultShape, circle, and compact group',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            Column(
              children: [
                ZBaseButton(
                  label: 'Round',
                  type: ZBaseButtonType.dashed,
                  shape: ZBaseButtonShape.round,
                  onPressed: () {},
                ),
                ZBaseButton(
                  label: 'Default',
                  type: ZBaseButtonType.dashed,
                  shape: ZBaseButtonShape.defaultShape,
                  onPressed: () {},
                ),
                ZBaseButton(
                  icon: const Icon(Icons.search),
                  type: ZBaseButtonType.dashed,
                  shape: ZBaseButtonShape.circle,
                  onPressed: () {},
                ),
                ZBaseButtonGroup(
                  shape: ZBaseButtonShape.round,
                  children: [
                    ZBaseButton(
                      label: '左',
                      type: ZBaseButtonType.dashed,
                      onPressed: () {},
                    ),
                    ZBaseButton(
                      label: '右',
                      type: ZBaseButtonType.dashed,
                      onPressed: () {},
                    ),
                  ],
                ),
              ],
            ),
          ),
        );

        expect(tester.takeException(), isNull);
      },
    );
  });

  group('ZBaseButton gradient variant', () {
    testWidgets(
      'renders gradient Ink with primaryGradient and switches with theme',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            ZBaseButton(
              label: 'Gradient',
              variant: ZBaseButtonVariant.gradient,
              onPressed: () {},
            ),
            tokens: _greenTokens,
          ),
        );

        final inkFinder = find.descendant(
          of: find.byType(ZBaseButton),
          matching: find.byType(Ink),
        );
        expect(inkFinder, findsOneWidget);
        final greenInk = tester.widget<Ink>(inkFinder);
        expect(
          (greenInk.decoration! as BoxDecoration).gradient,
          _greenTokens.button.primaryGradient,
        );
        expect(
          _buttonText(tester, 'Gradient').style?.color,
          _greenTokens.button.primaryText,
        );

        await tester.pumpWidget(
          _wrap(
            ZBaseButton(
              label: 'Gradient',
              variant: ZBaseButtonVariant.gradient,
              onPressed: () {},
            ),
            tokens: _blueTokens,
          ),
        );
        await tester.pumpAndSettle();

        final blueInk = tester.widget<Ink>(inkFinder);
        expect(
          (blueInk.decoration! as BoxDecoration).gradient,
          _blueTokens.button.primaryGradient,
        );
      },
    );

    testWidgets(
      'resolves semantic color gradients and custom gradient override',
      (tester) async {
        final t = _greenTokens.button;
        final customGradient = LinearGradient(
          colors: [t.primaryBg, t.successBg],
        );
        await tester.pumpWidget(
          _wrap(
            Column(
              children: [
                ZBaseButton(
                  label: 'danger-g',
                  color: ZBaseButtonColor.danger,
                  variant: ZBaseButtonVariant.gradient,
                  onPressed: () {},
                ),
                ZBaseButton(
                  label: 'warning-g',
                  color: ZBaseButtonColor.warning,
                  variant: ZBaseButtonVariant.gradient,
                  onPressed: () {},
                ),
                ZBaseButton(
                  label: 'success-g',
                  color: ZBaseButtonColor.success,
                  variant: ZBaseButtonVariant.gradient,
                  onPressed: () {},
                ),
                ZBaseButton(
                  label: 'default-g',
                  color: ZBaseButtonColor.defaultColor,
                  variant: ZBaseButtonVariant.gradient,
                  onPressed: () {},
                ),
                ZBaseButton(
                  label: 'custom-g',
                  gradient: customGradient,
                  onPressed: () {},
                ),
              ],
            ),
          ),
        );

        Gradient? gradientOf(String label) {
          final ink = tester.widget<Ink>(
            find.descendant(
              of: find.widgetWithText(ZBaseButton, label),
              matching: find.byType(Ink),
            ),
          );
          return (ink.decoration! as BoxDecoration).gradient;
        }

        expect(gradientOf('danger-g'), t.dangerGradient);
        expect(gradientOf('warning-g'), t.warningGradient);
        expect(gradientOf('success-g'), t.successGradient);
        expect(gradientOf('default-g'), t.defaultGradient);
        expect(gradientOf('custom-g'), customGradient);
      },
    );

    testWidgets(
      'disabled gradient button falls back to disabledBg without gradient',
      (tester) async {
        final t = _greenTokens.button;
        await tester.pumpWidget(
          _wrap(
            ZBaseButton(
              label: 'Disabled',
              variant: ZBaseButtonVariant.gradient,
              disabled: true,
              onPressed: () {},
            ),
          ),
        );

        expect(
          find.descendant(
            of: find.byType(ZBaseButton),
            matching: find.byType(Ink),
          ),
          findsNothing,
        );
        expect(_buttonMaterial(tester).color, t.disabledBg);
        expect(
          (_buttonMaterial(tester).shape! as OutlinedBorder).side.color,
          t.disabledBorder,
        );
        expect(_buttonText(tester, 'Disabled').style?.color, t.disabledText);
      },
    );

    testWidgets(
      'loading button with null onPressed keeps brand color instead of disabled style',
      (tester) async {
        final t = _greenTokens.button;
        await tester.pumpWidget(
          _wrap(
            const ZBaseButton(
              label: '加载中...',
              loading: true,
              onPressed: null,
            ),
          ),
        );
        expect(_buttonMaterial(tester).color, t.primaryBg);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
      },
    );
  });
}
