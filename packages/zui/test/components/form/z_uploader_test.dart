import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

void main() {
  Widget wrap(Widget child, {ZTokens? tokens, double textScale = 1.0}) {
    final t = tokens ?? ZTokens.fromPrimary(const Color(0xFF1EAD6F));
    return MaterialApp(
      theme: t.toMaterialTheme(),
      locale: ZLocaleController.zhCN,
      supportedLocales: ZLocaleController.supported,
      localizationsDelegates: ZLocalizations.localizationsDelegates,
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: child,
          ),
        ),
      ),
    );
  }

  testWidgets('renders states and triggers pick/preview/retry/delete callbacks',
      (tester) async {
    var picked = 0;
    String? deletedId;
    String? retriedId;
    String? previewedId;

    final files = [
      const ZUploadFile(
        id: '1',
        name: 'receipt.pdf',
        status: ZUploadStatus.done,
      ),
      const ZUploadFile(
        id: '2',
        name: 'hotel.jpg',
        status: ZUploadStatus.uploading,
        progress: 0.65,
      ),
      const ZUploadFile(
        id: '3',
        name: 'ticket.png',
        status: ZUploadStatus.failed,
      ),
    ];

    await tester.pumpWidget(
      wrap(
        ZUploader(
          files: files,
          maxCount: 5,
          onPick: () => picked++,
          onDelete: (file, _) => deletedId = file.id,
          onRetry: (file, _) => retriedId = file.id,
          onPreview: (file, _) => previewedId = file.id,
        ),
      ),
    );

    expect(find.text('65%'), findsOneWidget);
    expect(find.text('点击重试'), findsOneWidget);

    await tester.tap(find.byKey(ZUploader.addTileKey));
    await tester.pump();
    expect(picked, 1);

    await tester.tap(find.byKey(ZUploader.fileKey(0)));
    await tester.pump();
    expect(previewedId, '1');

    await tester.tap(find.byKey(ZUploader.fileKey(2)));
    await tester.pump();
    expect(retriedId, '3');

    await tester.tap(find.byKey(ZUploader.deleteKey(0)));
    await tester.pump();
    expect(deletedId, '1');
  });

  testWidgets('hides upload tile at maxCount and validates inside ZForm',
      (tester) async {
    final formController = ZFormController();
    await tester.pumpWidget(
      wrap(
        ZForm(
          controller: formController,
          child: ZUploader(
            name: 'attachments',
            files: const [],
            maxCount: 2,
            validator: (list) =>
                (list == null || list.isEmpty) ? '请至少上传 1 张票据' : null,
            onPick: () {},
          ),
        ),
      ),
    );

    expect(formController.validate(scrollToFirstError: false), isFalse);
    await tester.pump();
    expect(find.text('请至少上传 1 张票据'), findsOneWidget);

    await tester.pumpWidget(
      wrap(
        ZUploader(
          files: const [
            ZUploadFile(id: '1', name: 'a.jpg'),
            ZUploadFile(id: '2', name: 'b.jpg'),
          ],
          maxCount: 2,
          onPick: () {},
        ),
      ),
    );
    expect(find.byKey(ZUploader.addTileKey), findsNothing);
  });

  testWidgets('passes 6-theme 360px 1.3x textScaler and 44x44 touch targets',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    const primaries = [
      Color(0xFF1EAD6F),
      Color(0xFF5373DB),
      Color(0xFFFADB14),
    ];
    for (final primary in primaries) {
      for (final brightness in Brightness.values) {
        await tester.pumpWidget(
          wrap(
            ZUploader(
              files: const [
                ZUploadFile(id: '1', name: 'long_invoice_filename_2026.pdf'),
                ZUploadFile(
                  id: '2',
                  name: 'uploading.png',
                  status: ZUploadStatus.uploading,
                  progress: 0.4,
                ),
                ZUploadFile(
                  id: '3',
                  name: 'failed.png',
                  status: ZUploadStatus.failed,
                ),
              ],
              onPick: () {},
              onDelete: (_, __) {},
              onRetry: (_, __) {},
              onPreview: (_, __) {},
            ),
            tokens: ZTokens.fromPrimary(primary, brightness: brightness),
            textScale: 1.3,
          ),
        );
        await tester.pump(const Duration(milliseconds: 350));
        expect(tester.takeException(), isNull);

        final delSize = tester.getSize(find.byKey(ZUploader.deleteKey(0)));
        final addSize = tester.getSize(find.byKey(ZUploader.addTileKey));
        expect(delSize.width, greaterThanOrEqualTo(44));
        expect(delSize.height, greaterThanOrEqualTo(44));
        expect(addSize.width, greaterThanOrEqualTo(44));
        expect(addSize.height, greaterThanOrEqualTo(44));
      }
    }
  });
}
