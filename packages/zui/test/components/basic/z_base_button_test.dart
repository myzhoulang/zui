import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

class _CountingCanvas implements Canvas {
  _CountingCanvas(this._delegate);

  final Canvas _delegate;
  int drawPathCount = 0;
  int translateCount = 0;
  int saveCount = 0;
  int restoreCount = 0;
  Offset? lastTranslate;
  Path? lastDrawnPath;
  Paint? lastDrawPathPaint;

  @override
  void drawPath(Path path, Paint paint) {
    drawPathCount++;
    lastDrawnPath = path;
    lastDrawPathPaint = paint;
    _delegate.drawPath(path, paint);
  }

  @override
  void save() {
    saveCount++;
    _delegate.save();
  }

  @override
  void restore() {
    restoreCount++;
    _delegate.restore();
  }

  @override
  void translate(double dx, double dy) {
    translateCount++;
    lastTranslate = Offset(dx, dy);
    _delegate.translate(dx, dy);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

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

    testWidgets(
      'dashed border batches into 1 drawPath and caches path across color changes and collapseLeft modes',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            Column(
              children: [
                ZBaseButton(
                  label: 'SingleDashed',
                  type: ZBaseButtonType.dashed,
                  onPressed: () {},
                ),
                ZBaseButtonGroup(
                  children: [
                    ZBaseButton(
                      label: 'GroupLeft',
                      type: ZBaseButtonType.dashed,
                      onPressed: () {},
                    ),
                    ZBaseButton(
                      label: 'GroupRight',
                      type: ZBaseButtonType.dashed,
                      onPressed: () {},
                    ),
                  ],
                ),
              ],
            ),
          ),
        );

        final standaloneBorder = _buttonMaterial(
          tester,
          find.widgetWithText(ZBaseButton, 'SingleDashed'),
        ).shape! as OutlinedBorder;
        final collapsedBorder = _buttonMaterial(
          tester,
          find.widgetWithText(ZBaseButton, 'GroupRight'),
        ).shape! as OutlinedBorder;

        const rect = Rect.fromLTWH(0, 0, 200, 40);
        const colors = <Color>[
          Color(0xFF1EAD6F),
          Color(0xFF5373DB),
          Color(0xFFE53935),
        ];

        Path? paintBorderAndVerify(OutlinedBorder baseBorder) {
          Path? cachedPath;
          for (var i = 0; i < colors.length; i++) {
            final colored = i == 0
                ? baseBorder.copyWith(
                    side: baseBorder.side.copyWith(color: colors[i]),
                  )
                : ShapeBorder.lerp(
                    baseBorder.copyWith(
                      side: baseBorder.side.copyWith(color: colors[i - 1]),
                    ),
                    baseBorder.copyWith(
                      side: baseBorder.side.copyWith(color: colors[i]),
                    ),
                    1.0,
                  )! as OutlinedBorder;
            final recorder = ui.PictureRecorder();
            final canvas = _CountingCanvas(Canvas(recorder));
            colored.paint(canvas, rect, textDirection: TextDirection.ltr);
            recorder.endRecording();

            expect(canvas.drawPathCount, 1);
            expect(canvas.translateCount, 0);
            expect(canvas.lastDrawPathPaint?.strokeCap, StrokeCap.butt);
            expect(
              canvas.lastDrawPathPaint?.color.toARGB32(),
              colors[i].toARGB32(),
            );
            expect(canvas.lastDrawnPath, isNotNull);
            if (cachedPath == null) {
              cachedPath = canvas.lastDrawnPath;
            } else {
              expect(identical(canvas.lastDrawnPath, cachedPath), isTrue);
            }
          }
          return cachedPath;
        }

