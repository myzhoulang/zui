import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/src/internal/z_focus_surface.dart';
import 'package:zui/src/internal/z_pressable.dart';
import 'package:zui/zui.dart';

final _lightTokens = ZTokens.fromPrimary(const Color(0xFF1EAD6F));
final _darkTokens = ZTokens.fromPrimary(
  const Color(0xFF5373DB),
  brightness: Brightness.dark,
);

Widget _wrap(Widget child, {ZTokens? tokens}) {
  final effectiveTokens = tokens ?? _lightTokens;
  return MaterialApp(
    theme: effectiveTokens.toMaterialTheme(),
    locale: ZLocaleController.zhCN,
    supportedLocales: ZLocaleController.supported,
    localizationsDelegates: ZLocalizations.localizationsDelegates,
    home: Scaffold(
      body: Center(
        child: SizedBox(width: 360, child: child),
      ),
    ),
  );
}

List<BoxShadow>? _focusShadowsIn(WidgetTester tester, Finder scope) {
  final surfaceFinder = find.descendant(
    of: scope,
    matching: find.byType(ZFocusSurface),
    matchRoot: true,
  );
  expect(surfaceFinder, findsWidgets);
  final firstSurface = surfaceFinder.first;

  final decoratedBoxes = find.descendant(
    of: firstSurface,
    matching: find.byType(DecoratedBox),
  );
  for (final element in decoratedBoxes.evaluate()) {
    final widget = element.widget as DecoratedBox;
    final decoration = widget.decoration;
    if (decoration is ShapeDecoration && decoration.shadows != null) {
      return decoration.shadows;
    }
  }

  final animContainers = find.descendant(
    of: firstSurface,
    matching: find.byType(AnimatedContainer),
  );
  for (final element in animContainers.evaluate()) {
    final widget = element.widget as AnimatedContainer;
    final decoration = widget.decoration;
    if (decoration is ShapeDecoration && decoration.shadows != null) {
      return decoration.shadows;
    }
  }
  return null;
}

InkWell _firstInkWellIn(WidgetTester tester, Finder scope) {
  return tester.widget<InkWell>(
    find
        .descendant(
          of: scope,
          matching: find.byType(InkWell),
          matchRoot: true,
        )
        .first,
  );
}

void _focusInkWellIn(WidgetTester tester, Finder scope) {
  final inkWell = find
      .descendant(
        of: scope,
        matching: find.byType(InkWell),
        matchRoot: true,
      )
      .first;
  final inner = find
      .descendant(
        of: inkWell,
        matching: find.byType(GestureDetector),
      )
      .first;
  Focus.of(tester.element(inner)).requestFocus();
}

