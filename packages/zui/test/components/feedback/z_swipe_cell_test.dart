import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

void main() {
  Widget wrap(Widget child, {ZTokens? tokens, double textScale = 1.0}) {
    final t = tokens ?? ZTokens.fromPrimary(const Color(0xFF1EAD6F));
    return MaterialApp(
      theme: t.toMaterialTheme(),
      builder: (context, inner) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
        ),
        child: inner!,
      ),
      home: Scaffold(body: child),
    );
  }

  testWidgets('swipes open, closes sibling via group controller, fires action',
      (tester) async {
    final group = ZSwipeCellGroupController();
    final ctrlA = ZSwipeCellController();
    final ctrlB = ZSwipeCellController();
    addTearDown(ctrlA.dispose);
    addTearDown(ctrlB.dispose);

    var deleted = 0;

    await tester.pumpWidget(
      wrap(
        ListView(
          children: [
            ZSwipeCell(
              controller: ctrlA,
              groupController: group,
              rightActions: [
                ZSwipeAction(
                  label: '删除',
                  tone: ZSwipeActionTone.danger,
                  onPressed: () => deleted++,
                ),
              ],
              child: const ZListTile(title: '行程 A', showDivider: false),
            ),
            ZSwipeCell(
              controller: ctrlB,
              groupController: group,
              rightActions: const [
                ZSwipeAction(
                  label: '归档',
                  tone: ZSwipeActionTone.primary,
                ),
              ],
              child: const ZListTile(title: '行程 B', showDivider: false),
            ),
          ],
        ),
      ),
    );

    // Swipe A left to reveal delete
    await tester.drag(find.text('行程 A'), const Offset(-120, 0));
    await tester.pumpAndSettle();
    expect(ctrlA.isOpen, isTrue);

    // Open B programmatically -> auto closes A
    ctrlB.openRight();
    await tester.pumpAndSettle();
    expect(ctrlA.isOpen, isFalse);
    expect(ctrlB.isOpen, isTrue);

    // Re-open A and tap delete action
    ctrlA.openRight();
    await tester.pumpAndSettle();
    await tester
        .tap(find.byKey(ZSwipeCell.actionKey(ZSwipeSide.right, 0)).first);
    await tester.pumpAndSettle();
    expect(deleted, 1);
    expect(ctrlA.isOpen, isFalse);
  });

  testWidgets('passes 6-theme 360px 1.3x textScaler without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    for (final primary in [
      const Color(0xFF1EAD6F),
      const Color(0xFF5373DB),
      const Color(0xFFFADB14),
    ]) {
      for (final brightness in Brightness.values) {
        await tester.pumpWidget(
          wrap(
            const ZSwipeCell(
              rightActions: [
                ZSwipeAction(label: '置顶', tone: ZSwipeActionTone.primary),
                ZSwipeAction(label: '删除', tone: ZSwipeActionTone.danger),
              ],
              child: ZListTile(
                title: '杭州东 → 上海虹桥 G7502',
                subtitle: '待审批 · 差规内',
                showDivider: false,
              ),
            ),
            tokens: ZTokens.fromPrimary(primary, brightness: brightness),
            textScale: 1.3,
          ),
        );
        await tester.pump(const Duration(milliseconds: 350));
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('rubber-bands beyond action width and springs back cleanly',
      (tester) async {
    final ctrl = ZSwipeCellController();
    addTearDown(ctrl.dispose);

    await tester.pumpWidget(
      wrap(
        ZSwipeCell(
          controller: ctrl,
          rightActions: const [
            ZSwipeAction(
              label: '删除',
              width: 80,
              tone: ZSwipeActionTone.danger,
            ),
          ],
          child: const ZListTile(title: '橡皮筋测试', showDivider: false),
        ),
      ),
    );

    final startLeft = tester.getTopLeft(find.text('橡皮筋测试')).dx;
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('橡皮筋测试')),
    );
    await gesture.moveBy(const Offset(-160, 0));
    await tester.pump();
    final draggedDelta = startLeft - tester.getTopLeft(find.text('橡皮筋测试')).dx;
    expect(draggedDelta, greaterThan(80));
    expect(draggedDelta, lessThan(160));

    await gesture.up();
    await tester.pumpAndSettle();
    expect(ctrl.isOpen, isTrue);
    final settledDelta = startLeft - tester.getTopLeft(find.text('橡皮筋测试')).dx;
    expect(settledDelta, closeTo(80, 1.0));
  });

  testWidgets('snaps immediately when disableAnimations is true',
      (tester) async {
    final ctrl = ZSwipeCellController();
    addTearDown(ctrl.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: ZTokens.fromPrimary(const Color(0xFF1EAD6F)).toMaterialTheme(),
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: ZSwipeCell(
              controller: ctrl,
              rightActions: const [
                ZSwipeAction(
                  label: '删除',
                  width: 80,
                  tone: ZSwipeActionTone.danger,
                ),
              ],
              child: const ZListTile(title: '无动效侧滑', showDivider: false),
            ),
          ),
        ),
      ),
    );

    final startLeft = tester.getTopLeft(find.text('无动效侧滑')).dx;
    ctrl.openRight();
    await tester.pump();
    expect(
      startLeft - tester.getTopLeft(find.text('无动效侧滑')).dx,
      closeTo(80, 0.5),
    );
  });

  testWidgets(
      'collapseAndDismiss smoothly shrinks height to 0 and resolves future',
      (tester) async {
    final controller = ZSwipeCellController();
    addTearDown(controller.dispose);
    var dismissed = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: ZTokens.fromPrimary(const Color(0xFF1EAD6F)).toMaterialTheme(),
        home: Scaffold(
          body: ZSwipeCell(
            controller: controller,
            rightActions: [
              ZSwipeAction(
                label: '删除',
                tone: ZSwipeActionTone.danger,
                onPressed: () {},
              ),
            ],
            child: const SizedBox(
              height: 60,
              width: double.infinity,
              child: Text('待删除行'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final initialHeight = tester.getSize(find.byType(ZSwipeCell)).height;
    expect(initialHeight, closeTo(60, 1.0));

    final future =
        controller.collapseAndDismiss().then((_) => dismissed = true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final midHeight = tester.getSize(find.byType(ZSwipeCell)).height;
    expect(midHeight, lessThan(initialHeight));
    expect(midHeight, greaterThan(0.0));
    expect(dismissed, isFalse);

    await tester.pumpAndSettle();
    await future;
    expect(dismissed, isTrue);
    expect(tester.getSize(find.byType(ZSwipeCell)).height, 0.0);

    // Reduced motion resolves immediately.
    final reducedCtrl = ZSwipeCellController();
    addTearDown(reducedCtrl.dispose);
    var reducedDone = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: ZTokens.fromPrimary(const Color(0xFF1EAD6F)).toMaterialTheme(),
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: ZSwipeCell(
              controller: reducedCtrl,
              child: const SizedBox(height: 60, child: Text('无动效行')),
            ),
          ),
        ),
      ),
    );
    final rf = reducedCtrl.collapseAndDismiss().then((_) => reducedDone = true);
    await tester.pump();
    await rf;
    expect(reducedDone, isTrue);
    expect(tester.getSize(find.byType(ZSwipeCell)).height, 0.0);
  });

  testWidgets(
    'removing collapsed row without key resets reused state for next item and preserves child State on collapse start',
    (tester) async {
      final ctrlA = ZSwipeCellController();
      final ctrlB = ZSwipeCellController();
      addTearDown(ctrlA.dispose);
      addTearDown(ctrlB.dispose);
      var items = <(String, ZSwipeCellController)>[
        ('行A', ctrlA),
        ('行B', ctrlB),
      ];
      late StateSetter setHostState;
      await tester.pumpWidget(
        MaterialApp(
          theme: ZTokens.fromPrimary(const Color(0xFF1EAD6F)).toMaterialTheme(),
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                setHostState = setState;
                return Column(
                  children: [
                    for (final (label, ctrl) in items)
                      ZSwipeCell(
                        controller: ctrl,
                        child: _KeepAliveProbe(label: label),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      );

      final firstProbe = tester
          .state<_KeepAliveProbeState>(find.byType(_KeepAliveProbe).first);
      firstProbe.markDirty();
      await tester.pump();
      expect(find.text('行A:marked'), findsOneWidget);

      final f = ctrlA.collapseAndDismiss();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      // Child State survived wrapping into collapse AnimatedBuilder.
      expect(find.text('行A:marked'), findsOneWidget);

      await tester.pumpAndSettle();
      await f;

      setHostState(() {
        items = <(String, ZSwipeCellController)>[('行B', ctrlB)];
      });
      await tester.pumpAndSettle();
      expect(find.text('行B:clean'), findsOneWidget);
      expect(tester.getSize(find.byType(ZSwipeCell)).height, greaterThan(0.0));
    },
  );
}

class _KeepAliveProbe extends StatefulWidget {
  const _KeepAliveProbe({required this.label});
  final String label;

  @override
  State<_KeepAliveProbe> createState() => _KeepAliveProbeState();
}

class _KeepAliveProbeState extends State<_KeepAliveProbe> {
  bool marked = false;

  void markDirty() => setState(() => marked = true);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      width: double.infinity,
      child: Text('${widget.label}:${marked ? 'marked' : 'clean'}'),
    );
  }
}
