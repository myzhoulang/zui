import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// ZForm 统一表单容器演示页（涵盖分组、统一校验、服务端错误、作用域状态与重置）。
class FormDemoPage extends StatefulWidget {
  const FormDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  State<FormDemoPage> createState() => _FormDemoPageState();
}

class _FormDemoPageState extends State<FormDemoPage> {
  final ZFormController _formCtrl = ZFormController();
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _budgetCtrl = TextEditingController();
  final TextEditingController _noteCtrl = TextEditingController();

  String _city = '';
  bool _formDisabled = false;
  bool _formReadOnly = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _budgetCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickCity() async {
    final next = await ZBottomSheet.showActions<String>(
      context: context,
      title: '选择出发城市',
      actions: const [
        ZBottomSheetAction<String>(label: '杭州', value: '杭州'),
        ZBottomSheetAction<String>(label: '上海', value: '上海'),
        ZBottomSheetAction<String>(label: '北京', value: '北京'),
      ],
    );
    if (next != null && mounted) {
      setState(() => _city = next);
    }
  }

  Future<void> _submit() async {
    final valid = await _formCtrl.validateAndScroll();
    if (!mounted) return;
    if (!valid) {
      showZToast(context, '请修正高亮的表单项');
      return;
    }
    _formCtrl.save();
    showZToast(context, '校验通过：${_nameCtrl.text.trim()} · $_city');
  }

  void _mockServerError() {
    _formCtrl.setErrors({
      'phone': '该手机号暂未绑定企业因公账户',
      'budget': '当前部门剩余预算不足',
    });
    unawaited(_formCtrl.validateAndScroll());
  }

  void _reset() {
    _formCtrl.reset();
    setState(() => _city = '');
    showZToast(context, '已重置表单');
  }

  @override
  Widget build(BuildContext context) {
    final isZh = Localizations.localeOf(context).languageCode == 'zh';

    return DemoPageScaffold(
      title: isZh ? 'Form 表单' : 'Form',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '统一校验与分组表单' : 'Unified Validation & Groups',
            description: isZh
                ? '使用 ZForm + ZFormGroup + ZFormController 管理多分组校验、服务端错误、作用域透传与重置'
                : 'Coordinate multi-group validation, server errors, scope state, and reset',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: ZSpacing.s2,
                  children: [
                    ZFilterChip(
                      label: isZh ? '整表禁用' : 'Disabled',
                      selected: _formDisabled,
                      onTap: () =>
                          setState(() => _formDisabled = !_formDisabled),
                    ),
                    ZFilterChip(
                      label: isZh ? '整表只读' : 'Read Only',
                      selected: _formReadOnly,
                      onTap: () =>
                          setState(() => _formReadOnly = !_formReadOnly),
                    ),
                  ],
                ),
                const SizedBox(height: ZSpacing.s3),
                ZForm(
                  controller: _formCtrl,
                  disabled: _formDisabled,
                  readOnly: _formReadOnly,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ZFormGroup(
                        title: isZh ? '基础信息' : 'Basic Info',
                        footer: isZh
                            ? '提交失败时会自动滚动定位到首个错误字段'
                            : 'Automatically scrolls to the first invalid field',
                        bordered: true,
                        children: [
                          ZFormRow(
                            name: 'name',
                            label: '申请人',
                            required: true,
                            clearable: true,
                            controller: _nameCtrl,
                            placeholder: '请输入真实姓名',
                            validator: (v) =>
                                (v == null || v.trim().isEmpty)
                                    ? '请输入申请人姓名'
                                    : null,
                          ),
                          ZFormRow(
                            name: 'phone',
                            label: '手机号',
                            required: true,
                            clearable: true,
                            controller: _phoneCtrl,
                            placeholder: '请输入 11 位手机号',
                            keyboardType: TextInputType.phone,
                            maxLength: 11,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            validator: (v) =>
                                (v == null || v.trim().length != 11)
                                    ? '请输入 11 位有效手机号码'
                                    : null,
                          ),
                          ZFormRow(
                            name: 'city',
                            label: '出发城市',
                            value: _city,
                            placeholder: '请选择出发城市',
                            required: true,
                            isLink: true,
                            showDivider: false,
                            validator: (v) =>
                                (v == null || v.isEmpty) ? '请选择出发城市' : null,
                            onTap: () => unawaited(_pickCity()),
                          ),
                        ],
                      ),
                      const SizedBox(height: ZSpacing.s3),
                      ZFormGroup(
                        title: isZh ? '预算与说明' : 'Budget & Notes',
                        children: [
                          ZFormRow(
                            name: 'budget',
                            label: '预算金额',
                            controller: _budgetCtrl,
                            placeholder: '请输入整数金额',
                            keyboardType: TextInputType.number,
                            maxLength: 6,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            trailing: const Text('元'),
                          ),
                          ZFormRow(
                            name: 'note',
                            label: '出差说明',
                            layout: ZFormRowLayout.vertical,
                            controller: _noteCtrl,
                            placeholder: '请简述出行目的',
                            maxLines: 3,
                            maxLength: 60,
                            showWordLimit: true,
                            clearable: true,
                            showDivider: false,
                          ),
                        ],
                      ),
                      const SizedBox(height: ZSpacing.s3),
                      ZFormField<bool>(
                        name: 'agreed',
                        initialValue: false,
                        validator: (v) => v == true ? null : '请先勾选同意企业差旅政策',
                        builder: (field) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ZCheckbox(
                              value: field.value ?? false,
                              disabled: field.isDisabled,
                              label: '同意企业差旅政策与费用核销规则',
                              onChanged: field.didChange,
                            ),
                            if (field.errorText != null)
                              Padding(
                                padding:
                                    const EdgeInsets.only(left: ZSpacing.s2),
                                child: Text(
                                  field.errorText!,
                                  textHeightBehavior:
                                      ZTextStyles.defaultTextHeightBehavior,
                                  style: ZTextStyles.caption.copyWith(
                                    color: context.zTokens.danger,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: ZSpacing.s4),
                ZBaseButton(
                  label: isZh ? '提交校验' : 'Validate & Submit',
                  type: ZBaseButtonType.primary,
                  block: true,
                  shape: ZBaseButtonShape.round,
                  onPressed: () => unawaited(_submit()),
                ),
                const SizedBox(height: ZSpacing.s2),
                Row(
                  children: [
                    Expanded(
                      child: ZBaseButton(
                        label: isZh ? '模拟服务端报错' : 'Server Error',
                        type: ZBaseButtonType.secondary,
                        block: true,
                        shape: ZBaseButtonShape.round,
                        onPressed: _mockServerError,
                      ),
                    ),
                    const SizedBox(width: ZSpacing.s2),
                    Expanded(
                      child: ZBaseButton(
                        label: isZh ? '重置表单' : 'Reset',
                        type: ZBaseButtonType.defaultType,
                        block: true,
                        shape: ZBaseButtonShape.round,
                        onPressed: _reset,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