        final standalonePath = paintBorderAndVerify(standaloneBorder);
        final collapsedPath = paintBorderAndVerify(collapsedBorder);
        expect(identical(standalonePath, collapsedPath), isFalse);
      },
    );

    testWidgets(
      'dashed border translates non-zero rect offsets and skips empty or invisible borders',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            ZBaseButton(
              label: 'OffsetDashed',
              type: ZBaseButtonType.dashed,
              onPressed: () {},
            ),
          ),
        );

        final border = _buttonMaterial(tester).shape! as OutlinedBorder;

        final zeroRecorder = ui.PictureRecorder();
        final zeroCanvas = _CountingCanvas(Canvas(zeroRecorder));
        border.paint(
          zeroCanvas,
          const Rect.fromLTWH(0, 0, 200, 40),
          textDirection: TextDirection.ltr,
        );
        zeroRecorder.endRecording();

        expect(zeroCanvas.drawPathCount, 1);
        expect(zeroCanvas.translateCount, 0);
        expect(zeroCanvas.saveCount, 0);
        expect(zeroCanvas.restoreCount, 0);

        final offsetRecorder = ui.PictureRecorder();
        final offsetCanvas = _CountingCanvas(Canvas(offsetRecorder));
        border.paint(
          offsetCanvas,
          const Rect.fromLTWH(16, 24, 200, 40),
          textDirection: TextDirection.ltr,
        );
        offsetRecorder.endRecording();

        expect(offsetCanvas.drawPathCount, 1);
        expect(offsetCanvas.translateCount, 1);
        expect(offsetCanvas.lastTranslate, const Offset(16, 24));
        expect(offsetCanvas.saveCount, 1);
        expect(offsetCanvas.restoreCount, 1);
        expect(
          identical(offsetCanvas.lastDrawnPath, zeroCanvas.lastDrawnPath),
          isTrue,
        );

        final edgeRecorder = ui.PictureRecorder();
        final edgeCanvas = _CountingCanvas(Canvas(edgeRecorder));
        border.paint(edgeCanvas, Rect.zero, textDirection: TextDirection.ltr);
        border.paint(
          edgeCanvas,
          const Rect.fromLTWH(0, 0, 200, 0),
          textDirection: TextDirection.ltr,
        );
        border.copyWith(side: BorderSide.none).paint(
              edgeCanvas,
              const Rect.fromLTWH(0, 0, 200, 40),
              textDirection: TextDirection.ltr,
            );
        border.copyWith(side: border.side.copyWith(width: 0)).paint(
              edgeCanvas,
              const Rect.fromLTWH(0, 0, 200, 40),
              textDirection: TextDirection.ltr,
            );
        edgeRecorder.endRecording();

        expect(edgeCanvas.drawPathCount, 0);
      },
    );

    testWidgets(
      'dashed border cache evicts oldest entries when exceeding 32 unique sizes',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            ZBaseButton(
              label: 'CacheEvict',
              type: ZBaseButtonType.dashed,
              onPressed: () {},
            ),
          ),
        );

        final border = _buttonMaterial(tester).shape! as OutlinedBorder;

        Path paintSize(double width) {
          final recorder = ui.PictureRecorder();
          final canvas = _CountingCanvas(Canvas(recorder));
          border.paint(
            canvas,
            Rect.fromLTWH(0, 0, width, 40),
            textDirection: TextDirection.ltr,
          );
          recorder.endRecording();
          expect(canvas.drawPathCount, 1);
          return canvas.lastDrawnPath!;
        }

        final firstPath = paintSize(101);
        Path? lastPath;
        for (var i = 1; i < 33; i++) {
          lastPath = paintSize(101.0 + i);
        }

        // Most recently used entry remains cached.
        expect(identical(paintSize(133), lastPath), isTrue);
        // Oldest entry was evicted after 32 newer unique entries.
        expect(identical(paintSize(101), firstPath), isFalse);
      },
    );

    testWidgets(
      'dashed border microbenchmark: 1,000 repaints of 200x40 with changing colors',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            ZBaseButton(
              label: 'Benchmark',
              type: ZBaseButtonType.dashed,
              onPressed: () {},
            ),
          ),
        );

        final baseBorder = _buttonMaterial(tester).shape! as OutlinedBorder;
        final borders = List<OutlinedBorder>.generate(
          1000,
          (i) => baseBorder.copyWith(
            side: baseBorder.side.copyWith(
              color: Color.fromARGB(255, i % 256, (i * 3) % 256, (i * 7) % 256),
            ),
          ),
        );
        const rect = Rect.fromLTWH(0, 0, 200, 40);

        final warmupRecorder = ui.PictureRecorder();
        final warmupCanvas = _CountingCanvas(Canvas(warmupRecorder));
        for (var i = 0; i < 20; i++) {
          borders[i]
              .paint(warmupCanvas, rect, textDirection: TextDirection.ltr);
        }
        warmupRecorder.endRecording();

        final recorder = ui.PictureRecorder();
        final canvas = _CountingCanvas(Canvas(recorder));
        final stopwatch = Stopwatch()..start();
        for (var i = 0; i < 1000; i++) {
          borders[i].paint(canvas, rect, textDirection: TextDirection.ltr);
        }
        stopwatch.stop();
        recorder.endRecording();

        expect(canvas.drawPathCount, 1000);
        expect(stopwatch.elapsedMilliseconds, lessThan(250));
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

    testWidgets(
      'static button skips AnimatedSwitcher/AnimatedSize/AnimatedOpacity until loading activates',
      (tester) async {
        var loading = false;
        late StateSetter setHostState;
        await tester.pumpWidget(
          _wrap(
            StatefulBuilder(
              builder: (context, setState) {
                setHostState = setState;
                return ZBaseButton(
                  label: '提交',
                  loading: loading,
                  onPressed: () {},
                );
              },
            ),
          ),
        );

        expect(find.byType(AnimatedSwitcher), findsNothing);
        expect(find.byType(AnimatedSize), findsNothing);
        expect(find.byType(AnimatedOpacity), findsNothing);

        setHostState(() => loading = true);
        await tester.pump();
        expect(find.byType(AnimatedSwitcher), findsOneWidget);
        expect(find.byType(AnimatedSize), findsOneWidget);
        expect(find.byType(AnimatedOpacity), findsOneWidget);
        await tester.pump(ZMotion.fast);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
      },
    );

    testWidgets(
      'solid button lazily allocates press scale controller, scales to 0.97 on press, and text/link/disabled/reduced skip scaling',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ZBaseButton(
                  label: '实体按钮',
                  type: ZBaseButtonType.primary,
                  onPressed: () {},
                ),
                ZBaseButton(
                  label: '文字按钮',
                  type: ZBaseButtonType.text,
                  onPressed: () {},
                ),
                ZBaseButton(
                  label: '链接按钮',
                  type: ZBaseButtonType.link,
                  onPressed: () {},
                ),
                const ZBaseButton(
                  label: '禁用按钮',
                  disabled: true,
                  onPressed: null,
                ),
              ],
            ),
          ),
        );

        final solidFinder = find.ancestor(
          of: find.text('实体按钮'),
          matching: find.byType(ZBaseButton),
        );
        final solidState = tester.state<State<ZBaseButton>>(solidFinder);
        expect(ZBaseButton.debugPressControllerOf(solidState), isNull);

        final gesture = await tester.startGesture(
          tester.getCenter(solidFinder),
        );
        await tester.pump();
        final controller = ZBaseButton.debugPressControllerOf(solidState);
        expect(controller, isNotNull);

        await tester.pump(const Duration(milliseconds: 40));
        final midTransform = tester.widget<Transform>(
          find.descendant(of: solidFinder, matching: find.byType(Transform)),
        );
        expect(midTransform.transform.storage[0], lessThan(1.0));
        expect(midTransform.transform.storage[0], greaterThan(0.96));

        await tester.pump(const Duration(milliseconds: 60));
        final pressedTransform = tester.widget<Transform>(
          find.descendant(of: solidFinder, matching: find.byType(Transform)),
        );
        expect(pressedTransform.transform.storage[0], closeTo(0.97, 0.002));

        await gesture.up();
        await tester.pump();
        expect(controller!.status, AnimationStatus.reverse);
        await tester.pumpAndSettle();
        final releasedTransform = tester.widget<Transform>(
          find.descendant(of: solidFinder, matching: find.byType(Transform)),
        );
        expect(releasedTransform.transform.storage[0], closeTo(1.0, 0.002));

        for (final label in const ['文字按钮', '链接按钮', '禁用按钮']) {
          final finder = find.ancestor(
            of: find.text(label),
            matching: find.byType(ZBaseButton),
          );
          final state = tester.state<State<ZBaseButton>>(finder);
          final g = await tester.startGesture(tester.getCenter(finder));
          await tester.pump(const Duration(milliseconds: 60));
          expect(ZBaseButton.debugPressControllerOf(state), isNull);
          await g.up();
          await tester.pump();
        }

        // Reduced motion skips allocating press scale controller.
        await tester.pumpWidget(
          MaterialApp(
            theme:
                ZTokens.fromPrimary(const Color(0xFF1EAD6F)).toMaterialTheme(),
            home: MediaQuery(
              data: const MediaQueryData(disableAnimations: true),
              child: Scaffold(
                body: Center(
                  child: ZBaseButton(
                    label: '无动效按钮',
                    onPressed: () {},
                  ),
                ),
              ),
            ),
          ),
        );
        final reducedFinder = find.byType(ZBaseButton);
        final reducedState = tester.state<State<ZBaseButton>>(reducedFinder);
        final rg = await tester.startGesture(tester.getCenter(reducedFinder));
        await tester.pump(const Duration(milliseconds: 60));
        expect(ZBaseButton.debugPressControllerOf(reducedState), isNull);
        await rg.up();
        await tester.pump();
      },
    );

    testWidgets(
      'resets press scale when interactivity is lost mid-press (loadingDelay expires or onPressed removed)',
      (tester) async {
        var loading = false;
        var hasHandler = true;
        late StateSetter setHostState;
        await tester.pumpWidget(
          _wrap(
            StatefulBuilder(
              builder: (context, setState) {
                setHostState = setState;
                return ZBaseButton(
                  label: '交互复位',
                  loading: loading,
                  loadingDelay: const Duration(milliseconds: 40),
                  onPressed: hasHandler ? () {} : null,
                );
              },
            ),
          ),
        );

        final btnFinder = find.byType(ZBaseButton);
        final state = tester.state<State<ZBaseButton>>(btnFinder);

        // First press creates controller, release to finish first-press path.
        final g1 = await tester.startGesture(tester.getCenter(btnFinder));
        await tester.pump(const Duration(milliseconds: 100));
        await g1.up();
        await tester.pumpAndSettle();

        // Second press: hold while loadingDelay fires -> becomes non-interactive.
        final g2 = await tester.startGesture(tester.getCenter(btnFinder));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(
          ZBaseButton.debugPressControllerOf(state)!.value,
          closeTo(1.0, 0.01),
        );
        setHostState(() => loading = true);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 60));
        await g2.up();
        await tester.pump(const Duration(milliseconds: 200));
        setHostState(() => loading = false);
        await tester.pumpAndSettle();
        expect(
          ZBaseButton.debugPressControllerOf(state)!.value,
          closeTo(0.0, 0.01),
        );

        // Third press: hold while onPressed becomes null -> resets scale.
        final g3 = await tester.startGesture(tester.getCenter(btnFinder));
        await tester.pump(const Duration(milliseconds: 100));
        setHostState(() => hasHandler = false);
        await tester.pumpAndSettle();
        await g3.up();
        setHostState(() => hasHandler = true);
        await tester.pumpAndSettle();
        expect(
          ZBaseButton.debugPressControllerOf(state)!.value,
          closeTo(0.0, 0.01),
        );
      },
    );
  });
}