void main() {
  group('Shared ZFocusSurface & InkWell standardization', () {
    testWidgets(
      'ZPressable exposes focusNode, autofocus, canRequestFocus, onHover, onFocusChange, shapeBorder and renders focusRingColor across light/dark',
      (tester) async {
        for (final tokens in [_lightTokens, _darkTokens]) {
          final focusNode = FocusNode();
          var tapped = 0;
          var hovered = false;
          var focused = false;
          const shape = StadiumBorder();

          await tester.pumpWidget(
            _wrap(
              ZPressable(
                focusNode: focusNode,
                shapeBorder: shape,
                onTap: () => tapped++,
                onHover: (v) => hovered = v,
                onFocusChange: (v) => focused = v,
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('Pressable'),
                ),
              ),
              tokens: tokens,
            ),
          );

          final inkWell = _firstInkWellIn(tester, find.byType(ZPressable));
          expect(inkWell.splashColor, Colors.transparent);
          expect(inkWell.highlightColor, Colors.transparent);
          expect(inkWell.hoverColor, Colors.transparent);
          expect(inkWell.focusColor, Colors.transparent);
          expect(inkWell.customBorder, shape);

          // Hover triggers callback.
          final gesture =
              await tester.createGesture(kind: PointerDeviceKind.mouse);
          await gesture.addPointer(location: Offset.zero);
          await gesture.moveTo(tester.getCenter(find.text('Pressable')));
          await tester.pump();
          expect(hovered, isTrue);
          await gesture.removePointer();

          // Focus shows focusRingColor BoxShadow and triggers onFocusChange.
          focusNode.requestFocus();
          await tester.pumpAndSettle();
          expect(focused, isTrue);
          final shadows = _focusShadowsIn(tester, find.byType(ZPressable));
          expect(shadows, isNotNull);
          expect(shadows!.single.color, tokens.button.focusRingColor);
          expect(shadows.single.spreadRadius, 2);

          // Enter and Space activate ZPressable.
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await tester.pump();
          expect(tapped, 1);

          await tester.sendKeyEvent(LogicalKeyboardKey.space);
          await tester.pump();
          expect(tapped, 2);

          focusNode.dispose();
        }
      },
    );

    testWidgets('ZPressable respects canRequestFocus: false', (tester) async {
      final focusNode = FocusNode();
      await tester.pumpWidget(
        _wrap(
          ZPressable(
            focusNode: focusNode,
            canRequestFocus: false,
            onTap: () {},
            child: const Text('Unfocusable'),
          ),
        ),
      );

      focusNode.requestFocus();
      await tester.pump();
      expect(focusNode.hasFocus, isFalse);
      focusNode.dispose();
    });

    testWidgets(
      'ZBaseButton, ZFilterChip, ZTag, ZFormRow, and ZTabs share InkWell focus ring, hover, and Enter/Space activation',
      (tester) async {
        var buttonCount = 0;
        var chipCount = 0;
        var tagTapCount = 0;
        var tagCloseCount = 0;
        var rowTapCount = 0;
        var clearCount = 0;
        var tabIndex = 0;

        final buttonNode = FocusNode();
        final chipNode = FocusNode();
        final rowNode = FocusNode();
        final controller = TextEditingController(text: 'Hello');

        await tester.pumpWidget(
          _wrap(
            SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ZBaseButton(
                    label: 'Confirm',
                    focusNode: buttonNode,
                    onPressed: () => buttonCount++,
                  ),
                  ZFilterChip(
                    label: 'Filter',
                    selected: true,
                    focusNode: chipNode,
                    onTap: () => chipCount++,
                  ),
                  ZTag(
                    label: 'DualTag',
                    closable: true,
                    onTap: () => tagTapCount++,
                    onClose: () => tagCloseCount++,
                  ),
                  ZFormRow(
                    label: 'PickerRow',
                    value: 'Select',
                    focusNode: rowNode,
                    onTap: () => rowTapCount++,
                  ),
                  ZFormRow(
                    label: 'EditableRow',
                    controller: controller,
                    clearable: true,
                    onClear: () => clearCount++,
                  ),
                  ZTabs(
                    activeIndex: tabIndex,
                    onChange: (i) => tabIndex = i,
                    tabs: const [
                      ZTabPane(title: 'TabA'),
                      ZTabPane(title: 'TabB'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // 1. ZBaseButton
        buttonNode.requestFocus();
        await tester.pumpAndSettle();
        expect(
          _focusShadowsIn(tester, find.byType(ZBaseButton))!.single.color,
          _lightTokens.button.focusRingColor,
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(buttonCount, 1);

        // 2. ZFilterChip
        chipNode.requestFocus();
        await tester.pumpAndSettle();
        expect(
          _focusShadowsIn(tester, find.byType(ZFilterChip))!.single.color,
          _lightTokens.button.focusRingColor,
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump();
        expect(chipCount, 1);

        // 3. ZTag dual-target: unclipped Stack + >= 44x44 targets + keyboard activation on both zones
        final tagFinder = find.byType(ZTag);
        final tagStack = tester.widget<Stack>(
          find.descendant(of: tagFinder, matching: find.byType(Stack)).first,
        );
        expect(tagStack.clipBehavior, Clip.none);
        final closeSize = tester.getSize(find.byKey(ZTag.closeButtonKey));
        expect(closeSize.width, greaterThanOrEqualTo(44));
        expect(closeSize.height, greaterThanOrEqualTo(44));

        final tagPressables = find.descendant(
          of: tagFinder,
          matching: find.byType(ZPressable),
        );
        expect(tagPressables, findsNWidgets(2));

        // Focus primary tag target and activate with Enter.
        _focusInkWellIn(tester, tagPressables.at(0));
        await tester.pumpAndSettle();
        expect(
          _focusShadowsIn(tester, tagPressables.at(0))!.single.color,
          _lightTokens.button.focusRingColor,
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(tagTapCount, 1);

        // Focus close target and activate with Space.
        _focusInkWellIn(tester, find.byKey(ZTag.closeButtonKey));
        await tester.pumpAndSettle();
        expect(
          _focusShadowsIn(tester, find.byKey(ZTag.closeButtonKey))!
              .single
              .color,
          _lightTokens.button.focusRingColor,
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump();
        expect(tagCloseCount, 1);

        // 4. ZFormRow tappable row
        rowNode.requestFocus();
        await tester.pumpAndSettle();
        expect(
          _focusShadowsIn(tester, find.byType(ZFormRow).first)!.single.color,
          _lightTokens.button.focusRingColor,
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(rowTapCount, 1);

        // 5. ZFormRow clear button
        _focusInkWellIn(tester, find.byKey(ZFormRow.clearButtonKey));
        await tester.pumpAndSettle();
        expect(
          _focusShadowsIn(tester, find.byKey(ZFormRow.clearButtonKey))!
              .single
              .color,
          _lightTokens.button.focusRingColor,
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump();
        expect(clearCount, 1);
        expect(controller.text, isEmpty);

        // 6. ZTabs focus + Enter activation
        _focusInkWellIn(
          tester,
          find.ancestor(
            of: find.text('TabB'),
            matching: find.byType(ZPressable),
          ),
        );
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(tabIndex, 1);

        buttonNode.dispose();
        chipNode.dispose();
        rowNode.dispose();
        controller.dispose();
      },
    );
  });

  group('Composite control arrow-key navigation & roving Tab', () {
    testWidgets(
      'ZTabs supports roving Tab, ArrowRight/ArrowLeft wrapping, skipping disabled tabs, and Space/Enter selection',
      (tester) async {
        final beforeNode = FocusNode();
        final afterNode = FocusNode();
        var active = 0;

        await tester.pumpWidget(
          _wrap(
            Column(
              children: [
                ZBaseButton(
                  label: 'Before',
                  focusNode: beforeNode,
                  onPressed: () {},
                ),
                ZTabs(
                  onChange: (i) => active = i,
                  tabs: const [
                    ZTabPane(title: 'First'),
                    ZTabPane(title: 'Disabled', disabled: true),
                    ZTabPane(title: 'Third'),
                  ],
                ),
                ZBaseButton(
                  label: 'After',
                  focusNode: afterNode,
                  onPressed: () {},
                ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Start on Before button, Tab enters ZTabs once (on First).
        beforeNode.requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(beforeNode.hasFocus, isFalse);
        expect(afterNode.hasFocus, isFalse);

        // ArrowRight skips Disabled tab and focuses Third.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(active, 2);

        // ArrowRight wraps back to First.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pumpAndSettle();
        expect(active, 0);

        // Tab leaves ZTabs in one step to After button.
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(afterNode.hasFocus, isTrue);

        beforeNode.dispose();
        afterNode.dispose();
      },
    );

    testWidgets(
      'ZTabs vertical supports ArrowDown/ArrowUp navigation',
      (tester) async {
        var active = 0;
        await tester.pumpWidget(
          _wrap(
            ZTabs(
              direction: ZTabsDirection.vertical,
              contentHeight: 200,
              onChange: (i) => active = i,
              tabs: const [
                ZTabPane(title: 'V1', content: Text('C1')),
                ZTabPane(title: 'V2', content: Text('C2')),
                ZTabPane(title: 'V3', content: Text('C3')),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();

        _focusInkWellIn(
          tester,
          find.ancestor(
            of: find.text('V1'),
            matching: find.byType(ZPressable),
          ),
        );
        await tester.pump();

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(active, 1);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pumpAndSettle();
        expect(active, 0);
      },
    );

    testWidgets(
      'ZRadioGroup supports roving Tab, ArrowDown/ArrowUp navigation, skipping disabled options, and Space/Enter selection',
      (tester) async {
        final beforeNode = FocusNode();
        final afterNode = FocusNode();
        var selected = 'a';

        await tester.pumpWidget(
          _wrap(
            StatefulBuilder(
              builder: (context, setState) {
                return Column(
                  children: [
                    ZBaseButton(
                      label: 'Before',
                      focusNode: beforeNode,
                      onPressed: () {},
                    ),
                    ZRadioGroup<String>(
                      value: selected,
                      onChanged: (v) => setState(() => selected = v),
                      options: const [
                        ZRadioOption(value: 'a', label: 'Option A'),
                        ZRadioOption(
                          value: 'b',
                          label: 'Option B',
                          disabled: true,
                        ),
                        ZRadioOption(value: 'c', label: 'Option C'),
                      ],
                    ),
                    ZBaseButton(
                      label: 'After',
                      focusNode: afterNode,
                      onPressed: () {},
                    ),
                  ],
                );
              },
            ),
          ),
        );

        beforeNode.requestFocus();
        await tester.pump();

        // Tab enters ZRadioGroup at selected option A.
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();

        // ArrowDown skips disabled B and moves to C; Space selects C.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump();
        expect(selected, 'c');

        // ArrowUp moves back to A; Enter selects A.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(selected, 'a');

        // Tab exits ZRadioGroup to After button in one step.
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(afterNode.hasFocus, isTrue);

        beforeNode.dispose();
        afterNode.dispose();
      },
    );

    testWidgets(
      'ZCheckboxGroup supports roving Tab, ArrowDown/ArrowUp and horizontal ArrowRight/ArrowLeft navigation, and Space toggling',
      (tester) async {
        final beforeNode = FocusNode();
        final afterNode = FocusNode();
        var values = <String>{};

        await tester.pumpWidget(
          _wrap(
            StatefulBuilder(
              builder: (context, setState) {
                return Column(
                  children: [
                    ZBaseButton(
                      label: 'Before',
                      focusNode: beforeNode,
                      onPressed: () {},
                    ),
                    ZCheckboxGroup<String>(
                      direction: Axis.horizontal,
                      values: values,
                      onChanged: (v) => setState(() => values = v),
                      options: const [
                        ZCheckboxOption(value: 'x', label: 'Check X'),
                        ZCheckboxOption(
                          value: 'y',
                          label: 'Check Y',
                          disabled: true,
                        ),
                        ZCheckboxOption(value: 'z', label: 'Check Z'),
                      ],
                    ),
                    ZBaseButton(
                      label: 'After',
                      focusNode: afterNode,
                      onPressed: () {},
                    ),
                  ],
                );
              },
            ),
          ),
        );

        beforeNode.requestFocus();
        await tester.pump();

        // Tab enters ZCheckboxGroup at Check X.
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump();
        expect(values, {'x'});

        // ArrowRight skips disabled Check Y and focuses Check Z.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump();
        expect(values, {'x', 'z'});

        // Tab exits ZCheckboxGroup in one step.
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(afterNode.hasFocus, isTrue);

        beforeNode.dispose();
        afterNode.dispose();
      },
    );
  });

  group('Bare WidgetsApp and Overlay mounting without Scaffold or Material',
      () {
    testWidgets(
      'all interactive controls render and activate in bare WidgetsApp without No Material widget found',
      (tester) async {
        var pressableTaps = 0;
        var buttonTaps = 0;
        var chipTaps = 0;
        var tagTaps = 0;
        var rowTaps = 0;
        var checked = false;
        var radioVal = 'a';
        var tabIdx = 0;

        await tester.pumpWidget(
          WidgetsApp(
            color: const Color(0xFF1EAD6F),
            locale: ZLocaleController.zhCN,
            supportedLocales: ZLocaleController.supported,
            localizationsDelegates: ZLocalizations.localizationsDelegates,
            builder: (context, _) {
              return DefaultTextStyle(
                style:
                    ZTextStyles.body.copyWith(color: const Color(0xFF1F2329)),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ZBaseButton(
                        label: 'BareBtn',
                        onPressed: () => buttonTaps++,
                      ),
                      ZPressable(
                        onTap: () => pressableTaps++,
                        child: const Text('BarePressable'),
                      ),
                      ZFilterChip(
                        label: 'BareChip',
                        selected: true,
                        onTap: () => chipTaps++,
                      ),
                      ZTag(
                        label: 'BareTag',
                        closable: true,
                        onTap: () => tagTaps++,
                        onClose: () {},
                      ),
                      ZFormRow(
                        label: 'BareRow',
                        value: 'Pick',
                        onTap: () => rowTaps++,
                      ),
                      ZCheckbox(
                        value: checked,
                        label: 'BareCheck',
                        onChanged: (v) => checked = v,
                      ),
                      ZRadio<String>(
                        value: 'b',
                        groupValue: radioVal,
                        label: 'BareRadio',
                        onChanged: (v) => radioVal = v,
                      ),
                      ZTabs(
                        activeIndex: tabIdx,
                        onChange: (i) => tabIdx = i,
                        tabs: const [
                          ZTabPane(title: 'BareTab1'),
                          ZTabPane(title: 'BareTab2'),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('BareBtn'));
        await tester.tap(find.text('BarePressable'));
        await tester.tap(find.text('BareChip'));
        await tester.tap(find.text('BareRow'));
        await tester.tap(find.text('BareCheck'));
        await tester.tap(find.text('BareRadio'));
        await tester.tap(find.text('BareTab2'));
        await tester.tapAt(
          tester.getTopLeft(find.byType(ZTag)) + const Offset(10, 22),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(buttonTaps, 1);
        expect(pressableTaps, 1);
        expect(chipTaps, 1);
        expect(tagTaps, 1);
        expect(rowTaps, 1);
        expect(checked, isTrue);
        expect(radioVal, 'b');
        expect(tabIdx, 1);
      },
    );

    testWidgets(
      'interactive controls render cleanly inside an Overlay entry without ancestor Material',
      (tester) async {
        var tapped = false;
        late OverlayEntry entry;

        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Overlay(
              initialEntries: [
                entry = OverlayEntry(
                  builder: (context) => Center(
                    child: ZPressable(
                      onTap: () => tapped = true,
                      child: const Text('OverlayAction'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
        addTearDown(entry.remove);

        expect(tester.takeException(), isNull);
        await tester.tap(find.text('OverlayAction'));
        await tester.pump();
        expect(tapped, isTrue);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
