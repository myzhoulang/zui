import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

final Uint8List _kValidPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

void main() {
  Widget wrap(Widget child, {ZTokens? tokens}) {
    final t = tokens ?? ZTokens.fromPrimary(const Color(0xFF1EAD6F));
    return MaterialApp(
      theme: t.toMaterialTheme(),
      home: Scaffold(body: Center(child: child)),
    );
  }

  testWidgets('renders all 5 preset sizes and text initial extraction',
      (tester) async {
    await tester.pumpWidget(
      wrap(
        const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ZAvatar(size: ZAvatarSize.xs, text: 'a'),
            ZAvatar(size: ZAvatarSize.sm, text: ' 陈 '),
            ZAvatar(size: ZAvatarSize.md),
            ZAvatar(size: ZAvatarSize.lg, shape: ZAvatarShape.rounded),
            ZAvatar(size: ZAvatarSize.xl, icon: Icons.flight_rounded),
          ],
        ),
      ),
    );

    expect(find.text('A'), findsOneWidget);
    expect(find.text('陈'), findsOneWidget);
    expect(find.byIcon(Icons.person_rounded), findsNWidgets(2));
    expect(find.byIcon(Icons.flight_rounded), findsOneWidget);
    expect(tester.getSize(find.byType(ZAvatar).at(0)), const Size(24, 24));
    expect(tester.getSize(find.byType(ZAvatar).at(4)), const Size(64, 64));
  });

  testWidgets('falls back to text when image fails to decode', (tester) async {
    await tester.pumpWidget(
      wrap(
        ZAvatar(
          image: MemoryImage(Uint8List.fromList([0, 1, 2, 3])),
          text: '林',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('林'), findsOneWidget);
  });

  testWidgets('renders valid image provider and handles tap', (tester) async {
    var tapped = 0;
    await tester.pumpWidget(
      wrap(
        ZAvatar(
          image: MemoryImage(_kValidPng),
          semanticLabel: '用户头像',
          onTap: () => tapped++,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(Image), findsOneWidget);
    await tester.tap(find.byType(ZAvatar));
    expect(tapped, 1);
  });

  testWidgets('ZAvatarGroup caps visible avatars and shows +N overflow',
      (tester) async {
    await tester.pumpWidget(
      wrap(
        const ZAvatarGroup(
          maxCount: 3,
          items: [
            ZAvatar(text: 'A'),
            ZAvatar(text: 'B'),
            ZAvatar(text: 'C'),
            ZAvatar(text: 'D'),
            ZAvatar(text: 'E'),
          ],
        ),
      ),
    );

    expect(find.text('A'), findsOneWidget);
    expect(find.text('B'), findsOneWidget);
    expect(find.text('C'), findsOneWidget);
    expect(find.text('D'), findsNothing);
    expect(find.text('+2'), findsOneWidget);
  });
}
