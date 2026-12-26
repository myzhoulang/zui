import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

void main() {
  testWidgets('ZStickyHeader pins header at top while scrolling',
      (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: ZTokens.fromPrimary(const Color(0xFF1EAD6F)).toMaterialTheme(),
        home: Scaffold(
          body: SizedBox(
            height: 300,
            child: CustomScrollView(
              controller: controller,
              slivers: [
                const ZStickyHeader(
                  height: 40,
                  showDivider: true,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text('吸顶分组头'),
                    ),
                  ),
                ),
                SliverList.builder(
                  itemCount: 30,
                  itemBuilder: (context, i) => SizedBox(
                    height: 48,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text('行 $i'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(tester.getRect(find.text('吸顶分组头')).top, greaterThanOrEqualTo(0));
    controller.jumpTo(400);
    await tester.pumpAndSettle();
    expect(find.text('吸顶分组头'), findsOneWidget);
    expect(tester.getRect(find.text('吸顶分组头')).top, lessThan(40));
  });
}
