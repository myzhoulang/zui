import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// Toast 轻提示独立演示页（覆盖函数/静态调用、时长、自动替换、长多行文案与业务反馈）。
class ToastDemoPage extends StatelessWidget {
  const ToastDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  Widget build(BuildContext context) {
    final isZh = Localizations.localeOf(context).languageCode == 'zh';

    return DemoPageScaffold(
      title: isZh ? 'Toast 轻提示' : 'Toast',
      themeController: themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '基础用法' : 'Basic Usage',
            description: isZh
                ? '轻量级非阻塞反馈，采用浮动圆角样式并自动适配亮暗主题'
                : 'Non-blocking floating snackbar styled with ZTokens.toast',
            child: DemoPillTile(
              label: '文字提示（showZToast）',
              subtitle: '默认展示 2 秒',
              onTap: () => showZToast(context, '操作成功'),
            ),
          ),
          DemoSection(
            title: isZh ? '静态快捷调用（ZToast.show）' : 'Static Facade',
            description: isZh
                ? '与函数式 showZToast 等价，方便按组件命名空间统一调用'
                : 'Equivalent to showZToast for class-namespaced call sites',
            child: DemoPillTile(
              label: '调用 ZToast.show',
              subtitle: '统一通过组件静态门面弹出轻提示',
              onTap: () => ZToast.show(context, '已通过 ZToast.show 触发'),
            ),
          ),
          DemoSection(
            title: isZh ? '自定义展示时长' : 'Custom Duration',
            description: isZh
                ? '根据信息重要程度设置短（1s）、标准（2s）或长（4s）停留'
                : 'Tune display duration from brief confirmation to longer notices',
            child: Column(
              children: [
                DemoPillTile(
                  label: '短提示（1 秒）',
                  onTap: () => showZToast(
                    context,
                    '已加入收藏',
                    duration: const Duration(seconds: 1),
                  ),
                ),
                const SizedBox(height: ZSpacing.s2 + 2),
                DemoPillTile(
                  label: '标准提示（2 秒）',
                  onTap: () => showZToast(
                    context,
                    '行程筛选条件已应用',
                    duration: const Duration(seconds: 2),
                  ),
                ),
                const SizedBox(height: ZSpacing.s2 + 2),
                DemoPillTile(
                  label: '长提示（4 秒）',
                  onTap: () => showZToast(
                    context,
                    '这条提示将持续显示 4 秒钟，适合阅读稍长的说明文案',
                    duration: const Duration(seconds: 4),
                  ),
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '连续触发自动覆盖' : 'Consecutive Replacement',
            description: isZh
                ? '调用前会自动关闭旧 SnackBar，确保屏幕底部始终只出现一条提示'
                : 'Replaces any active toast immediately without queuing spam',
            child: DemoPillTile(
              label: '快速连续替换当前提示',
              subtitle: '连点可观察时间戳即时刷新，无排队堆积',
              onTap: () => showZToast(
                context,
                '最新提示时间戳：${DateTime.now().millisecondsSinceEpoch % 10000}',
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '长多行文案自适应换行' : 'Multi-Line Long Message',
            description: isZh
                ? '校验较长的异常原因在窄屏上自然折行且不裁切'
                : 'Long messages wrap cleanly across multiple lines',
            child: DemoPillTile(
              label: '弹出长错误信息提示',
              subtitle: '多行文字保持统一行高与左右留白',
              onTap: () => showZToast(
                context,
                '当前所选舱位已超出所在部门的国内出差标准（上限 ¥800），请更换经济舱或填写超标说明后重新提交。',
                duration: const Duration(seconds: 4),
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '商旅常用反馈组合' : 'Business Scenarios',
            description: isZh
                ? '保存草稿、复制单号、网络异常等高频操作的一句话反馈模板'
                : 'Common one-line copy examples for business travel actions',
            child: Wrap(
              spacing: ZSpacing.s2,
              runSpacing: ZSpacing.s2,
              children: [
                ZBaseButton(
                  label: '保存草稿',
                  size: ZBaseButtonSize.sm,
                  variant: ZBaseButtonVariant.outlined,
                  onPressed: () => showZToast(context, '草稿已自动保存'),
                ),
                ZBaseButton(
                  label: '复制订单号',
                  size: ZBaseButtonSize.sm,
                  variant: ZBaseButtonVariant.outlined,
                  onPressed: () => showZToast(context, '订单号 TR2026122401 已复制'),
                ),
                ZBaseButton(
                  label: '网络异常',
                  size: ZBaseButtonSize.sm,
                  color: ZBaseButtonColor.danger,
                  variant: ZBaseButtonVariant.outlined,
                  onPressed: () => showZToast(context, '网络连接不稳定，请稍后重试'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
