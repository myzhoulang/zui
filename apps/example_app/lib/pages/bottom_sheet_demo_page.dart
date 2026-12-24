import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// BottomSheet 底部弹窗独立演示页。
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
            child: DemoPillTile(
              label: '自定义内容与头部确认/取消',
              subtitle: '支持顶部手柄下拉关闭、返回泛型结果',
              onTap: () => unawaited(_openBasicSheet()),
            ),
          ),
          DemoSection(
            title: isZh ? '操作菜单（showActions）' : 'Action Sheet',
            child: DemoPillTile(
              label: '呼出操作菜单列表',
              subtitle: '包含副标题、图标、加载中、禁用、危险操作与统一 2B 按压态',
              onTap: () => unawaited(_openActionSheet()),
            ),
          ),
          DemoSection(
            title: isZh ? '表单输入与键盘避让' : 'Form & Keyboard Avoidance',
            child: DemoPillTile(
              label: '带输入框与固定底部按钮的弹窗',
              subtitle: '聚焦输入框观察键盘顶部无缝贴合',
              onTap: () => unawaited(_openFormSheet()),
            ),
          ),
          DemoSection(
            title: isZh ? '禁止点击遮罩与拖拽关闭' : 'Non-dismissible Barrier',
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
