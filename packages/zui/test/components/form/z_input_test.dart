import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zui/zui.dart';

void main() {
  Widget wrap(
    Widget child, {
    ZTokens? tokens,
    double textScale = 1.0,
    Locale locale = ZLocaleController.zhCN,
  }) {
    final t = tokens ?? ZTokens.fromPrimary(const Color(0xFF1EAD6F));
    return MaterialApp(
      theme: t.toMaterialTheme(),
      locale: locale,
      supportedLocales: ZLocaleController.supported,
      localizationsDelegates: ZLocalizations.localizationsDelegates,
      builder: (context, inner) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
        ),
        child: inner!,
      ),
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      ),
    );
  }

  testWidgets('ZInput supports variants, clear button without height jump',
      (tester) async {
    var value = '';
    var cleared = 0;

    await tester.pumpWidget(
      wrap(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ZInput(
              placeholder: '请输入手机号',
              clearable: true,
              onChanged: (v) => value = v,
              onClear: () => cleared++,
            ),
            const SizedBox(height: 12),
            const ZInput(
              variant: ZInputVariant.filled,
              placeholder: '填充样式',
              errorText: '格式不正确',
            ),
            const SizedBox(height: 12),
            const ZInput(
              variant: ZInputVariant.underline,
              initialValue: '禁用内容',
              disabled: true,
            ),
          ],
        ),
      ),
    );

    final beforeHeight = tester.getSize(find.byType(ZInput).first).height;
    expect(find.byKey(ZInput.clearButtonKey), findsNothing);

    await tester.enterText(find.byType(TextField).first, '13800138000');
    await tester.pump();
    final afterHeight = tester.getSize(find.byType(ZInput).first).height;
    expect(afterHeight, beforeHeight);
    expect(value, '13800138000');
    expect(find.byKey(ZInput.clearButtonKey), findsOneWidget);

    await tester.tap(find.byKey(ZInput.clearButtonKey));
    await tester.pump();
    expect(value, '');
    expect(cleared, 1);
    expect(find.text('格式不正确'), findsOneWidget);
  });

  testWidgets('ZTextArea tracks character count and highlights limit',
      (tester) async {
    final t = ZTokens.fromPrimary(
      const Color(0xFF5373DB),
      brightness: Brightness.dark,
    );
    await tester.pumpWidget(
      wrap(
        const ZTextArea(
          placeholder: '填写备注',
          maxLength: 5,
        ),
        tokens: t,
        textScale: 1.5,
      ),
    );

    expect(find.text('0/5'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '出差审批!');
    await tester.pump();
    expect(find.text('5/5'), findsOneWidget);
    final counter = tester.widget<Text>(find.text('5/5'));
    expect(counter.style?.color, t.danger);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'ZInput forwards autofillHints, keyboard options, and password toggle without height jump',
      (tester) async {
    var editingCompleted = 0;
    var tappedOutside = 0;
    var obscure = true;

    await tester.pumpWidget(
      wrap(
        StatefulBuilder(
          builder: (context, setState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ZInput(
                placeholder: '请输入密码',
                clearable: true,
                obscureText: obscure,
                showPasswordToggle: true,
                autofillHints: const [AutofillHints.password],
                textCapitalization: TextCapitalization.characters,
                autocorrect: false,
                enableSuggestions: false,
                onEditingComplete: () => editingCompleted++,
                onTapOutside: (_) => tappedOutside++,
              ),
              TextButton(
                onPressed: () => setState(() => obscure = !obscure),
                child: const Text('toggle-parent'),
              ),
            ],
          ),
        ),
      ),
    );

    final initialHeight = tester.getSize(find.byType(ZInput)).height;
    TextField textField = tester.widget<TextField>(find.byType(TextField));
    expect(textField.autofillHints, [AutofillHints.password]);
    expect(textField.textCapitalization, TextCapitalization.characters);
    expect(textField.autocorrect, isFalse);
    expect(textField.enableSuggestions, isFalse);
    expect(textField.obscureText, isTrue);
    expect(find.byKey(ZInput.passwordToggleKey), findsOneWidget);
    expect(find.bySemanticsLabel('显示密码'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'secret123');
    await tester.pump();
    expect(tester.getSize(find.byType(ZInput)).height, initialHeight);
    expect(find.byKey(ZInput.clearButtonKey), findsOneWidget);
    expect(find.byKey(ZInput.passwordToggleKey), findsOneWidget);

    await tester.tap(find.byKey(ZInput.passwordToggleKey));
    await tester.pump();
    textField = tester.widget<TextField>(find.byType(TextField));
    expect(textField.obscureText, isFalse);
    expect(tester.getSize(find.byType(ZInput)).height, initialHeight);
    expect(find.bySemanticsLabel('隐藏密码'), findsOneWidget);

    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(editingCompleted, 1);

    // Syncs internal _obscured when parent updates obscureText
    await tester.tap(find.text('toggle-parent'));
    await tester.pump();
    expect(tappedOutside, greaterThanOrEqualTo(1));
    textField = tester.widget<TextField>(find.byType(TextField));
    expect(textField.obscureText, isFalse);
    expect(find.byKey(ZInput.passwordToggleKey), findsNothing);

    await tester.tap(find.text('toggle-parent'));
    await tester.pump();
    textField = tester.widget<TextField>(find.byType(TextField));
    expect(textField.obscureText, isTrue);
    expect(find.byKey(ZInput.passwordToggleKey), findsOneWidget);
  });

  testWidgets(
      'ZTextArea forwards autofillHints, keyboard options, inputFormatters, and onSubmitted',
      (tester) async {
    String? submitted;
    var editingCompleted = 0;

    await tester.pumpWidget(
      wrap(
        ZTextArea(
          placeholder: '输入数字编码',
          autofillHints: const [AutofillHints.postalCode],
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          textCapitalization: TextCapitalization.sentences,
          autocorrect: false,
          enableSuggestions: false,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onEditingComplete: () => editingCompleted++,
          onSubmitted: (v) => submitted = v,
        ),
      ),
    );

    final textField = tester.widget<TextField>(find.byType(TextField));
    expect(textField.autofillHints, [AutofillHints.postalCode]);
    expect(textField.keyboardType, TextInputType.number);
    expect(textField.textInputAction, TextInputAction.done);
    expect(textField.textCapitalization, TextCapitalization.sentences);
    expect(textField.autocorrect, isFalse);
    expect(textField.enableSuggestions, isFalse);

    await tester.enterText(find.byType(TextField), 'abc123def45');
    await tester.pump();
    expect(find.text('12345'), findsOneWidget);

    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(editingCompleted, 1);
    expect(submitted, '12345');
  });

  testWidgets(
      'ZInputFormField and ZTextAreaFormField integrate with ZFormController',
      (tester) async {
    final formController = ZFormController();
    String? savedEmail;
    String? savedRemark;
    final emailController = TextEditingController(text: 'init@example.com');
    addTearDown(emailController.dispose);

    await tester.pumpWidget(
      wrap(
        ZForm(
          controller: formController,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ZInputFormField(
                name: 'email',
                controller: emailController,
                restorationId: 'email_field',
                autofillHints: const [AutofillHints.email],
                validator: (v) =>
                    (v == null || !v.contains('@')) ? '邮箱格式错误' : null,
                onSaved: (v) => savedEmail = v,
              ),
              const SizedBox(height: 12),
              ZTextAreaFormField(
                name: 'remark',
                initialValue: '初始备注',
                restorationId: 'remark_field',
                validator: (v) =>
                    (v == null || v.trim().length < 4) ? '备注至少 4 个字' : null,
                onSaved: (v) => savedRemark = v,
              ),
            ],
          ),
        ),
      ),
    );

    // Check restorationId forwarded to ZFormField
    final formFields = tester
        .widgetList<ZFormField<String>>(find.byType(ZFormField<String>))
        .toList();
    expect(formFields[0].restorationId, 'email_field');
    expect(formFields[1].restorationId, 'remark_field');

    // Enter invalid values and validate
    await tester.enterText(find.byType(TextField).at(0), 'invalid');
    await tester.enterText(find.byType(TextField).at(1), '短');
    await tester.pump();

    expect(formController.validate(scrollToFirstError: false), isFalse);
    await tester.pump();
    expect(find.text('邮箱格式错误'), findsOneWidget);
    expect(find.text('备注至少 4 个字'), findsOneWidget);

    // Fix values, validate, and save
    await tester.enterText(find.byType(TextField).at(0), 'user@example.com');
    await tester.enterText(find.byType(TextField).at(1), '这是一段有效备注');
    await tester.pump();

    expect(formController.validate(scrollToFirstError: false), isTrue);
    await tester.pump();
    expect(find.text('邮箱格式错误'), findsNothing);
    expect(find.text('备注至少 4 个字'), findsNothing);

    formController.save();
    expect(savedEmail, 'user@example.com');
    expect(savedRemark, '这是一段有效备注');

    // Server error via setError
    formController.setError('email', '邮箱已被注册');
    await tester.pump();
    expect(find.text('邮箱已被注册'), findsOneWidget);
    expect(formController.validate(scrollToFirstError: false), isFalse);

    // Reset restores initial values and clears errors without spurious loops
    formController.reset();
    await tester.pump();
    expect(emailController.text, 'init@example.com');
    expect(find.text('初始备注'), findsOneWidget);
    expect(find.text('邮箱已被注册'), findsNothing);
    expect(formController.validate(scrollToFirstError: false), isTrue);
  });

  testWidgets(
      'ZInputFormField and ZTextAreaFormField inherit ZForm disabled and readOnly',
      (tester) async {
    await tester.pumpWidget(
      wrap(
        const ZForm(
          disabled: true,
          readOnly: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ZInputFormField(
                name: 'disabled_input',
                initialValue: '只读且禁用',
                obscureText: true,
                showPasswordToggle: true,
              ),
              SizedBox(height: 12),
              ZTextAreaFormField(
                name: 'disabled_area',
                initialValue: '多行只读且禁用',
              ),
            ],
          ),
        ),
      ),
    );

    final fields =
        tester.widgetList<TextField>(find.byType(TextField)).toList();
    expect(fields[0].enabled, isFalse);
    expect(fields[0].readOnly, isTrue);
    expect(fields[1].enabled, isFalse);
    expect(fields[1].readOnly, isTrue);

    // Password toggle should be inert when disabled
    await tester.tap(find.byKey(ZInput.passwordToggleKey));
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField).first).obscureText,
      isTrue,
    );
  });
}
