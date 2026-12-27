import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

final Uint8List _kValidPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

void main() {
  Widget wrap(Widget child, {Locale locale = ZLocaleController.zhCN}) {
    final t = ZTokens.fromPrimary(const Color(0xFF1EAD6F));
    return MaterialApp(
      theme: t.toMaterialTheme(),
      locale: locale,
      supportedLocales: ZLocaleController.supported,
      localizationsDelegates: ZLocalizations.localizationsDelegates,
      home: Scaffold(body: Center(child: child)),
    );
  }

  testWidgets('renders valid memory image and triggers onTap', (tester) async {
    var tapped = 0;
    await tester.pumpWidget(
      wrap(
        ZImage(
          image: MemoryImage(_kValidPng),
          width: 96,
          height: 64,
          shape: ZImageShape.rounded,
          semanticLabel: '酒店封面',
          onTap: () => tapped++,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Image), findsOneWidget);
    expect(tester.getSize(find.byType(ZImage)), const Size(96, 64));
    await tester.tap(find.byType(ZImage));
    expect(tapped, 1);
  });

  testWidgets('renders error state when image is null or corrupted',
      (tester) async {
    await tester.pumpWidget(
      wrap(
        const ZImage(
          width: 80,
          height: 80,
          shape: ZImageShape.circle,
        ),
      ),
    );
    expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);

    await tester.pumpWidget(
      wrap(
        ZImage(
          image: MemoryImage(Uint8List.fromList([1, 2, 3, 4])),
          width: 80,
          height: 80,
          errorWidget: const Text('自定义失败'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('自定义失败'), findsOneWidget);
  });

  testWidgets(
      'uses AnimatedOpacity fade-in for async image loads and skips it under disableAnimations',
      (tester) async {
    PaintingBinding.instance.imageCache.clear();
    await tester.pumpWidget(
      wrap(
        ZImage(
          image: MemoryImage(_kValidPng),
          width: 96,
          height: 64,
        ),
      ),
    );
    expect(find.byType(AnimatedOpacity), findsOneWidget);
    await tester.pumpAndSettle();

    PaintingBinding.instance.imageCache.clear();
    await tester.pumpWidget(
      MaterialApp(
        theme: ZTokens.fromPrimary(const Color(0xFF1EAD6F)).toMaterialTheme(),
        locale: ZLocaleController.zhCN,
        supportedLocales: ZLocaleController.supported,
        localizationsDelegates: ZLocalizations.localizationsDelegates,
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: Center(
              child: ZImage(
                key: const ValueKey<String>('reduced_image'),
                image: MemoryImage(_kValidPng),
                width: 96,
                height: 64,
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.byType(AnimatedOpacity), findsNothing);
    await tester.pumpAndSettle();
  });
}
