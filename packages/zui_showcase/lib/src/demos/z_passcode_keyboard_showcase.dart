import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../l10n/z_showcase_strings.dart';
import '../widgets/z_showcase_section.dart';

/// Shared stateful showcase for `ZPasscodeInput` and `ZNumberKeyboard`.
class ZPasscodeKeyboardShowcase extends StatefulWidget {
  const ZPasscodeKeyboardShowcase({
    super.key,
    this.showPasscode = true,
    this.showKeyboard = true,
  });

  final bool showPasscode;
  final bool showKeyboard;

  @override
  State<ZPasscodeKeyboardShowcase> createState() =>
      _ZPasscodeKeyboardShowcaseState();
}

class _ZPasscodeKeyboardShowcaseState extends State<ZPasscodeKeyboardShowcase> {
  final TextEditingController _pinCtrl = TextEditingController();
  final TextEditingController _amountCtrl = TextEditingController(text: '538');
  final TextEditingController _otpCtrl = TextEditingController();
  final ZFormController _otpFormCtrl = ZFormController();

  bool _randomOrder = true;
  bool _separated = true;
  bool _obscurePin = true;

  @override
  void dispose() {
    _pinCtrl.dispose();
    _amountCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  Future<void> _openPayPinSheet() async {
    await ZNumberKeyboard.show(
      context: context,
      controller: _pinCtrl,
      maxLength: 6,
      randomOrder: _randomOrder,
      leading: const Icon(Icons.shield_outlined),
      headerBuilder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(
          ZSpacing.s4,
          ZSpacing.s4,
          ZSpacing.s4,
          ZSpacing.s3,
        ),
        child: ZPasscodeInput(
          length: 6,
          controller: _pinCtrl,
          obscureText: _obscurePin,
          separated: _separated,
          useSystemKeyboard: false,
          semanticLabel: '支付密码',
          helperText: '纯 Flutter 自绘安全键盘，不呼出系统输入法',
          onCompleted: (pin) {
            Navigator.of(ctx).maybePop();
            showZToast(context, '已输入 ${pin.length} 位支付密码');
          },
        ),
      ),
    );
  }

