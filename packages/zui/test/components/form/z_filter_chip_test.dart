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

Finder _badgeFinder() {
  return find.byWidgetPredicate(
    (w) => w is CustomPaint && w.size == const Size(9, 10),
  );
}

void main() {
  group('ZFilterChip', () {
    testWidgets('renders label and triggers onTap', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        _wrap(
          ZFilterChip(
            label: '差规标准',
            selected: false,
            onTap: () => tapped = true,
          ),
        ),
      );

      expect(find.text('差规标准'), findsOneWidget);
      await tester.tap(find.byType(ZFilterChip));
      expect(tapped, isTrue);
    });

    testWidgets('unselected state does not render corner badge',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          ZFilterChip(
            label: '商旅精选',
            selected: false,
            onTap: () {},
          ),
        ),
      );

      expect(_badgeFinder(), findsNothing);
    });

    testWidgets(
      'selected state renders 9x10 corner badge flush at bottom-right without overflow',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            ZFilterChip(
              label: '差规标准',
              selected: true,
              onTap: () {},
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        final badge = _badgeFinder();
        expect(badge, findsOneWidget);

        final chipRect = tester.getRect(find.byType(ZFilterChip));
        final badgeRect = tester.getRect(badge);
        expect(badgeRect.size, const Size(9, 10));
        expect(badgeRect.right, chipRect.right);
        expect(badgeRect.bottom, chipRect.bottom);
      },
    );

    testWidgets(
      'renders optional leading icon with default white color and supports iconColor override',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            Column(
              children: [
                ZFilterChip(
                  label: '默认白图标',
                  icon: const Icon(Icons.verified_outlined),
                  selected: true,
                  onTap: () {},
                ),
                ZFilterChip(
                  label: '自定义图标色',
                  icon: const Icon(Icons.bolt),
                  iconColor: _greenTokens.warning,
                  selected: true,
                  onTap: () {},
                ),
              ],
            ),
          ),
        );

        expect(
          tester.getCenter(find.byIcon(Icons.verified_outlined)).dx,
          lessThan(tester.getCenter(find.text('默认白图标')).dx),
        );

        final defaultIconTheme = tester.widget<IconTheme>(
          find
              .ancestor(
                of: find.byIcon(Icons.verified_outlined),
                matching: find.byType(IconTheme),
              )
              .first,
        );
        expect(
          defaultIconTheme.data.color,
          _greenTokens.filterChip.iconColor,
        );
        expect(
          defaultIconTheme.data.color,
          _greenTokens.onPrimary,
        );

        final customIconTheme = tester.widget<IconTheme>(
          find
              .ancestor(
                of: find.byIcon(Icons.bolt),
                matching: find.byType(IconTheme),
              )
              .first,
        );
        expect(customIconTheme.data.color, _greenTokens.warning);
      },
    );

    testWidgets('updates corner badge colors when theme switches', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          ZFilterChip(label: '差规标准', selected: true, onTap: () {}),
          tokens: _greenTokens,
        ),
      );
      final greenPainter = tester.widget<CustomPaint>(_badgeFinder()).painter!;

      await tester.pumpWidget(
        _wrap(
          ZFilterChip(label: '差规标准', selected: true, onTap: () {}),
          tokens: _blueTokens,
        ),
      );
      await tester.pumpAndSettle();
      final bluePainter = tester.widget<CustomPaint>(_badgeFinder()).painter!;

      expect(bluePainter.shouldRepaint(greenPainter), isTrue);
      expect(bluePainter.shouldRepaint(bluePainter), isFalse);

      final container = tester.widget<Container>(
        find.descendant(
          of: find.byType(ZFilterChip),
          matching: find.byType(Container),
        ),
      );
      expect(container.color, _blueTokens.filterChip.selectedBg);
    });

    testWidgets(
      'unselected chip uses readable icon, distinct bg, and semantics',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _wrap(
            ZFilterChip(
              label: '合规认证',
              icon: const Icon(Icons.verified_outlined),
              selected: false,
              onTap: () {},
            ),
          ),
        );

        final t = _greenTokens.filterChip;
        expect(t.unselectedBg, isNot(_greenTokens.bgPage));
        expect(t.unselectedBg, isNot(_greenTokens.surface));

        final iconTheme = tester.widget<IconTheme>(
          find
              .ancestor(
                of: find.byIcon(Icons.verified_outlined),
                matching: find.byType(IconTheme),
              )
              .first,
        );
        expect(iconTheme.data.color, t.unselectedText);

        final semantics = tester.getSemantics(find.byType(ZFilterChip));
        expect(
          semantics.flagsCollection.isButton,
          isTrue,
        );
        expect(
          semantics.flagsCollection.isSelected,
          isNot(isTrue),
        );
        handle.dispose();
      },
    );

    testWidgets(
      'ZFilterChipGroup supports single/multi select, max, onExceedMax, disabled and ZForm',
      (tester) async {
        var selected = <String>{'a'};
        var exceedCount = 0;
        final formController = ZFormController();

        await tester.pumpWidget(
          _wrap(
            StatefulBuilder(
              builder: (context, setState) => ZForm(
                controller: formController,
                child: ZFilterChipGroup<String>(
                  name: 'filters',
                  values: selected,
                  max: 2,
                  onExceedMax: () => exceedCount++,
                  validator: (v) => (v == null || v.isEmpty) ? '至少选一项' : null,
                  options: const [
                    ZFilterChipOption(value: 'a', label: '选项A'),
                    ZFilterChipOption(value: 'b', label: '选项B'),
                    ZFilterChipOption(value: 'c', label: '选项C'),
                    ZFilterChipOption(
                      value: 'd',
                      label: '禁用项',
                      disabled: true,
                    ),
                  ],
                  onChanged: (next) => setState(() => selected = next),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('选项B'));
        await tester.pump();
        expect(selected, {'a', 'b'});

        await tester.tap(find.text('选项C'));
        await tester.pump();
        expect(selected, {'a', 'b'});
        expect(exceedCount, 1);

        await tester.tap(find.text('禁用项'));
        await tester.pump();
        expect(selected, {'a', 'b'});

        await tester.tap(find.text('选项A'));
        await tester.pump();
        await tester.tap(find.text('选项B'));
        await tester.pump();
        expect(selected, isEmpty);
        expect(formController.validate(scrollToFirstError: false), isFalse);
      },
    );

    testWidgets(
      'smoothly transitions background color on selection toggle and snaps under disableAnimations',
      (tester) async {
        var selected = false;
        late StateSetter setHostState;

        await tester.pumpWidget(
          _wrap(
            StatefulBuilder(
              builder: (context, setState) {
                setHostState = setState;
                return ZFilterChip(
                  label: '动效筛选',
                  selected: selected,
                  onTap: () {},
                );
              },
            ),
          ),
        );

        setHostState(() => selected = true);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        final midContainer = tester.widget<Container>(
          find.descendant(
            of: find.byType(ZFilterChip),
            matching: find.byType(Container),
          ),
        );
        expect(midContainer.color, isNot(_greenTokens.filterChip.unselectedBg));
        expect(midContainer.color, isNot(_greenTokens.filterChip.selectedBg));

        await tester.pumpAndSettle();
        final settledContainer = tester.widget<Container>(
          find.descendant(
            of: find.byType(ZFilterChip),
            matching: find.byType(Container),
          ),
        );
        expect(settledContainer.color, _greenTokens.filterChip.selectedBg);

        // Under disableAnimations: jumps directly to selected color.
        var reducedSelected = false;
        late StateSetter setReducedState;
        await tester.pumpWidget(
          MaterialApp(
            theme: _greenTokens.toMaterialTheme(),
            home: MediaQuery(
              data: const MediaQueryData(disableAnimations: true),
              child: Scaffold(
                body: StatefulBuilder(
                  builder: (context, setState) {
                    setReducedState = setState;
                    return ZFilterChip(
                      label: '减弱动效筛选',
                      selected: reducedSelected,
                      onTap: () {},
                    );
                  },
                ),
              ),
            ),
          ),
        );
        setReducedState(() => reducedSelected = true);
        await tester.pump();
        final instantContainer = tester.widget<Container>(
          find.descendant(
            of: find.byType(ZFilterChip),
            matching: find.byType(Container),
          ),
        );
        expect(instantContainer.color, _greenTokens.filterChip.selectedBg);
      },
    );
  });
}
