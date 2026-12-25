import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../l10n/z_showcase_strings.dart';
import '../widgets/z_showcase_section.dart';

/// Shared showcase for `ZInput` and `ZTextArea`.
class ZInputShowcase extends StatefulWidget {
  const ZInputShowcase({super.key});

  @override
  State<ZInputShowcase> createState() => _ZInputShowcaseState();
}

class _ZInputShowcaseState extends State<ZInputShowcase> {
  String _phone = '';

  @override
  Widget build(BuildContext context) {
    final s = ZShowcaseStrings.of(context);
    final t = context.zTokens;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ZShowcaseSection(
          title: s.pick('独立输入框（三种形态）', 'Standalone Input Variants'),
          description: s.pick(
            '从 ZFormRow 解耦，清除按钮显隐无高度抖动',
            'Decoupled from ZFormRow with stable height on clear toggle',
          ),
          child: ZShowcaseCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ZInput(
                  placeholder: s.pick('请输入手机号', 'Enter phone number'),
                  prefix: Icon(
                    Icons.phone_iphone_rounded,
                    size: 18,
                    color: t.textTertiary,
                  ),
                  clearable: true,
                  keyboardType: TextInputType.phone,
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
                  errorText: _phone.isNotEmpty && _phone.length < 4
                      ? s.pick('至少输入 4 位字符', 'Enter at least 4 characters')
                      : null,
                ),
                const SizedBox(height: ZSpacing.s3),
                ZInput(
                  initialValue: s.pick('只读/禁用态示例', 'Disabled sample'),
                  disabled: true,
                ),
              ],
            ),
          ),
        ),
        ZShowcaseSection(
          title: s.pick('多行文本域与字数统计', 'TextArea & Word Limit'),
          child: ZShowcaseCard(
            child: ZTextArea(
              placeholder: s.pick(
                '请输入出差事由或审批备注...',
                'Enter trip reason or approval notes...',
              ),
              maxLength: 100,
            ),
          ),
        ),
      ],
    );
  }
}
