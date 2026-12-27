import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

Widget _wrap({
  required Widget child,
  double textScale = 1.0,
}) {
  return MaterialApp(
    locale: ZLocaleController.zhCN,
    supportedLocales: ZLocaleController.supported,
    localizationsDelegates: ZLocalizations.localizationsDelegates,
    theme: ZTokens.fromPrimary(const Color(0xFF1EAD6F)).toMaterialTheme(),
    home: MediaQuery(
      data: MediaQueryData(
        size: const Size(800, 600),
        textScaler: TextScaler.linear(textScale),
      ),
      child: Scaffold(body: child),
    ),
  );
}

void main() {
  group('ZImagePreview', () {
    testWidgets('opens, swipes pages, updates index, and closes via button/Esc',
        (tester) async {
      final changedPages = <int>[];

      await tester.pumpWidget(
        _wrap(
          child: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showZImagePreview(
                context: context,
                itemCount: 3,
                initialIndex: 0,
                onPageChanged: changedPages.add,
                footerBuilder: (_, index) => Text('底部说明 $index'),
                itemBuilder: (_, index) => SizedBox(
                  width: 300,
                  height: 200,
                  child: Center(child: Text('图片页 $index')),
                ),
              ),
              child: const Text('预览'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('预览'));
      await tester.pumpAndSettle();

      expect(find.text('1 / 3'), findsOneWidget);
      expect(find.text('图片页 0'), findsOneWidget);
      expect(find.text('底部说明 0'), findsOneWidget);

      await tester.drag(
        find.byKey(ZImagePreview.pageViewKey),
        const Offset(-500, 0),
      );
      await tester.pumpAndSettle();
      expect(find.text('2 / 3'), findsOneWidget);
      expect(changedPages, [1]);

      // ArrowRight navigates forward.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(find.text('3 / 3'), findsOneWidget);

      // Close via close button.
      await tester.tap(find.byKey(ZImagePreview.closeButtonKey));
      await tester.pumpAndSettle();
      expect(find.byKey(ZImagePreview.pageViewKey), findsNothing);

      // Re-open and close via Escape key.
      await tester.tap(find.text('预览'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byKey(ZImagePreview.pageViewKey), findsNothing);
    });

    testWidgets('shows fallback text when image fails and toggles double-tap',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          textScale: 1.5,
          child: ZImagePreview(
            images: [
              MemoryImage(Uint8List.fromList([0, 1, 2, 3])),
            ],
            closeOnTap: false,
            onClose: () {},
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('图片加载失败'), findsOneWidget);
      expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);

      // Double-tap zooms in and back out.
      final viewerFinder = find.byType(InteractiveViewer);
      final center = tester.getCenter(viewerFinder);
      await tester.tapAt(center);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(center);
      await tester.pumpAndSettle();
      final zoomed = tester
          .widget<InteractiveViewer>(viewerFinder)
          .transformationController!
          .value
          .getMaxScaleOnAxis();
      expect(zoomed, greaterThan(1.5));

      await tester.tapAt(center);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(center);
      await tester.pumpAndSettle();
      final reset = tester
          .widget<InteractiveViewer>(viewerFinder)
          .transformationController!
          .value
          .getMaxScaleOnAxis();
      expect(reset, closeTo(1.0, 0.01));
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'animates double-tap zoom smoothly and jumps instantly under disableAnimations',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          child: const ZImagePreview(
            itemCount: 1,
            itemBuilder: _buildPreviewBox,
            closeOnTap: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final viewerFinder = find.byType(InteractiveViewer);
      final center = tester.getCenter(viewerFinder);
      await tester.tapAt(center);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(center);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      final midScale = tester
          .widget<InteractiveViewer>(viewerFinder)
          .transformationController!
          .value
          .getMaxScaleOnAxis();
      expect(midScale, greaterThan(1.0));
      expect(midScale, lessThan(2.0));

      await tester.pumpAndSettle();
      final endScale = tester
          .widget<InteractiveViewer>(viewerFinder)
          .transformationController!
          .value
          .getMaxScaleOnAxis();
      expect(endScale, closeTo(2.0, 0.01));

      // Under disableAnimations: double-tap jumps straight to target scale.
      await tester.pumpWidget(
        MaterialApp(
          locale: ZLocaleController.zhCN,
          supportedLocales: ZLocaleController.supported,
          localizationsDelegates: ZLocalizations.localizationsDelegates,
          theme: ZTokens.fromPrimary(const Color(0xFF1EAD6F)).toMaterialTheme(),
          home: const MediaQuery(
            data: MediaQueryData(
              size: Size(800, 600),
              disableAnimations: true,
            ),
            child: Scaffold(
              body: ZImagePreview(
                key: ValueKey('reduced_preview'),
                itemCount: 1,
                itemBuilder: _buildPreviewBox,
                closeOnTap: false,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      final reducedViewer = find.byType(InteractiveViewer);
      final reducedCenter = tester.getCenter(reducedViewer);
      await tester.tapAt(reducedCenter);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(reducedCenter);
      await tester.pump();
      final instantScale = tester
          .widget<InteractiveViewer>(reducedViewer)
          .transformationController!
          .value
          .getMaxScaleOnAxis();
      expect(instantScale, closeTo(2.0, 0.01));
      await tester.pumpAndSettle();
    });
  });
}

Widget _buildPreviewBox(BuildContext context, int index) =>
    const SizedBox(width: 300, height: 200);
