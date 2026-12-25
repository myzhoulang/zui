import 'dart:async';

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
  double height = 812,
  double textScale = 1.0,
}) {
  final effectiveTokens = tokens ?? _themes.first.$2;
  return MaterialApp(
    theme: effectiveTokens.toMaterialTheme(),
    locale: ZLocaleController.zhCN,
    supportedLocales: ZLocaleController.supported,
    localizationsDelegates: ZLocalizations.localizationsDelegates,
    home: MediaQuery(
      data: MediaQueryData(
        size: Size(width, height),
        textScaler: TextScaler.linear(textScale),
      ),
      child: Scaffold(body: child),
    ),
  );
}

void main() {
  group('ZFormGroup', () {
    testWidgets(
      'renders title, footer, inset, bordered across 6 themes and 1.3x textScaler without overflow',
      (tester) async {
        for (final (name, tokens) in _themes) {
          await tester.pumpWidget(
            _wrap(
              SingleChildScrollView(
                child: ZFormGroup(
                  title: '基础差旅信息（$name）',
                  footer: '请核对出发地与费用科目，提交后进入直属主管审批流程',
                  inset: true,
                  bordered: true,
                  children: const [
                    ZFormRow(label: '出差人', value: '张三', required: true),
                    ZFormRow(
                      label: '出行路线',
                      value: '杭州东 → 北京南',
                      showDivider: false,
                    ),
                  ],
                ),
              ),
              tokens: tokens,
              textScale: 1.3,
              width: 360,
            ),
          );
          await tester.pump(const Duration(milliseconds: 350));
          expect(tester.takeException(), isNull, reason: 'Failed on $name');
          expect(find.text('基础差旅信息（$name）'), findsOneWidget);
          expect(
            find.text('请核对出发地与费用科目，提交后进入直属主管审批流程'),
            findsOneWidget,
          );
          final decorated = tester.widget<DecoratedBox>(
            find
                .descendant(
                  of: find.byType(ClipRRect),
                  matching: find.byType(DecoratedBox),
                )
                .first,
          );
          final decoration = decorated.decoration as BoxDecoration;
          expect(decoration.color, tokens.form.groupBg);
          expect(decoration.border, isNotNull);
        }
      },
    );
  });

  group('ZForm & ZFormController', () {
    testWidgets(
      'validateAndScroll scrolls off-screen first error into view and validates native TextFormField',
      (tester) async {
        tester.view.physicalSize = const Size(375, 812);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final formCtrl = ZFormController();
        final scrollCtrl = ScrollController();
        final applicantCtrl = TextEditingController();
        var nativeValidatorCalled = false;
        addTearDown(scrollCtrl.dispose);
        addTearDown(applicantCtrl.dispose);

        await tester.pumpWidget(
          _wrap(
            ZForm(
              controller: formCtrl,
              child: SingleChildScrollView(
                controller: scrollCtrl,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ZFormGroup(
                      title: '申请信息',
                      inset: true,
                      children: [
                        ZFormRow(
                          name: 'applicant',
                          label: '申请人',
                          controller: applicantCtrl,
                          required: true,
                          clearable: true,
                          placeholder: '请输入姓名',
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? '申请人不能为空'
                              : null,
                        ),
                        for (var i = 0; i < 20; i++)
                          ZFormRow(
                            label: '占位行 ${i + 1}',
                            value: '内容 ${i + 1}',
                          ),
                      ],
                    ),
                    TextFormField(
                      initialValue: '',
                      validator: (v) {
                        nativeValidatorCalled = true;
                        return (v == null || v.isEmpty) ? '原生备注必填' : null;
                      },
                    ),
                    ZBaseButton(
                      label: '提交',
                      onPressed: () {
                        unawaited(formCtrl.validateAndScroll());
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        scrollCtrl.jumpTo(scrollCtrl.position.maxScrollExtent);
        await tester.pumpAndSettle();
        expect(tester.getTopLeft(find.text('申请人')).dy, lessThan(0));

        await tester.tap(find.byType(ZBaseButton));
        await tester.pumpAndSettle();

        final afterDy = tester.getTopLeft(find.text('申请人')).dy;
        expect(afterDy, greaterThanOrEqualTo(0));
        expect(afterDy, lessThan(812));
        expect(find.text('申请人不能为空'), findsOneWidget);
        expect(nativeValidatorCalled, isTrue);
        expect(find.text('原生备注必填'), findsOneWidget);
      },
    );

    testWidgets(
      'clearable ZFormRow stays synced with ZForm validation (zero drift)',
      (tester) async {
        final formCtrl = ZFormController();
        final nameCtrl = TextEditingController(text: '王五');
        addTearDown(nameCtrl.dispose);

        await tester.pumpWidget(
          _wrap(
            ZForm(
              controller: formCtrl,
              child: ZFormRow(
                name: 'name',
                label: '姓名',
                controller: nameCtrl,
                clearable: true,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? '请输入姓名' : null,
              ),
            ),
          ),
        );

        expect(formCtrl.validate(), isTrue);

        await tester.tap(find.byKey(ZFormRow.clearButtonKey));
        await tester.pump();
        expect(nameCtrl.text, isEmpty);

        expect(formCtrl.validate(), isFalse);
        await tester.pump();
        expect(find.text('请输入姓名'), findsOneWidget);

        await tester.enterText(find.byType(TextField), '赵六');
        await tester.pump();
        expect(formCtrl.validate(), isTrue);
      },
    );

    testWidgets(
      'non-editable picker ZFormRow syncs controlled value updates',
      (tester) async {
        final formCtrl = ZFormController();
        var city = '';
        late StateSetter outerSetState;

        await tester.pumpWidget(
          _wrap(
            StatefulBuilder(
              builder: (context, setState) {
                outerSetState = setState;
                return ZForm(
                  controller: formCtrl,
                  child: ZFormRow(
                    name: 'city',
                    label: '出发城市',
                    value: city,
                    placeholder: '请选择城市',
                    isLink: true,
                    validator: (v) =>
                        (v == null || v.isEmpty) ? '请选择出发城市' : null,
                  ),
                );
              },
            ),
          ),
        );

        expect(formCtrl.validate(), isFalse);
        await tester.pump();
        expect(find.text('请选择出发城市'), findsOneWidget);

        outerSetState(() => city = '杭州');
        await tester.pump();
        expect(formCtrl.validate(), isTrue);
        await tester.pump();
        expect(find.text('请选择出发城市'), findsNothing);
      },
    );

    testWidgets(
      'supports setError, setErrors, clearErrors, and clears field server error on edit',
      (tester) async {
        final formCtrl = ZFormController();
        final nameCtrl = TextEditingController(text: '张三');
        final phoneCtrl = TextEditingController(text: '13800138000');
        addTearDown(nameCtrl.dispose);
        addTearDown(phoneCtrl.dispose);

        await tester.pumpWidget(
          _wrap(
            ZForm(
              controller: formCtrl,
              child: Column(
                children: [
                  ZFormRow(
                    name: 'name',
                    label: '姓名',
                    controller: nameCtrl,
                  ),
                  ZFormRow(
                    name: 'phone',
                    label: '手机号',
                    controller: phoneCtrl,
                  ),
                ],
              ),
            ),
          ),
        );

        formCtrl.setError('name', '该姓名已存在');
        await tester.pump();
        expect(find.text('该姓名已存在'), findsOneWidget);
        expect(formCtrl.validate(), isFalse);

        // 用户修改字段值后自动清除服务端错误
        await tester.enterText(find.byType(TextField).first, '张四');
        await tester.pump();
        expect(find.text('该姓名已存在'), findsNothing);
        expect(formCtrl.validate(), isTrue);

        formCtrl.setErrors({
          'name': '姓名风控拦截',
          'phone': '手机号已绑定其他账号',
        });
        await tester.pump();
        expect(find.text('姓名风控拦截'), findsOneWidget);
        expect(find.text('手机号已绑定其他账号'), findsOneWidget);

        formCtrl.clearErrors(['name']);
        await tester.pump();
        expect(find.text('姓名风控拦截'), findsNothing);
        expect(find.text('手机号已绑定其他账号'), findsOneWidget);

        formCtrl.clearErrors();
        await tester.pump();
        expect(find.text('手机号已绑定其他账号'), findsNothing);
        expect(formCtrl.validate(), isTrue);
      },
    );

    testWidgets(
      'supports validateField and scrollToField',
      (tester) async {
        tester.view.physicalSize = const Size(375, 812);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final formCtrl = ZFormController();
        final scrollCtrl = ScrollController();
        final nameCtrl = TextEditingController();
        final phoneCtrl = TextEditingController();
        addTearDown(scrollCtrl.dispose);
        addTearDown(nameCtrl.dispose);
        addTearDown(phoneCtrl.dispose);

        await tester.pumpWidget(
          _wrap(
            ZForm(
              controller: formCtrl,
              child: SingleChildScrollView(
                controller: scrollCtrl,
                child: Column(
                  children: [
                    ZFormRow(
                      name: 'name',
                      label: '姓名',
                      controller: nameCtrl,
                      validator: (v) =>
                          (v == null || v.isEmpty) ? '姓名必填' : null,
                    ),
                    for (var i = 0; i < 20; i++)
                      ZFormRow(label: '占位 ${i + 1}', value: '值 ${i + 1}'),
                    ZFormRow(
                      name: 'phone',
                      label: '手机号',
                      controller: phoneCtrl,
                      validator: (v) =>
                          (v == null || v.length != 11) ? '手机号需为11位' : null,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        expect(formCtrl.validateField('phone'), isFalse);
        await tester.pump();
        expect(find.text('手机号需为11位'), findsOneWidget);
        expect(find.text('姓名必填'), findsNothing);

        unawaited(formCtrl.scrollToField('phone'));
        await tester.pumpAndSettle();
        final phoneDy = tester.getTopLeft(find.text('手机号')).dy;
        expect(phoneDy, greaterThanOrEqualTo(0));
        expect(phoneDy, lessThan(812));
      },
    );

    testWidgets(
      'reset restores ZFormRow and ZFormField<bool> values and save triggers onSaved',
      (tester) async {
        final formCtrl = ZFormController();
        final reasonCtrl = TextEditingController(text: '默认事由');
        String? savedReason;
        bool? savedAgreed;
        addTearDown(reasonCtrl.dispose);

        await tester.pumpWidget(
          _wrap(
            ZForm(
              controller: formCtrl,
              child: Column(
                children: [
                  ZFormRow(
                    name: 'reason',
                    label: '事由',
                    initialValue: '默认事由',
                    controller: reasonCtrl,
                    validator: (v) => (v == null || v.isEmpty) ? '请填写事由' : null,
                    onSaved: (v) => savedReason = v,
                  ),
                  ZFormField<bool>(
                    name: 'agreed',
                    initialValue: false,
                    validator: (v) => v == true ? null : '请先勾选协议',
                    onSaved: (v) => savedAgreed = v,
                    builder: (field) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ZCheckbox(
                          value: field.value ?? false,
                          label: '同意差旅政策',
                          onChanged: field.didChange,
                        ),
                        if (field.errorText != null) Text(field.errorText!),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

        // 先修改并校验失败
        await tester.enterText(find.byType(TextField), '客户拜访');
        await tester.pump();
        expect(formCtrl.validate(), isFalse);
        await tester.pump();
        expect(find.text('请先勾选协议'), findsOneWidget);

        // 勾选后 save 成功
        await tester.tap(find.text('同意差旅政策'));
        await tester.pump();
        expect(formCtrl.validate(), isTrue);
        formCtrl.save();
        expect(savedReason, '客户拜访');
        expect(savedAgreed, isTrue);

        // reset 恢复初始值并清除错误
        formCtrl.setError('reason', '临时错误');
        await tester.pump();
        expect(find.text('临时错误'), findsOneWidget);

        formCtrl.reset();
        await tester.pump();
        expect(reasonCtrl.text, '默认事由');
        expect(find.text('临时错误'), findsNothing);
        expect(formCtrl.validate(), isFalse);
        await tester.pump();
        expect(find.text('请先勾选协议'), findsOneWidget);
      },
    );

    testWidgets(
      'ZFormScope propagates disabled, readOnly, layout, and valueAlignment with row-level override',
      (tester) async {
        final ctrl = TextEditingController(text: '内容');
        addTearDown(ctrl.dispose);

        await tester.pumpWidget(
          _wrap(
            ZForm(
              disabled: true,
              readOnly: true,
              layout: ZFormRowLayout.vertical,
              valueAlignment: ZFormRowValueAlignment.start,
              child: Column(
                children: [
                  ZFormRow(
                    label: '继承行',
                    controller: ctrl,
                  ),
                  const ZFormRow(
                    label: '覆盖行',
                    value: '¥100',
                    layout: ZFormRowLayout.horizontal,
                    valueAlignment: ZFormRowValueAlignment.end,
                  ),
                ],
              ),
            ),
          ),
        );

        final inheritedTf = tester.widget<TextField>(find.byType(TextField));
        expect(inheritedTf.enabled, isFalse);
        expect(inheritedTf.readOnly, isTrue);
        expect(inheritedTf.textAlign, TextAlign.start);

        final overrideValue = tester.widget<Text>(find.text('¥100'));
        expect(overrideValue.textAlign, TextAlign.end);

        // 验证 inherited label 在上方（dy 小于 TextField dy）
        final labelDy = tester.getTopLeft(find.text('继承行')).dy;
        final fieldDy = tester.getTopLeft(find.byType(TextField)).dy;
        expect(labelDy, lessThan(fieldDy));
      },
    );
  });
}
