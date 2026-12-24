import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// Dialog 对话框独立演示页。
class DialogDemoPage extends StatelessWidget {
  const DialogDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  Widget build(BuildContext context) {
    final isZh = Localizations.localeOf(context).languageCode == 'zh';

    return DemoPageScaffold(
      title: isZh ? 'Dialog 对话框' : 'Dialog',
      themeController: themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '提示框（ZDialog.alert）' : 'Alert',
            child: DemoPillTile(
              label: '单按钮信息提示',
              subtitle: '点击确定或遮罩关闭',
              onTap: () => unawaited(
                ZDialog.alert(
                  context: context,
                  title: '出票提醒',
                  message: '当前班次支持发车前 2 小时免手续费改签一次。',
                  icon: const Icon(Icons.info_outline_rounded),
                ),
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '确认框（ZDialog.confirm）' : 'Confirm',
            child: Column(
              children: [
                DemoPillTile(
                  label: '标准确认框（横向双按钮）',
                  onTap: () async {
                    final ok = await ZDialog.confirm(
                      context: context,
                      title: '提交出差申请',
                      message: '提交后将推送给直属主管审批，是否确认？',
                    );
                    if (context.mounted) {
                      showZToast(context, ok ? '已确认提交' : '已取消');
                    }
                  },
                ),
                const SizedBox(height: ZSpacing.s2 + 2),
                DemoPillTile(
                  label: '危险确认框（纵向堆叠按钮）',
                  onTap: () async {
                    final ok = await ZDialog.confirm(
                      context: context,
                      title: '取消订单',
                      message: '取消后已锁定席位将释放，请确认是否继续。',
                      danger: true,
                      buttonLayout: ZDialogButtonLayout.stacked,
                      icon: const Icon(Icons.warning_amber_rounded),
                      confirmText: '确认取消',
                      cancelText: '再想想',
                    );
                    if (context.mounted) {
                      showZToast(context, ok ? '订单已取消' : '保留订单');
                    }
                  },
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '异步提交加载态' : 'Async Confirmation',
            child: DemoPillTile(
              label: '模拟异步接口（onBeforeConfirm）',
              subtitle: '点击确认后自动进入加载态并锁定遮罩',
              onTap: () async {
                final ok = await ZDialog.confirm(
                  context: context,
                  title: '确认同步报销',
                  message: '将行程账单推送至企业财务系统。',
                  onBeforeConfirm: () async {
                    await Future<void>.delayed(
                      const Duration(milliseconds: 900),
                    );
                    return true;
                  },
                );
                if (ok && context.mounted) {
                  showZToast(context, '报销单同步成功');
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
