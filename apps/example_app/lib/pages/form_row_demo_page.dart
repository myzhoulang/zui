import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// FormRow 表单行独立演示页（覆盖展示选择、内联输入、状态机、竖向布局、对齐、限制及完整校验）。
class FormRowDemoPage extends StatefulWidget {
  const FormRowDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  State<FormRowDemoPage> createState() => _FormRowDemoPageState();
}

class _FormRowDemoPageState extends State<FormRowDemoPage> {
  final ZFormController _formCtrl = ZFormController();
  final TextEditingController _reasonCtrl =
      TextEditingController(text: '杭州客户季度复盘');
  final TextEditingController _noteCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _budgetCtrl = TextEditingController();
  final TextEditingController _applicantCtrl = TextEditingController();

  bool _showValidationError = true;
  bool _isSyncing = true;
  String _selectedCity = '杭州东 → 北京南';

  @override
  void dispose() {
    _reasonCtrl.dispose();
    _noteCtrl.dispose();
    _phoneCtrl.dispose();
    _budgetCtrl.dispose();
    _applicantCtrl.dispose();
    super.dispose();
  }

  void _validateFullForm() {
    final valid = _formCtrl.validate();
    if (valid) {
      showZToast(
        context,
        '表单校验通过：${_applicantCtrl.text.trim()}（${_phoneCtrl.text.trim()}）',
      );
    } else {
      showZToast(context, '请修正高亮的必填项');
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final isZh = Localizations.localeOf(context).languageCode == 'zh';

    return DemoPageScaffold(
      title: isZh ? 'FormRow 表单行' : 'FormRow',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '基础展示与选择行' : 'Display & Picker Rows',
            description: isZh
                ? '结合图标、必填星号、点击箭头与自定义右侧标签插槽'
                : 'Combine icons, required markers, link arrows, and custom slots',
            child: ZFormGroup(
              children: [
                ZFormRow(
                  label: '出行路线',
                  value: _selectedCity,
                  required: true,
                  isLink: true,
                  leading: const Icon(Icons.train_outlined),
                  onTap: () async {
                    final next = await ZBottomSheet.showActions<String>(
                      context: context,
                      title: '选择常用路线',
                      actions: const [
                        ZBottomSheetAction<String>(
                          label: '杭州东 → 北京南',
                          value: '杭州东 → 北京南',
                        ),
                        ZBottomSheetAction<String>(
                          label: '上海虹桥 → 深圳北',
                          value: '上海虹桥 → 深圳北',
                        ),
                      ],
                    );
                    if (next != null && mounted) {
                      setState(() => _selectedCity = next);
                    }
                  },
                ),
                const ZFormRow(
                  label: '乘车人',
                  value: '张三',
                  helperText: '支持绑定企业因公账号',
                ),
                const ZFormRow(
                  label: '差标状态',
                  showDivider: false,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: ZTag(
                      label: '符合差标',
                      color: ZTagColor.success,
                      icon: Icon(Icons.verified_outlined),
                    ),
                  ),
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '内联输入与清除' : 'Inline Input & Clearable',
            description: isZh
                ? '支持一键清除、密码密文与只读编号展示'
                : 'Inline text entry with clear button, obscureText, and readOnly',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ZFormGroup(
                  children: [
                    ZFormRow(
                      label: '出差事由',
                      controller: _reasonCtrl,
                      placeholder: '请输入出差事由',
                      required: true,
                      clearable: true,
                      maxLength: 30,
                      showWordLimit: true,
                      onChanged: (_) {},
                    ),
                    const ZFormRow(
                      label: '审批口令',
                      placeholder: '请输入口令',
                      obscureText: true,
                      initialValue: '123456',
                    ),
                    const ZFormRow(
                      label: '订单编号',
                      initialValue: 'TR202612230088',
                      readOnly: true,
                      showDivider: false,
                    ),
                  ],
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '状态机（加载、禁用、报错）' : 'States (Loading, Disabled, Error)',
            description: isZh
                ? '使用下方芯片实时切换 loading 与 error 状态'
                : 'Toggle loading and validation errors interactively',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ZFormGroup(
                  children: [
                    ZFormRow(
                      label: '成本中心',
                      value: _isSyncing ? '同步中' : '研发中心',
                      loading: _isSyncing,
                    ),
                    const ZFormRow(
                      label: '审批人',
                      value: '直属主管（不可修改）',
                      disabled: true,
                    ),
                    ZFormRow(
                      label: '报销抬头',
                      value: _showValidationError ? '' : '示例科技有限公司',
                      placeholder: '请选择抬头',
                      required: true,
                      isLink: true,
                      errorText: _showValidationError ? '报销抬头不能为空' : null,
                      showDivider: false,
                      onTap: () => setState(
                        () => _showValidationError = !_showValidationError,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: ZSpacing.s3),
                Wrap(
                  spacing: ZSpacing.s2,
                  children: [
                    ZFilterChip(
                      label: isZh ? '切换加载态' : 'Toggle Loading',
                      selected: _isSyncing,
                      onTap: () => setState(() => _isSyncing = !_isSyncing),
                    ),
                    ZFilterChip(
                      label: isZh ? '切换校验报错' : 'Toggle Error',
                      selected: _showValidationError,
                      onTap: () => setState(
                        () => _showValidationError = !_showValidationError,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '内容对齐方式对比' : 'Value Alignment',
            description: isZh
                ? '左对齐适合长表单输入，右对齐适合订单详情键值核对'
                : 'Compare start vs end valueAlignment',
            child: const ZFormGroup(
              children: [
                ZFormRow(
                  label: '左对齐（start）',
                  value: '杭州萧山国际机场 T4 航站楼',
                  valueAlignment: ZFormRowValueAlignment.start,
                ),
                ZFormRow(
                  label: '右对齐（end）',
                  value: '¥1,280.00',
                  valueAlignment: ZFormRowValueAlignment.end,
                  showDivider: false,
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '输入限制与数字键盘' : 'Input Limits & Keyboard',
            description: isZh
                ? '配置 maxLength 限制字符数与 keyboardType 呼出数字键盘'
                : 'Restrict length and switch keyboard type for numeric fields',
            child: ZFormGroup(
              children: [
                ZFormRow(
                  label: '预算金额',
                  controller: _budgetCtrl,
                  placeholder: '请输入整数金额',
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  trailing: Text(
                    '元',
                    textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                    style: ZTextStyles.body.copyWith(color: t.textSecondary),
                  ),
                  onChanged: (_) {},
                ),
                const ZFormRow(
                  label: '企业税号',
                  initialValue: '91330100MA2XXXXXX8',
                  readOnly: true,
                  showDivider: false,
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '完整表单提交校验' : 'Form Submission Validation',
            description: isZh
                ? '点击“提交校验”一次性验证姓名非空与 11 位手机号格式'
                : 'Run multi-field validation with inline error feedback',
            child: ZForm(
              controller: _formCtrl,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ZFormGroup(
                    children: [
                      ZFormRow(
                        name: 'applicant',
                        label: '申请人',
                        required: true,
                        controller: _applicantCtrl,
                        placeholder: '请输入真实姓名',
                        clearable: true,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? '请输入申请人姓名'
                            : null,
                      ),
                      ZFormRow(
                        name: 'phone',
                        label: '手机号',
                        required: true,
                        controller: _phoneCtrl,
                        placeholder: '请输入 11 位手机号',
                        keyboardType: TextInputType.phone,
                        maxLength: 11,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        clearable: true,
                        showDivider: false,
                        validator: (v) => (v == null || v.trim().length != 11)
                            ? '请输入 11 位手机号码'
                            : null,
                      ),
                    ],
                  ),
                  const SizedBox(height: ZSpacing.s3),
                  ZBaseButton(
                    label: '提交校验',
                    type: ZBaseButtonType.primary,
                    block: true,
                    shape: ZBaseButtonShape.round,
                    onPressed: _validateFullForm,
                  ),
                ],
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '竖向布局（长文案）' : 'Vertical Layout',
            description: isZh
                ? '标签置于上方，留出整行宽度给多行说明输入'
                : 'Stack label above multi-line note inputs',
            child: ZFormGroup(
              children: [
                ZFormRow(
                  label: '超标原因与备注说明',
                  layout: ZFormRowLayout.vertical,
                  controller: _noteCtrl,
                  placeholder: '若当前行程超出差标上限，请填写具体原因',
                  maxLines: 3,
                  maxLength: 100,
                  showWordLimit: true,
                  clearable: true,
                  showDivider: false,
                  onChanged: (_) {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
