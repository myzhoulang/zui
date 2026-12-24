import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// Toast 轻提示独立演示页（参考 Vant 4：基础、加载、成功/失败、位置、自定义图标、动态更新与遮罩）。
class ToastDemoPage extends StatefulWidget {
  const ToastDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  State<ToastDemoPage> createState() => _ToastDemoPageState();
}

class _ToastDemoPageState extends State<ToastDemoPage> {
  Timer? _countdownTimer;
  Timer? _autoCloseTimer;

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _autoCloseTimer?.cancel();
    ZToast.clear();
    super.dispose();
  }

  void _showAutoCloseLoading({
    required ZToastLoadingType loadingType,
    required String message,
  }) {
    _autoCloseTimer?.cancel();
    ZToast.loading(
      context,
      message: message,
      loadingType: loadingType,
    );
    _autoCloseTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) ZToast.clear();
    });
  }

  void _startDynamicCountdown() {
    _countdownTimer?.cancel();
    var seconds = 3;
    final ctrl = ZToast.loading(
      context,
      message: '倒计时 $seconds 秒',
      forbidClick: true,
    );
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || !ctrl.isActive) {
        timer.cancel();
        return;
      }
      seconds -= 1;
      if (seconds > 0) {
        ctrl.update(message: '倒计时 $seconds 秒');
      } else {
        timer.cancel();
        ctrl.update(
          message: '处理完成',
          type: ZToastType.success,
          forbidClick: false,
          duration: const Duration(milliseconds: 1200),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isZh = Localizations.localeOf(context).languageCode == 'zh';

    return DemoPageScaffold(
      title: isZh ? 'Toast 轻提示' : 'Toast',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '基础用法' : 'Basic Usage',
            description: isZh
                ? '参考 Vant 4 基于 Overlay 的居中轻提示，支持文字、加载、成功与失败四种形态'
                : 'Vant 4-style Overlay toasts for text, loading, success, and fail',
            child: Column(
              children: [
                DemoPillTile(
                  label: '文字提示（showZToast）',
                  subtitle: '默认居中展示 2 秒，不阻断背景交互',
                  onTap: () => showZToast(context, '提示内容'),
                ),
                const SizedBox(height: ZSpacing.s2 + 2),
                DemoPillTile(
                  label: '加载提示（ZToast.loading）',
                  subtitle: '默认 forbidClick 禁止背景点击（演示 2 秒后自动关闭）',
                  onTap: () => _showAutoCloseLoading(
                    loadingType: ZToastLoadingType.circular,
                    message: '加载中...',
                  ),
                ),
                const SizedBox(height: ZSpacing.s2 + 2),
                DemoPillTile(
                  label: '成功提示（ZToast.success）',
                  subtitle: '大图标 + 居中文案',
                  onTap: () => ZToast.success(context, '提交成功'),
                ),
                const SizedBox(height: ZSpacing.s2 + 2),
                DemoPillTile(
                  label: '失败提示（ZToast.fail）',
                  subtitle: '大图标 + 居中文案',
                  onTap: () => ZToast.fail(context, '提交失败'),
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '自定义图标与加载样式' : 'Custom Icon & Spinner',
            description: isZh
                ? '支持传入任意自定义 icon，或将加载指示器切换为菊花 spinner 风格'
                : 'Use any custom icon or switch loadingType to radial spinner',
            child: Column(
              children: [
                DemoPillTile(
                  label: '自定义图标（icon）',
                  subtitle: '搭配圆角方块容器与居中标题',
                  onTap: () => ZToast.show(
                    context,
                    '已加入收藏',
                    icon: const Icon(Icons.favorite_border_rounded),
                  ),
                ),
                const SizedBox(height: ZSpacing.s2 + 2),
                DemoPillTile(
                  label: '菊花加载图标（spinner）',
                  subtitle: 'ZToastLoadingType.spinner 12 瓣旋转动效',
                  onTap: () => _showAutoCloseLoading(
                    loadingType: ZToastLoadingType.spinner,
                    message: '正在同步...',
                  ),
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '自定义位置' : 'Custom Position',
            description: isZh
                ? '通过 position 控制提示出现在屏幕顶部、居中或底部（自动避让键盘与安全区）'
                : 'Position toast at top, middle, or bottom with safe-area padding',
            child: Column(
              children: [
                DemoPillTile(
                  label: '顶部展示（top）',
                  onTap: () => showZToast(
                    context,
                    '顶部提示',
                    position: ZToastPosition.top,
                  ),
                ),
                const SizedBox(height: ZSpacing.s2 + 2),
                DemoPillTile(
                  label: '居中展示（middle）',
                  onTap: () => showZToast(
                    context,
                    '居中提示（默认）',
                    position: ZToastPosition.middle,
                  ),
                ),
                const SizedBox(height: ZSpacing.s2 + 2),
                DemoPillTile(
                  label: '底部展示（bottom）',
                  onTap: () => showZToast(
                    context,
                    '底部提示',
                    position: ZToastPosition.bottom,
                  ),
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '动态更新提示' : 'Dynamic Update',
            description: isZh
                ? '复用 ZToastController.update 原地更新倒计时文案与成功状态，无闪烁重建'
                : 'Update message and status in-place via ZToastController.update',
            child: DemoPillTile(
              label: '倒计时 3 秒 → 切换成功态',
              subtitle: '参考 Vant 经典动态更新示例',
              onTap: _startDynamicCountdown,
            ),
          ),
          DemoSection(
            title: isZh ? '背景遮罩与点击关闭' : 'Overlay & Click to Close',
            description: isZh
                ? '控制 forbidClick 禁止穿透点击、显示半透明遮罩或允许点击提示/遮罩提前关闭'
                : 'Control backdrop blocking, dimming overlay, and tap-to-dismiss',
            child: Column(
              children: [
                DemoPillTile(
                  label: '显示背景遮罩（点击遮罩关闭）',
                  subtitle: 'overlay: true + closeOnClickOverlay: true',
                  onTap: () => showZToast(
                    context,
                    '点击背景遮罩关闭',
                    overlay: true,
                    closeOnClickOverlay: true,
                    duration: Duration.zero,
                  ),
                ),
                const SizedBox(height: ZSpacing.s2 + 2),
                DemoPillTile(
                  label: '点击提示本身关闭',
                  subtitle: 'closeOnClick: true（常驻直到点击）',
                  onTap: () => showZToast(
                    context,
                    '轻触我即可关闭',
                    closeOnClick: true,
                    duration: Duration.zero,
                  ),
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '时长、连续覆盖与长文案' : 'Duration, Singleton & Long Copy',
            description: isZh
                ? '支持自定义停留时长，连续触发自动覆盖旧提示，长文案自动居中换行'
                : 'Tune duration, test singleton replacement, and wrap long messages',
            child: Wrap(
              spacing: ZSpacing.s2,
              runSpacing: ZSpacing.s2,
              children: [
                ZBaseButton(
                  label: '短提示 1s',
                  size: ZBaseButtonSize.sm,
                  variant: ZBaseButtonVariant.outlined,
                  onPressed: () => showZToast(
                    context,
                    '已复制单号',
                    duration: const Duration(seconds: 1),
                  ),
                ),
                ZBaseButton(
                  label: '连续替换',
                  size: ZBaseButtonSize.sm,
                  variant: ZBaseButtonVariant.outlined,
                  onPressed: () => showZToast(
                    context,
                    '时间戳：${DateTime.now().millisecondsSinceEpoch % 10000}',
                  ),
                ),
                ZBaseButton(
                  label: '长多行文案',
                  size: ZBaseButtonSize.sm,
                  variant: ZBaseButtonVariant.outlined,
                  onPressed: () => showZToast(
                    context,
                    '当前所选舱位已超出所在部门的国内出差标准（上限 ¥800），请更换经济舱或填写超标说明后提交。',
                    duration: const Duration(seconds: 4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
