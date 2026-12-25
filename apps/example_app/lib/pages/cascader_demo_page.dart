import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// CascaderSheet 级联选择器演示页（6 组示例：弹窗基础、预选回填、禁用与非叶子确认、懒加载重试、内嵌面板、报销表单组合）。
class CascaderDemoPage extends StatefulWidget {
  const CascaderDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  State<CascaderDemoPage> createState() => _CascaderDemoPageState();
}

class _CascaderDemoPageState extends State<CascaderDemoPage> {
  static const _orgTree = <ZCascaderOption<String>>[
    ZCascaderOption(
      value: 'east',
      label: '华东大区',
      children: [
        ZCascaderOption(
          value: 'hz',
          label: '杭州研发中心',
          children: [
            ZCascaderOption(value: 'mob', label: '移动端团队'),
            ZCascaderOption(value: 'srv', label: '服务端团队'),
            ZCascaderOption(value: 'qa', label: '质量保障组', disabled: true),
          ],
        ),
        ZCascaderOption(
          value: 'sh',
          label: '上海办事处',
          children: [
            ZCascaderOption(value: 'biz', label: '商旅拓展部'),
            ZCascaderOption(value: 'ops', label: '客户运营组'),
          ],
        ),
      ],
    ),
    ZCascaderOption(
      value: 'north',
      label: '华北大区',
      children: [
        ZCascaderOption(value: 'bj', label: '北京总部'),
      ],
    ),
    ZCascaderOption(
      value: 'south',
      label: '华南大区（冻结）',
      disabled: true,
    ),
  ];

  String _selectedLabel = '未选择';
  String _presetLabel = '华东大区 / 杭州研发中心 / 移动端团队';
  List<String> _presetValues = ['east', 'hz', 'mob'];
  String _anyLevelLabel = '点击选择任意层级';
  String _lazyLabel = '未选择';
  String _inlineLabel = '未选择';
  int _lazyAttempts = 0;

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final isZh = Localizations.localeOf(context).languageCode == 'zh';

