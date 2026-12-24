import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// Dialog 对话框独立演示页（覆盖提示框、横向/竖向确认框、异步拦截、自定义表单内容与禁点遮罩）。
class DialogDemoPage extends StatefulWidget {
  const DialogDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  State<DialogDemoPage> createState() => _DialogDemoPageState();
}

class _DialogDemoPageState extends State<DialogDemoPage> {
  final TextEditingController _reasonController = TextEditingController();
  String _lastReason = '';

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final isZh = Localizations.localeOf(context).languageCode == 'zh';

    return DemoPageScaffold(
      title: isZh ? 'Dialog 对话框' : 'Dialog',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '提示框（ZDialog.alert）' : 'Alert',
            description: isZh
                ? '单按钮告知类弹窗，可选顶部语义图标强化警示或提示等级'
                : 'Single-action alert dialog with optional leading icon',
            child: Column(
              children: [
                DemoPillTile(
                  label: '带图标信息提示',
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
                const SizedBox(height: ZSpacing.s2 + 2),
                DemoPillTile(
                  label: '纯文案简洁提示',
                  subtitle: '自定义确认按钮文案',
                  onTap: () => unawaited(
                    ZDialog.alert(
                      context: context,
                      title: '报销提示',
                      message: '行程结束后 3 个工作日内自动归集电子发票至报销夹。',
                      confirmText: '我知道了',
                    ),
                  ),
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '横向双按钮确认框' : 'Horizontal Confirm',
            description: isZh
                ? '常规取消/确认布局，适合 2～4 个字的简短操作文案'
                : 'Standard horizontal cancel/confirm layout',
            child: DemoPillTile(
              label: '标准确认框（提交申请）',
              subtitle: '返回 Future<bool> 便于流程分支判断',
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
          ),
          DemoSection(
            title: isZh ? '竖向堆叠危险确认框' : 'Stacked Danger Confirm',
            description: isZh
                ? '破坏性操作启用 danger 红字与 stacked 纵向排布，避免误触'
                : 'Use danger styling and stacked buttons for destructive actions',
            child: DemoPillTile(
              label: '取消订单（不可逆操作）',
              subtitle: '主操作置顶，文案较长时也不易换行挤压',
              onTap: () async {
                final ok = await ZDialog.confirm(
                  context: context,
                  title: '取消订单',
                  message: '取消后已锁定席位将立即释放，且无法享受原协议折扣价。',
                  danger: true,
                  buttonLayout: ZDialogButtonLayout.stacked,
                  icon: const Icon(Icons.warning_amber_rounded),
                  confirmText: '确认取消订单',
                  cancelText: '再想想，保留席位',
                );
                if (context.mounted) {
                  showZToast(context, ok ? '订单已取消' : '保留订单');
                }
              },
            ),
          ),
          DemoSection(
            title: isZh ? '异步提交拦截（onBeforeConfirm）' : 'Async Guard',
            description: isZh
                ? '回调返回 true 才关闭弹窗，返回 false 自动退出加载并保留弹窗'
                : 'Return true to close or false to stay open after async validation',
            child: Column(
              children: [
                DemoPillTile(
                  label: '异步校验通过后关闭',
                  subtitle: '模拟 900ms 同步报销接口',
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
                const SizedBox(height: ZSpacing.s2 + 2),
                DemoPillTile(
                  label: '异步校验失败保留弹窗',
                  subtitle: '模拟服务端返回错误拦截关闭',
                  onTap: () async {
                    await ZDialog.confirm(
                      context: context,
                      title: '提交超标审批',
                      message: '点击确认后将模拟校验失败并保留当前对话框。',
                      onBeforeConfirm: () async {
                        await Future<void>.delayed(
                          const Duration(milliseconds: 700),
                        );
                        if (context.mounted) {
                          showZToast(context, '校验失败：成本中心预算余额不足');
                        }
                        return false;
                      },
                    );
                  },
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '自定义内容区域（内嵌表单）' : 'Custom Content Form',
            description: isZh
                ? '通过 content 插槽嵌入 ZFormRow，实现带输入框的驳回或改签弹窗'
                : 'Embed ZFormRow inputs inside content to collect structured feedback',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DemoPillTile(
                  label: '填写改签 / 驳回理由',
                  subtitle: _lastReason.isEmpty
                      ? '点击打开带输入框的对话框'
                      : '最近提交：$lastReasonSafe',
                  onTap: () async {
                    _reasonController.clear();
                    final ok = await ZDialog.confirm(
                      context: context,
                      title: '填写改签说明',
                      content: ClipRRect(
                        borderRadius: const BorderRadius.all(
                          Radius.circular(ZRadius.md),
                        ),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: t.bgPage,
                          ),
                          child: ZFormRow(
                            label: '原因',
                            required: true,
                            controller: _reasonController,
                            placeholder: '例如：客户会议时间调整',
                            showDivider: false,
                          ),
                        ),
                      ),
                      confirmText: '提交说明',
                      onBeforeConfirm: () async {
                        if (_reasonController.text.trim().isEmpty) {
                          showZToast(context, '请输入改签原因');
                          return false;
                        }
                        return true;
                      },
                    );
                    if (ok && context.mounted) {
                      setState(
                        () => _lastReason = _reasonController.text.trim(),
                      );
                      showZToast(context, '已提交：$_lastReason');
                    }
                  },
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '禁止点击遮罩关闭' : 'Non-Dismissible Barrier',
            description: isZh
                ? 'barrierDismissible: false 要求用户必须显式点击按钮响应'
                : 'Force explicit button interaction when barrier taps are disabled',
            child: DemoPillTile(
              label: '强制政策确认框',
              subtitle: '点击半透明遮罩不会关闭',
              onTap: () async {
                final ok = await ZDialog.confirm(
                  context: context,
                  title: '差旅安全须知',
                  message: '本次出差目的地近期存在恶劣天气预警，请务必确认已了解应急联络方式。',
                  barrierDismissible: false,
                  confirmText: '已了解并继续',
                  cancelText: '返回修改',
                );
                if (context.mounted) {
                  showZToast(context, ok ? '已确认安全须知' : '返回修改');
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  String get lastReasonSafe => _lastReason;
}
