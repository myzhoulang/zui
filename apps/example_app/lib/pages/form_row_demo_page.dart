import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// FormRow 表单行独立演示页。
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
  final TextEditingController _reasonCtrl =
      TextEditingController(text: '杭州客户季度复盘');
  final TextEditingController _noteCtrl = TextEditingController();
  bool _showValidationError = true;
  bool _isSyncing = true;
  String _selectedCity = '杭州东 → 北京南';

  @override
  void dispose() {
    _reasonCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Widget _card(BuildContext context, List<Widget> children) {
    final t = context.zTokens;
    return ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(ZRadius.lg)),
      child: DecoratedBox(
        decoration: BoxDecoration(color: t.surface),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: children,
        ),
      ),
    );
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
            child: _card(context, [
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
            ]),
          ),
          DemoSection(
            title: isZh ? '内联输入与清除' : 'Inline Input & Clearable',
            child: _card(context, [
              ZFormRow(
                label: '出差事由',
                controller: _reasonCtrl,
                placeholder: '请输入出差事由',
                required: true,
                clearable: true,
                onChanged: (_) => setState(() {}),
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
            ]),
          ),
          Padding(
            padding: const EdgeInsets.only(top: ZSpacing.s2),
            child: Text(
              '当前事由字符数：${_reasonCtrl.text.length}',
              textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
              style: ZTextStyles.caption.copyWith(color: t.textTertiary),
            ),
          ),
          DemoSection(
            title: isZh ? '状态机（加载、禁用、报错）' : 'States (Loading, Disabled, Error)',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _card(context, [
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
                ]),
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
            title: isZh ? '竖向布局（长文案）' : 'Vertical Layout',
            child: _card(context, [
              ZFormRow(
                label: '超标原因与备注说明',
                layout: ZFormRowLayout.vertical,
                controller: _noteCtrl,
                placeholder: '若当前行程超出差标上限，请填写具体原因',
                maxLines: 3,
                clearable: true,
                showDivider: false,
                onChanged: (_) {},
              ),
            ]),
          ),
        ],
      ),
    );
  }
}
