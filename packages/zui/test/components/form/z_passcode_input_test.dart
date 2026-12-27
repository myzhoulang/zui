import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

final _themes = <(String, ZTokens)>[
  ('green-light', ZTokens.fromPrimary(const Color(0xFF1EAD6F))),
  (
    'green-dark',
    ZTokens.fromPrimary(const Color(0xFF1EAD6F), brightness: Brightness.dark),
  ),
  ('blue-light', ZTokens.fromPrimary(const Color(0xFF5373DB))),
  (
    'blue-dark',
    ZTokens.fromPrimary(const Color(0xFF5373DB), brightness: Brightness.dark),
  ),
  ('yellow-light', ZTokens.fromPrimary(const Color(0xFFFADB14))),
  (
    'yellow-dark',
    ZTokens.fromPrimary(const Color(0xFFFADB14), brightness: Brightness.dark),
  ),
];

Widget _wrap(
  Widget child, {
  ZTokens? tokens,
  double width = 375,
  double textScale = 1.0,
}) {
  final effectiveTokens = tokens ?? _themes.first.$2;
  return MaterialApp(
    theme: effectiveTokens.toMaterialTheme(),
    locale: ZLocaleController.zhCN,
    supportedLocales: ZLocaleController.supported,
    localizationsDelegates: ZLocalizations.localizationsDelegates,
    builder: (context, innerChild) => MediaQuery(
      data: MediaQueryData(
        size: Size(width, 812),
        textScaler: TextScaler.linear(textScale),
      ),
      child: innerChild!,
    ),
    home: Scaffold(
      body: Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  );
}

void main() {
  group('ZPasscodeInput', () {
    testWidgets(
      'renders separated and joined modes cleanly across 6 themes at width 360 and 1.3x textScaler',
      (tester) async {
        for (final (name, tokens) in _themes) {
          for (final separated in [true, false]) {
            await tester.pumpWidget(
              _wrap(
                ZPasscodeInput(
                  length: 6,
                  initialValue: '1234',
                  obscureText: false,
                  separated: separated,
                  helperText: '请输入 6 位数字验证码',
                ),
                tokens: tokens,
                width: 360,
                textScale: 1.3,
              ),
            );
            await tester.pump(const Duration(milliseconds: 350));

            expect(
              tester.takeException(),
              isNull,
              reason: 'Failed on $name (separated=$separated)',
            );
            expect(find.text('1'), findsOneWidget);
            expect(find.text('4'), findsOneWidget);
          }
        }
      },
    );

    testWidgets(
      'system keyboard OTP mode filters non-digits, truncates length, fires onChanged & onCompleted',
      (tester) async {
        String? lastChanged;
        String? completedValue;
        var completedCount = 0;

        await tester.pumpWidget(
          _wrap(
            ZPasscodeInput(
              length: 4,
              obscureText: false,
              useSystemKeyboard: true,
              onChanged: (v) => lastChanged = v,
              onCompleted: (v) {
                completedCount++;
                completedValue = v;
              },
            ),
          ),
        );

        await tester.enterText(
          find.byKey(ZPasscodeInput.textFieldKey),
          '12a34b56',
        );
        await tester.pumpAndSettle();

        expect(lastChanged, '1234');
        expect(completedValue, '1234');
        expect(completedCount, 1);
        expect(find.text('1'), findsOneWidget);
        expect(find.text('4'), findsOneWidget);
      },
    );

    testWidgets(
      'custom keyboard payment mode mounts no TextField, pairs with ZNumberKeyboard, and hides plaintext in Semantics',
      (tester) async {
        final ctrl = TextEditingController();
        String? completedValue;
        addTearDown(ctrl.dispose);

        await tester.pumpWidget(
          _wrap(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ZPasscodeInput(
                  length: 6,
                  controller: ctrl,
                  obscureText: true,
                  useSystemKeyboard: false,
                  semanticLabel: '支付密码',
                  onCompleted: (v) => completedValue = v,
                ),
                const SizedBox(height: ZSpacing.s4),
                ZNumberKeyboard(
                  controller: ctrl,
                  maxLength: 6,
                ),
              ],
            ),
          ),
        );

        // 绝不挂载 TextField / 不弹系统软键盘
        expect(find.byType(TextField), findsNothing);

        final semanticsHandle = tester.ensureSemantics();
        try {
          for (final d in ['4', '8', '2', '6', '1']) {
            await tester.tap(find.byKey(ZNumberKeyboard.digitKey(d)));
          }
          await tester.pump();
          expect(ctrl.text, '48261');

          // Semantics 不得暴露明文密码
          final node = tester.getSemantics(find.bySemanticsLabel('支付密码'));
          expect(node.value, '5/6');
          expect(node.value, isNot(contains('48261')));

          // 删除并补齐 6 位触发 onCompleted
          await tester.tap(find.byKey(ZNumberKeyboard.deleteKey));
          await tester.tap(find.byKey(ZNumberKeyboard.digitKey('9')));
          await tester.tap(find.byKey(ZNumberKeyboard.digitKey('0')));
          await tester.pump();

          expect(ctrl.text, '482690');
          expect(completedValue, '482690');
        } finally {
          semanticsHandle.dispose();
        }
      },
    );

    testWidgets(
      'integrates with ZForm validate, setError, reset, and scope disabled',
      (tester) async {
        final formCtrl = ZFormController();
        final otpCtrl = TextEditingController();
        addTearDown(otpCtrl.dispose);

        await tester.pumpWidget(
          _wrap(
            ZForm(
              controller: formCtrl,
              child: ZPasscodeInput(
                name: 'otp',
                length: 4,
                controller: otpCtrl,
                obscureText: false,
                validator: (v) =>
                    (v == null || v.length < 4) ? '请输入完整 4 位验证码' : null,
              ),
            ),
          ),
        );

        expect(formCtrl.validate(), isFalse);
        await tester.pump();
        expect(find.text('请输入完整 4 位验证码'), findsOneWidget);

        await tester.enterText(find.byKey(ZPasscodeInput.textFieldKey), '8866');
        await tester.pump();
        expect(formCtrl.validate(), isTrue);

        formCtrl.setError('otp', '验证码已过期');
        await tester.pump();
        expect(find.text('验证码已过期'), findsOneWidget);

        formCtrl.reset();
        await tester.pump();
        expect(otpCtrl.text, isEmpty);
        expect(find.text('验证码已过期'), findsNothing);

        // ZFormScope disabled 透传
        await tester.pumpWidget(
          _wrap(
            ZForm(
              disabled: true,
              child: ZPasscodeInput(
                controller: otpCtrl,
                useSystemKeyboard: true,
              ),
            ),
          ),
        );
        final tf = tester.widget<TextField>(
          find.byKey(ZPasscodeInput.textFieldKey),
        );
        expect(tf.enabled, isFalse);
      },
    );

    testWidgets(
      'shakes horizontally on new errorText and settles back to zero, skipping shake under disableAnimations',
      (tester) async {
        String? error;
        late StateSetter setHostState;
        await tester.pumpWidget(
          _wrap(
            StatefulBuilder(
              builder: (context, setState) {
                setHostState = setState;
                return ZPasscodeInput(
                  length: 4,
                  value: '12',
                  useSystemKeyboard: false,
                  errorText: error,
                );
              },
            ),
          ),
        );
        final restLeft =
            tester.getTopLeft(find.byKey(ZPasscodeInput.cellKey(0))).dx;

        setHostState(() => error = '密码错误');
        await tester.pump();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 35));
        final midLeft =
            tester.getTopLeft(find.byKey(ZPasscodeInput.cellKey(0))).dx;
        expect((midLeft - restLeft).abs(), greaterThan(1.0));

        await tester.pumpAndSettle();
        final settledLeft =
            tester.getTopLeft(find.byKey(ZPasscodeInput.cellKey(0))).dx;
        // Border widens by 0.5px on error, so shake settles within 0.6px of restLeft.
        expect(settledLeft, closeTo(restLeft, 0.6));

        // Under disableAnimations: no horizontal shake offset.
        String? reducedError;
        late StateSetter setReducedState;
        await tester.pumpWidget(
          MaterialApp(
            locale: ZLocaleController.zhCN,
            supportedLocales: ZLocaleController.supported,
            localizationsDelegates: ZLocalizations.localizationsDelegates,
            theme: _themes.first.$2.toMaterialTheme(),
            home: MediaQuery(
              data: const MediaQueryData(disableAnimations: true),
              child: Scaffold(
                body: StatefulBuilder(
                  builder: (context, setState) {
                    setReducedState = setState;
                    return ZPasscodeInput(
                      length: 4,
                      value: '12',
                      useSystemKeyboard: false,
                      errorText: reducedError,
                    );
                  },
                ),
              ),
            ),
          ),
        );
        final reducedRest =
            tester.getTopLeft(find.byKey(ZPasscodeInput.cellKey(0))).dx;
        setReducedState(() => reducedError = '密码错误');
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 35));
        expect(
          tester.getTopLeft(find.byKey(ZPasscodeInput.cellKey(0))).dx,
          closeTo(reducedRest, 0.6),
        );
      },
    );
  });
}
