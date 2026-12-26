import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

Widget _wrap({
  required Widget child,
  Color primary = const Color(0xFF1EAD6F),
  Brightness brightness = Brightness.light,
  double textScale = 1.0,
}) {
  return MaterialApp(
    locale: ZLocaleController.zhCN,
    supportedLocales: ZLocaleController.supported,
    localizationsDelegates: ZLocalizations.localizationsDelegates,
    theme:
        ZTokens.fromPrimary(primary, brightness: brightness).toMaterialTheme(),
    home: MediaQuery(
      data: MediaQueryData(
        size: const Size(400, 700),
        textScaler: TextScaler.linear(textScale),
      ),
      child: Scaffold(body: child),
    ),
  );
}

void main() {
  group('ZShareSheet', () {
    testWidgets('opens multi-row sheet, returns selected option, and cancels',
        (tester) async {
      ZShareOption? result;
      var selectedByCallback = '';
      var optionTapCount = 0;

      final rows = [
        [
          ZShareOption(
            id: 'chat',
            label: '发送给同事',
            icon: const Icon(Icons.chat_bubble_outline_rounded),
            onTap: () => optionTapCount++,
          ),
          const ZShareOption(
            id: 'disabled',
            label: '暂不可用',
            icon: Icon(Icons.block_rounded),
            disabled: true,
          ),
        ],
        const [
          ZShareOption(
            id: 'copy',
            label: '复制链接',
            description: '含有效期',
            icon: Icon(Icons.link_rounded),
          ),
        ],
      ];

      await tester.pumpWidget(
        _wrap(
          child: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await showZShareSheet(
                  context: context,
                  title: '分享行程',
                  subtitle: '选择转发或导出方式',
                  rows: rows,
                  onSelect: (option) => selectedByCallback = option.id,
                );
              },
              child: const Text('打开分享'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('打开分享'));
      await tester.pumpAndSettle();
      expect(find.text('分享行程'), findsOneWidget);
      expect(find.text('含有效期'), findsOneWidget);

      // Tapping disabled option does nothing.
      await tester.tap(find.byKey(ZShareSheet.optionKey('disabled')));
      await tester.pumpAndSettle();
      expect(find.text('分享行程'), findsOneWidget);

      // Tapping enabled option invokes callbacks and pops with option.
      await tester.tap(find.byKey(ZShareSheet.optionKey('chat')));
      await tester.pumpAndSettle();
      expect(result?.id, 'chat');
      expect(selectedByCallback, 'chat');
      expect(optionTapCount, 1);

      // Re-open and cancel returns null.
      await tester.tap(find.text('打开分享'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ZShareSheet.cancelButtonKey));
      await tester.pumpAndSettle();
      expect(result, isNull);
    });

    testWidgets('renders inline ZShareSheet across brightness and 1.5x scale',
        (tester) async {
      for (final brightness in Brightness.values) {
        await tester.pumpWidget(
          _wrap(
            brightness: brightness,
            textScale: 1.5,
            child: const Align(
              alignment: Alignment.bottomCenter,
              child: ZShareSheet(
                title: '导出选项',
                options: [
                  ZShareOption(
                    id: 'pdf',
                    label: '导出 PDF',
                    icon: Icon(Icons.picture_as_pdf_outlined),
                  ),
                  ZShareOption(
                    id: 'link',
                    label: '复制行程链接',
                    icon: Icon(Icons.link_rounded),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('导出选项'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });
  });
}