    return DemoPageScaffold(
      title: isZh ? 'Cascader 级联选择' : 'Cascader',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '底部弹窗级联（数据外部注入）' : 'Sheet Cascader (Data-Driven)',
            description: isZh
                ? '复用 ZBottomSheet + ZTabs + ZListTile，不内置任何省市区 JSON'
                : 'Composes ZBottomSheet, ZTabs and ZListTile without bundled region JSON',
            child: ZFormGroup(
              children: [
                ZFormRow(
                  label: isZh ? '成本中心' : 'Cost Center',
                  value: _selectedLabel,
                  isLink: true,
                  showDivider: false,
                  onTap: () async {
                    final res = await ZCascaderSheet.show<String>(
                      context: context,
                      title: isZh ? '选择成本中心' : 'Select Cost Center',
                      options: _orgTree,
                    );
                    if (res != null && mounted) {
                      setState(() => _selectedLabel = res.labels.join(' / '));
                    }
                  },
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '预选回填与清空' : 'Initial Values & Reset',
            description: isZh
                ? '打开弹窗时自动定位到已选路径并高亮各级选项'
                : 'Pre-populates and highlights existing path on open',
            child: ZFormGroup(
              children: [
                ZFormRow(
                  label: isZh ? '所属团队' : 'Team',
                  value: _presetLabel,
                  isLink: true,
                  onTap: () async {
                    final res = await ZCascaderSheet.show<String>(
                      context: context,
                      title: isZh ? '修改所属团队' : 'Edit Team',
                      initialValues: _presetValues,
                      options: _orgTree,
                    );
                    if (res != null && mounted) {
                      setState(() {
                        _presetValues = res.values;
                        _presetLabel = res.labels.join(' / ');
                      });
                    }
                  },
                ),
                ZFormRow(
                  label: isZh ? '快捷操作' : 'Action',
                  showDivider: false,
                  trailing: ZBaseButton(
                    label: isZh ? '清空已选' : 'Clear',
                    size: ZBaseButtonSize.sm,
                    type: ZBaseButtonType.secondary,
                    onPressed: () => setState(() {
                      _presetValues = [];
                      _presetLabel = isZh ? '未选择' : 'None';
                    }),
                  ),
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '禁用节点与任意层级确认' : 'Disabled & Any-Level Confirm',
            description: isZh
                ? 'confirmOnLeaf: false 时弹窗底部提供确认按钮，可停留在任意层级'
                : 'Allows confirming at parent nodes when confirmOnLeaf is false',
            child: ZFormGroup(
              children: [
                ZFormRow(
                  label: isZh ? '审批范围' : 'Scope',
                  value: _anyLevelLabel,
                  isLink: true,
                  showDivider: false,
                  onTap: () async {
                    final res = await ZCascaderSheet.show<String>(
                      context: context,
                      title: isZh ? '选择任意层级' : 'Pick Any Level',
                      confirmOnLeaf: false,
                      options: _orgTree,
                    );
                    if (res != null && mounted) {
                      setState(() => _anyLevelLabel = res.labels.join(' / '));
                    }
                  },
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '异步懒加载与失败重试' : 'Async Lazy Loading & Retry',
            description: isZh
                ? '首次请求模拟失败并展示重试按钮，点击重试后正常加载下级节点'
                : 'Simulates a transient failure on first request with retry button',
            child: ZFormGroup(
              children: [
                ZFormRow(
                  label: isZh ? '动态科目' : 'Dynamic Account',
                  value: _lazyLabel,
                  isLink: true,
                  showDivider: false,
                  onTap: () async {
                    _lazyAttempts = 0;
                    final res = await ZCascaderSheet.show<String>(
                      context: context,
                      title: isZh ? '懒加载费用科目' : 'Lazy Load Accounts',
                      options: const [
                        ZCascaderOption(
                          value: 'travel',
                          label: '差旅交通费',
                          isLeaf: false,
                        ),
                        ZCascaderOption(
                          value: 'hotel',
                          label: '住宿餐饮费',
                          isLeaf: false,
                        ),
                      ],
                      loadChildren: (path) async {
                        await Future<void>.delayed(
                          const Duration(milliseconds: 300),
                        );
                        _lazyAttempts++;
                        if (_lazyAttempts == 1) {
                          throw Exception('mock network error');
                        }
                        if (path.first.value == 'travel') {
                          return const [
                            ZCascaderOption(value: 'flight', label: '国内机票'),
                            ZCascaderOption(value: 'train', label: '高铁二等座'),
                          ];
                        }
                        return const [
                          ZCascaderOption(value: 'room', label: '商务酒店住宿'),
                          ZCascaderOption(value: 'meal', label: '出差餐补'),
                        ];
                      },
                    );
                    if (res != null && mounted) {
                      setState(() => _lazyLabel = res.labels.join(' / '));
                    }
                  },
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '内嵌级联面板（ZCascader）' : 'Inline Cascader',
            description: isZh
                ? '不弹窗直接嵌入筛选面板或设置页面使用'
                : 'Embed ZCascader directly inside a card or drawer',
            child: ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(ZRadius.lg)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ZCascader<String>(
                    options: _orgTree,
                    height: 200,
                    placeholder: isZh ? '选择部门' : 'Select Dept',
                    onComplete: (res) => setState(
                      () => _inlineLabel = res.labels.join(' / '),
                    ),
                  ),
                  ColoredBox(
                    color: t.surface,
                    child: Padding(
                      padding: const EdgeInsets.all(ZSpacing.s3),
                      child: Text(
                        isZh ? '已选结果：$_inlineLabel' : 'Selected: $_inlineLabel',
                        textHeightBehavior:
                            ZTextStyles.defaultTextHeightBehavior,
                        style: ZTextStyles.caption.copyWith(
                          color: t.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '商旅报销归属表单组合' : 'Expense Attribution Summary',
            description: isZh
                ? '集中展示已选的成本中心、团队、范围与费用科目'
                : 'Summary of selected cascading fields',
            child: ZFormGroup(
              children: [
                ZFormRow(
                  label: isZh ? '成本中心' : 'Cost Center',
                  value: _selectedLabel,
                ),
                ZFormRow(
                  label: isZh ? '费用科目' : 'Account',
                  value: _lazyLabel,
                  showDivider: false,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
