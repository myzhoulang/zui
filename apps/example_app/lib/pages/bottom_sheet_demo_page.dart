import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// BottomSheet 底部弹窗独立演示页（覆盖基础、操作菜单、表单避让、禁点、长滚动、定制头部与值回填）。
class BottomSheetDemoPage extends StatefulWidget {
  const BottomSheetDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  State<BottomSheetDemoPage> createState() => _BottomSheetDemoPageState();
}

class _BottomSheetDemoPageState extends State<BottomSheetDemoPage> {
  final TextEditingController _remarkCtrl = TextEditingController();
  String _pickedCostCenter = '研发中心';

  static const _costCenters = [
    '研发中心',
    '平台架构部',
    '华东大区销售部',
    '华南大区销售部',
    '华北大区销售部',
    '供应链管理部',
    '财务与法务中心',
    '人力资源部',
    '市场品牌部',
    '客户成功中心',
    '行政与采购部',
    '战略投资部',
  ];

  @override
  void dispose() {
    _remarkCtrl.dispose();
    super.dispose();
  }

  Future<void> _openBasicSheet() async {
    final result = await ZBottomSheet.show<String>(
      context: context,
      title: '选择席别与报销类型',
      subtitle: '已按企业差标自动筛选',
      cancelText: context.zL10n.actionCancel,
      confirmText: context.zL10n.actionConfirm,
      onConfirm: () => Navigator.of(context).pop('二等座（符合差标）'),
      builder: (sheetContext) => SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ZFormRow(
              label: '二等座',
              value: '¥538',
              isLink: true,
              onTap: () => Navigator.of(sheetContext).pop('二等座'),
            ),
            ZFormRow(
              label: '一等座',
              value: '¥904',
              isLink: true,
              onTap: () => Navigator.of(sheetContext).pop('一等座'),
            ),
            ZFormRow(
              label: '商务座',
              value: '¥1,748（超标）',
              showDivider: false,
              onTap: () => Navigator.of(sheetContext).pop('商务座'),
            ),
          ],
        ),
      ),
    );
    if (result != null && mounted) {
      showZToast(context, '已选择：$result');
    }
  }

  Future<void> _openActionSheet() async {
    final action = await ZBottomSheet.showActions<String>(
      context: context,
      title: '订单操作',
      subtitle: '请选择要执行的操作项',
      actions: const [
        ZBottomSheetAction<String>(
          label: '改签行程',
          subtitle: '免手续费改签一次',
          value: '改签行程',
          icon: Icon(Icons.edit_calendar_outlined),
        ),
        ZBottomSheetAction<String>(
          label: '同步报销状态',
          value: '同步状态',
          loading: true,
        ),
        ZBottomSheetAction<String>(
          label: '申请报销（暂不可用）',
          value: '申请报销',
          disabled: true,
        ),
        ZBottomSheetAction<String>(
          label: '取消订单',
          value: '取消订单',
          danger: true,
          icon: Icon(Icons.cancel_outlined),
        ),
      ],
    );
    if (action != null && mounted) {
      showZToast(context, '触发操作：$action');
    }
  }

  Future<void> _openFormSheet() async {
    await showZBottomSheet<void>(
      context: context,
      title: '填写审批备注',
      subtitle: '键盘弹出时自动紧贴键盘顶部，无双倍安全区留白',
      showCloseButton: true,
      builder: (sheetContext) => SingleChildScrollView(
        child: ZFormRow(
          label: '备注内容',
          layout: ZFormRowLayout.vertical,
          controller: _remarkCtrl,
          placeholder: '请输入审批说明',
          maxLines: 3,
          clearable: true,
          showDivider: false,
          onChanged: (_) {},
        ),
      ),
      footer: Builder(
        builder: (footerContext) => Padding(
          padding: const EdgeInsets.fromLTRB(
            ZSpacing.s4,
            ZSpacing.s2,
            ZSpacing.s4,
            ZSpacing.s3,
          ),
          child: ZBaseButton(
            label: '保存备注',
            type: ZBaseButtonType.primary,
            shape: ZBaseButtonShape.round,
            block: true,
            onPressed: () {
              Navigator.of(footerContext).pop();
              showZToast(
                context,
                _remarkCtrl.text.isEmpty ? '未填写备注' : '已保存：${_remarkCtrl.text}',
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _openLockedSheet() async {
    await ZBottomSheet.show<void>(
      context: context,
      title: '重要提醒',
      subtitle: '已禁用遮罩点击与下拉关闭，仅可点击右上角关闭',
      barrierDismissible: false,
      enableDrag: false,
      showDragHandle: false,
      builder: (_) => const Padding(
        padding: EdgeInsets.all(ZSpacing.s4),
        child: Text(
          '当前行程包含跨城中转，请仔细核对换乘时间与站点信息后再提交。',
          textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
        ),
      ),
    );
  }

  Future<void> _openScrollableSheet() async {
    final picked = await ZBottomSheet.show<String>(
      context: context,
      title: '全部费用科目（共 12 项）',
      subtitle: '最高不超过屏幕 65% 高度，超出自动滚动',
      maxHeightFactor: 0.65,
      builder: (sheetContext) => ListView.builder(
        shrinkWrap: true,
        itemCount: _costCenters.length,
        itemBuilder: (_, index) {
          final item = _costCenters[index];
          return ZListTile(
            title: item,
            subtitle: '编号 CC-${(100 + index).toString()}',
            selected: _pickedCostCenter == item,
            showDivider: index != _costCenters.length - 1,
            trailing: _pickedCostCenter == item
                ? Icon(
                    Icons.check_rounded,
                    color: context.zTokens.primary,
                  )
                : null,
            onTap: () => Navigator.of(sheetContext).pop(item),
          );
        },
      ),
    );
    if (picked != null && mounted) {
      setState(() => _pickedCostCenter = picked);
      showZToast(context, '已选择科目：$picked');
    }
  }

  Future<void> _openCustomHeaderSheet() async {
    await ZBottomSheet.show<void>(
      context: context,
      title: '差旅规则说明',
      showDragHandle: false,
      leading: Padding(
        padding: const EdgeInsets.only(left: ZSpacing.s2),
        child: Icon(
          Icons.policy_outlined,
          size: 20,
          color: context.zTokens.primary,
        ),
      ),
      builder: (_) => const Padding(
        padding: EdgeInsets.all(ZSpacing.s4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '1. 国内高铁优先选择二等座，单程超过 5 小时可申请一等座。\n'
              '2. 一线城市协议酒店标准为 ¥550/晚，旺季超标需填写说明并提交部门总监审批。\n'
              '3. 行程结束后 7 日内自动归集电子发票至企业报销夹。',
              textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openNoCancelActions() async {
    final chosen = await ZBottomSheet.showActions<String>(
      context: context,
      title: '快捷分享行程',
      showCancel: false,
      actions: const [
        ZBottomSheetAction<String>(
          label: '转发给同行人',
          value: '同行人',
          icon: Icon(Icons.group_outlined),
        ),
        ZBottomSheetAction<String>(
          label: '导出 PDF 行程单',
          value: 'PDF',
          icon: Icon(Icons.picture_as_pdf_outlined),
        ),
        ZBottomSheetAction<String>(
          label: '复制行程链接',
          value: '链接',
          icon: Icon(Icons.link_rounded),
        ),
      ],
    );
    if (chosen != null && mounted) {
      showZToast(context, '已执行：$chosen');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isZh = Localizations.localeOf(context).languageCode == 'zh';

    return DemoPageScaffold(
      title: isZh ? 'BottomSheet 底部弹窗' : 'BottomSheet',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '基础弹窗（showZBottomSheet）' : 'Basic Sheet',
            description: isZh
                ? '自定义内容与头部确认/取消，支持手柄下拉关闭并返回泛型结果'
                : 'Custom body with header actions and drag-to-dismiss',
            child: DemoPillTile(
              label: '选择席别与报销类型',
              subtitle: '点击行或右上角确认直接返回结果',
              onTap: () => unawaited(_openBasicSheet()),
            ),
          ),
          DemoSection(
            title: isZh ? '操作菜单（showActions）' : 'Action Sheet',
            description: isZh
                ? '支持图标、副标题、加载中、禁用、危险红字与统一按压态'
                : 'Rich action rows with loading, disabled, and danger states',
            child: Column(
              children: [
                DemoPillTile(
                  label: '呼出完整操作菜单列表',
                  subtitle: '含底部取消按钮',
                  onTap: () => unawaited(_openActionSheet()),
                ),
                const SizedBox(height: ZSpacing.s2 + 2),
                DemoPillTile(
                  label: '无取消按钮快捷菜单',
                  subtitle: 'showCancel: false，轻触遮罩收起',
                  onTap: () => unawaited(_openNoCancelActions()),
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '表单输入与键盘避让' : 'Form & Keyboard Avoidance',
            description: isZh
                ? '聚焦输入框观察弹层与键盘顶部无缝贴合，无多余安全区空隙'
                : 'Single-source bottom inset eliminates double padding with keyboard',
            child: DemoPillTile(
              label: '带输入框与固定底部按钮的弹窗',
              subtitle: '支持多行备注输入与底部主按钮保存',
              onTap: () => unawaited(_openFormSheet()),
            ),
          ),
          DemoSection(
            title: isZh ? '超长滚动列表与结果回填' : 'Scrollable Picker & Return Value',
            description: isZh
                ? '通过 maxHeightFactor 控制最大高度，选中后回填成本中心状态'
                : 'Cap height with maxHeightFactor and bind returned value to UI',
            child: DemoPillTile(
              label: '选择成本中心（12 项可滚动）',
              subtitle: '当前已选：$_pickedCostCenter',
              onTap: () => unawaited(_openScrollableSheet()),
            ),
          ),
          DemoSection(
            title: isZh ? '自定义头部图标与隐藏手柄' : 'Custom Header & No Drag Handle',
            description: isZh
                ? '配置 leading 与 showDragHandle: false 打造说明型弹层'
                : 'Pass custom leading widget and hide the drag handle',
            child: DemoPillTile(
              label: '查看差旅规则说明弹层',
              subtitle: '顶部左侧自定义规则图标',
              onTap: () => unawaited(_openCustomHeaderSheet()),
            ),
          ),
          DemoSection(
            title: isZh ? '禁止点击遮罩与拖拽关闭' : 'Non-dismissible Barrier',
            description: isZh
                ? '强确认场景下仅保留显式关闭入口，避免误触丢失上下文'
                : 'Disable barrier tap and drag dismissal for critical notices',
            child: DemoPillTile(
              label: '强确认模式弹窗',
              subtitle: 'barrierDismissible: false, enableDrag: false',
              onTap: () => unawaited(_openLockedSheet()),
            ),
          ),
        ],
      ),
    );
  }
}
