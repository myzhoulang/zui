import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

void main() {
  group('DriverStatusCard', () {
    testWidgets('renders plate, driver info, tag, and fires action callbacks', (
      tester,
    ) async {
      var called = false;
      var chatted = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: ZTokens.fromPrimary(const Color(0xFF1EAD6F)).toMaterialTheme(),
          home: Scaffold(
            body: DriverStatusCard(
              plateNumber: '浙A·D88296',
              vehicleDesc: '白色 比亚迪汉 EV',
              driverName: '陈师傅',
              statusHeadline: '司机距您 1.1km · 预计 3 分钟到达',
              tagLabel: '司机接驾',
              onCallPressed: () => called = true,
              onChatPressed: () => chatted = true,
            ),
          ),
        ),
      );

      expect(find.text('浙A·D88296'), findsOneWidget);
      expect(find.text('司机接驾'), findsOneWidget);
      expect(find.textContaining('陈师傅'), findsOneWidget);

      await tester.tap(find.text('联系'));
      await tester.tap(find.text('消息'));
      expect(called, isTrue);
      expect(chatted, isTrue);
    });
  });

  group('CenterPickupPin', () {
    testWidgets('shows title/subtitle when idle and prompt when dragging', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ZTokens.fromPrimary(const Color(0xFF5373DB)).toMaterialTheme(),
          home: const Scaffold(
            body: Center(
              child: CenterPickupPin(
                title: '西湖文化广场南门',
                subtitle: '推荐上车点 · 步行 40m',
              ),
            ),
          ),
        ),
      );

      expect(find.text('西湖文化广场南门'), findsOneWidget);
      expect(find.text('推荐上车点 · 步行 40m'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          theme: ZTokens.fromPrimary(const Color(0xFF5373DB)).toMaterialTheme(),
          home: const Scaffold(
            body: Center(
              child: CenterPickupPin(
                title: '西湖文化广场南门',
                subtitle: '推荐上车点 · 步行 40m',
                isDragging: true,
              ),
            ),
          ),
        ),
      );

      expect(find.text('松手确认上车点'), findsOneWidget);
      expect(find.text('推荐上车点 · 步行 40m'), findsNothing);
    });
  });
}