  Future<void> _openAmountSheet() async {
    await ZNumberKeyboard.show(
      context: context,
      layout: ZNumberKeyboardLayout.actionSidebar,
      title: '输入报销金额',
      extraKey: '.',
      confirmText: '确认',
      controller: _amountCtrl,
      maxLength: 8,
      headerBuilder: (_) => Padding(
        padding: const EdgeInsets.all(ZSpacing.s4),
        child: ValueListenableBuilder<TextEditingValue>(
          valueListenable: _amountCtrl,
          builder: (context, value, _) => Row(
            children: [
              Text(
                '金额',
                textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                style: ZTextStyles.body
                    .copyWith(color: context.zTokens.textSecondary),
              ),
              const SizedBox(width: ZSpacing.s3),
              Expanded(
                child: Text(
                  value.text.isEmpty ? '0.00' : '¥${value.text}',
                  textAlign: TextAlign.end,
                  textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                  style: ZTextStyles.pageTitle
                      .copyWith(color: context.zTokens.textPrimary),
                ),
              ),
            ],
          ),
        ),
      ),
      onConfirm: () {
        Navigator.of(context).maybePop();
        showZToast(context, '确认金额：¥${_amountCtrl.text}');
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = ZShowcaseStrings.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.showPasscode) ...[
          ZShowcaseSection(
            title: s.pick('支付密码（自绘安全键盘）', 'Payment PIN (Custom Keyboard)'),
            description: s.pick(
              '搭配 ZNumberKeyboard，绝不呼出系统软键盘，且无障碍读屏绝不暴露明文密码',
              'Pairs with ZNumberKeyboard without triggering the OS keyboard',
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: ZSpacing.s2,
                  runSpacing: ZSpacing.s2,
                  children: [
                    ZFilterChip(
                      label: s.pick('乱序键盘', 'Shuffle'),
                      selected: _randomOrder,
                      onTap: () => setState(() => _randomOrder = !_randomOrder),
                    ),
                    ZFilterChip(
                      label: s.pick('独立分格', 'Separated'),
                      selected: _separated,
                      onTap: () => setState(() => _separated = !_separated),
                    ),
                    ZFilterChip(
                      label: s.pick('密文圆点', 'Obscure'),
                      selected: _obscurePin,
                      onTap: () => setState(() => _obscurePin = !_obscurePin),
                    ),
                  ],
                ),
                const SizedBox(height: ZSpacing.s3),
                ZPasscodeInput(
                  length: 6,
                  controller: _pinCtrl,
                  obscureText: _obscurePin,
                  separated: _separated,
                  useSystemKeyboard: false,
                  semanticLabel: '支付密码',
                  helperText: '点击输入框弹出安全数字键盘',
                  onTap: () => unawaited(_openPayPinSheet()),
                ),
                const SizedBox(height: ZSpacing.s3),
                ZBaseButton(
                  label: s.pick('弹出安全键盘输入密码', 'Open Secure Keyboard'),
                  type: ZBaseButtonType.primary,
                  shape: ZBaseButtonShape.round,
                  block: true,
                  onPressed: () => unawaited(_openPayPinSheet()),
                ),
              ],
            ),
          ),
          ZShowcaseSection(
            title: s.pick('短信验证码（接入 ZForm 校验）', 'SMS OTP (With ZForm)'),
            description: s.pick(
              '使用系统数字键盘与 AutofillHints.oneTimeCode，支持统一校验与重置',
              'Uses system numeric keyboard with one-time-code autofill and ZForm validation',
            ),
            child: ZForm(
              controller: _otpFormCtrl,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ZPasscodeInput(
                    name: 'otp',
                    length: 4,
                    controller: _otpCtrl,
                    obscureText: false,
                    useSystemKeyboard: true,
                    helperText: '请输入 4 位短信验证码',
                    validator: (v) =>
                        (v == null || v.length < 4) ? '请输入完整 4 位验证码' : null,
                    onCompleted: (code) => showZToast(context, '验证码：$code'),
                  ),
                  const SizedBox(height: ZSpacing.s3),
                  Row(
                    children: [
                      Expanded(
                        child: ZBaseButton(
                          label: s.pick('校验验证码', 'Validate'),
                          type: ZBaseButtonType.primary,
                          shape: ZBaseButtonShape.round,
                          block: true,
                          onPressed: () {
                            if (_otpFormCtrl.validate()) {
                              showZToast(context, '验证码校验通过：${_otpCtrl.text}');
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: ZSpacing.s2),
                      Expanded(
                        child: ZBaseButton(
                          label: s.pick('重置', 'Reset'),
                          type: ZBaseButtonType.defaultType,
                          shape: ZBaseButtonShape.round,
                          block: true,
                          onPressed: _otpFormCtrl.reset,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
        if (widget.showKeyboard)
          ZShowcaseSection(
            title: s.pick('侧边确认布局（金额输入）', 'Action Sidebar Layout'),
            description: s.pick(
              '开启 extraKey: "." 与确认侧边栏，适用于报销金额/车费输入',
              'Uses extra decimal key and right-hand confirm sidebar',
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ZFormGroup(
                  bordered: true,
                  children: [
                    ZFormRow(
                      label: s.pick('报销金额', 'Amount'),
                      value: _amountCtrl.text.isEmpty
                          ? '0.00'
                          : '¥${_amountCtrl.text}',
                      isLink: true,
                      showDivider: false,
                      onTap: () => unawaited(_openAmountSheet()),
                    ),
                  ],
                ),
                if (!widget.showPasscode) ...[
                  const SizedBox(height: ZSpacing.s4),
                  ZNumberKeyboard(
                    layout: ZNumberKeyboardLayout.actionSidebar,
                    title: s.pick('金额输入键盘', 'Amount Keyboard'),
                    extraKey: '.',
                    confirmText: s.pick('确认', 'Confirm'),
                    controller: _amountCtrl,
                    maxLength: 8,
                    onConfirm: () =>
                        showZToast(context, '确认金额：¥${_amountCtrl.text}'),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}
