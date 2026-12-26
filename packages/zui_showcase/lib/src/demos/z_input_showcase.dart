import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../l10n/z_showcase_strings.dart';
import '../widgets/z_showcase_section.dart';

/// Shared showcase for `ZInput` and `ZTextArea`.
class ZInputShowcase extends StatefulWidget {
  const ZInputShowcase({super.key});

  static const Key phoneInputKey = Key('z_input_showcase_phone');

  @override
  State<ZInputShowcase> createState() => _ZInputShowcaseState();
}

class _ZInputShowcaseState extends State<ZInputShowcase> {
  String _phone = '';
  bool _obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    final s = ZShowcaseStrings.of(context);
    final t = context.zTokens;

    final phoneError = _phone.isNotEmpty && _phone.length < 4
        ? s.pick('至少输入 4 位字符', 'Enter at least 4 characters')
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ZShowcaseSection(
          title: s.pick('独立输入框（三种形态）', 'Standalone Input Variants'),
          description: s.pick(
            '支持描边、填充与下划线三种形态，清除按钮显隐无高度抖动',
            'Outlined, filled, and underline styles with stable height on clear',
          ),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ZInput(
                  key: ZInputShowcase.phoneInputKey,
                  placeholder: s.pick('请输入手机号', 'Enter phone number'),
                  prefix: Icon(
                    Icons.phone_iphone_rounded,
                    size: 18,
                    color: t.textTertiary,
                  ),
                  clearable: true,
                  keyboardType: TextInputType.phone,
                  errorText: phoneError,
                  onChanged: (v) => setState(() => _phone = v),
                ),
                const SizedBox(height: ZSpacing.s3),
                ZInput(
                  variant: ZInputVariant.filled,
                  placeholder: s.pick('填充形态输入框', 'Filled variant'),
                ),
                const SizedBox(height: ZSpacing.s3),
                ZInput(
                  variant: ZInputVariant.underline,
                  placeholder: s.pick('下划线形态输入框', 'Underline variant'),
                ),
                const SizedBox(height: ZSpacing.s3),
                ZInput(
                  placeholder: s.pick('请输入密码', 'Enter password'),
                  obscureText: _obscurePassword,
                  suffix: IconButton(
                    visualDensity: VisualDensity.compact,
                    iconSize: 18,
                    tooltip: _obscurePassword
                        ? s.pick('显示密码', 'Show password')
                        : s.pick('隐藏密码', 'Hide password'),
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: t.textTertiary,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
                const SizedBox(height: ZSpacing.s3),
                ZInput(
                  initialValue: s.pick('只读态示例（可选中复制）', 'Read-only sample'),
                  readOnly: true,
                ),
                const SizedBox(height: ZSpacing.s3),
                ZInput(
                  initialValue: s.pick('禁用态示例', 'Disabled sample'),
                  disabled: true,
                ),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('多行文本域与字数统计', 'TextArea & Word Limit'),
          child: ZShowcaseCard(
            padding: const EdgeInsets.all(ZSpacing.s4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ZTextArea(
                  placeholder: s.pick(
                    '请输入出差事由或审批备注...',
                    'Enter trip reason or approval notes...',
                  ),
                  maxLength: 100,
                ),
                const SizedBox(height: ZSpacing.s3),
                ZTextArea(
                  variant: ZInputVariant.filled,
                  placeholder: s.pick('填充形态备注框', 'Filled text area'),
                  minLines: 2,
                  maxLength: 60,
                ),
                const SizedBox(height: ZSpacing.s3),
                ZTextArea(
                  initialValue: s.pick('理由不足', 'Too short'),
                  minLines: 2,
                  maxLength: 50,
                  errorText: s.pick(
                    '请补充完整的超标说明',
                    'Please provide a complete justification',
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
