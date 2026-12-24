import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// 参考 Vant 4 Mobile 的 Button 独立演示页，覆盖 ZBaseButton 与 ZBaseButtonGroup 全部能力。
class ButtonDemoPage extends StatefulWidget {
  const ButtonDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  State<ButtonDemoPage> createState() => _ButtonDemoPageState();
}

class _ButtonDemoPageState extends State<ButtonDemoPage> {
  bool _asyncLoading = false;
  Timer? _loadingTimer;

  @override
  void dispose() {
    _loadingTimer?.cancel();
    super.dispose();
  }

  void _triggerAsyncLoading() {
    setState(() => _asyncLoading = true);
    _loadingTimer?.cancel();
    _loadingTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _asyncLoading = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final isZh = Localizations.localeOf(context).languageCode == 'zh';

    return DemoPageScaffold(
      title: isZh ? 'Button 按钮' : 'Button',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '按钮类型' : 'Types',
            child: Wrap(
              spacing: ZSpacing.s3,
              runSpacing: ZSpacing.s3,
              children: [
                ZBaseButton(
                  label: '主要按钮',
                  type: ZBaseButtonType.primary,
                  onPressed: () => showZToast(context, '点击了主要按钮'),
                ),
                ZBaseButton(
                  label: '成功按钮',
                  color: ZBaseButtonColor.success,
                  variant: ZBaseButtonVariant.solid,
                  onPressed: () => showZToast(context, '点击了成功按钮'),
                ),
                ZBaseButton(
                  label: '默认按钮',
                  type: ZBaseButtonType.defaultType,
                  onPressed: () => showZToast(context, '点击了默认按钮'),
                ),
                ZBaseButton(
                  label: '深色实底',
                  color: ZBaseButtonColor.defaultColor,
                  variant: ZBaseButtonVariant.solid,
                  onPressed: () => showZToast(context, '点击了深色实底按钮'),
                ),
                ZBaseButton(
                  label: '危险按钮',
                  color: ZBaseButtonColor.danger,
                  variant: ZBaseButtonVariant.solid,
                  onPressed: () => showZToast(context, '点击了危险按钮'),
                ),
                ZBaseButton(
                  label: '警告按钮',
                  color: ZBaseButtonColor.warning,
                  variant: ZBaseButtonVariant.solid,
                  onPressed: () => showZToast(context, '点击了警告按钮'),
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '朴素与填充按钮' : 'Outlined & Filled',
            child: Wrap(
              spacing: ZSpacing.s3,
              runSpacing: ZSpacing.s3,
              children: [
                ZBaseButton(
                  label: '朴素主色',
                  color: ZBaseButtonColor.primary,
                  variant: ZBaseButtonVariant.outlined,
                  onPressed: () {},
                ),
                ZBaseButton(
                  label: '朴素成功',
                  color: ZBaseButtonColor.success,
                  variant: ZBaseButtonVariant.outlined,
                  onPressed: () {},
                ),
                ZBaseButton(
                  label: '浅底主色',
                  color: ZBaseButtonColor.primary,
                  variant: ZBaseButtonVariant.filled,
                  onPressed: () {},
                ),
                ZBaseButton(
                  label: '虚线按钮',
                  type: ZBaseButtonType.dashed,
                  onPressed: () {},
                ),
                ZBaseButton(
                  label: '文本按钮',
                  type: ZBaseButtonType.text,
                  onPressed: () {},
                ),
                ZBaseButton(
                  label: '链接按钮',
                  type: ZBaseButtonType.link,
                  onPressed: () {},
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '渐变按钮' : 'Gradients',
            child: Wrap(
              spacing: ZSpacing.s3,
              runSpacing: ZSpacing.s3,
              children: [
                ZBaseButton(
                  label: '主题渐变',
                  variant: ZBaseButtonVariant.gradient,
                  onPressed: () {},
                ),
                ZBaseButton(
                  label: '危险渐变',
                  color: ZBaseButtonColor.danger,
                  variant: ZBaseButtonVariant.gradient,
                  onPressed: () {},
                ),
                ZBaseButton(
                  label: '警告渐变',
                  color: ZBaseButtonColor.warning,
                  variant: ZBaseButtonVariant.gradient,
                  onPressed: () {},
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '禁用状态' : 'Disabled',
            child: const Wrap(
              spacing: ZSpacing.s3,
              runSpacing: ZSpacing.s3,
              children: [
                ZBaseButton(
                  label: '禁用状态',
                  type: ZBaseButtonType.primary,
                  disabled: true,
                  onPressed: null,
                ),
                ZBaseButton(
                  label: '禁用状态',
                  color: ZBaseButtonColor.success,
                  variant: ZBaseButtonVariant.solid,
                  disabled: true,
                  onPressed: null,
                ),
                ZBaseButton(
                  label: '禁用描边',
                  type: ZBaseButtonType.secondary,
                  disabled: true,
                  onPressed: null,
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '加载状态' : 'Loading',
            child: Wrap(
              spacing: ZSpacing.s3,
              runSpacing: ZSpacing.s3,
              children: [
                const ZBaseButton(
                  icon: Icon(Icons.refresh),
                  type: ZBaseButtonType.primary,
                  loading: true,
                  onPressed: null,
                ),
                const ZBaseButton(
                  label: '加载中...',
                  color: ZBaseButtonColor.success,
                  variant: ZBaseButtonVariant.solid,
                  loading: true,
                  onPressed: null,
                ),
                ZBaseButton(
                  label: _asyncLoading ? '提交中...' : '点击延迟加载',
                  type: ZBaseButtonType.primary,
                  loading: _asyncLoading,
                  loadingDelay: const Duration(milliseconds: 120),
                  onPressed: _triggerAsyncLoading,
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '按钮形状' : 'Shapes',
            child: Wrap(
              spacing: ZSpacing.s3,
              runSpacing: ZSpacing.s3,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ZBaseButton(
                  label: '方形按钮',
                  type: ZBaseButtonType.primary,
                  onPressed: () {},
                ),
                ZBaseButton(
                  label: '圆形按钮',
                  color: ZBaseButtonColor.success,
                  variant: ZBaseButtonVariant.solid,
                  shape: ZBaseButtonShape.round,
                  onPressed: () {},
                ),
                ZBaseButton(
                  icon: const Icon(Icons.add),
                  type: ZBaseButtonType.primary,
                  shape: ZBaseButtonShape.circle,
                  onPressed: () {},
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '图标按钮' : 'Icons',
            child: Wrap(
              spacing: ZSpacing.s3,
              runSpacing: ZSpacing.s3,
              children: [
                ZBaseButton(
                  icon: const Icon(Icons.add),
                  type: ZBaseButtonType.primary,
                  onPressed: () {},
                ),
                ZBaseButton(
                  icon: const Icon(Icons.add),
                  label: '按钮',
                  type: ZBaseButtonType.primary,
                  onPressed: () {},
                ),
                ZBaseButton(
                  icon: const Icon(Icons.arrow_forward_rounded),
                  iconPosition: ZBaseButtonIconPosition.end,
                  label: '下一步',
                  type: ZBaseButtonType.secondary,
                  onPressed: () {},
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '按钮尺寸' : 'Sizes',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ZBaseButton(
                  label: '大号按钮（通栏）',
                  type: ZBaseButtonType.primary,
                  size: ZBaseButtonSize.lg,
                  block: true,
                  onPressed: () {},
                ),
                const SizedBox(height: ZSpacing.s3),
                Wrap(
                  spacing: ZSpacing.s3,
                  runSpacing: ZSpacing.s3,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ZBaseButton(
                      label: '普通按钮',
                      type: ZBaseButtonType.primary,
                      size: ZBaseButtonSize.md,
                      onPressed: () {},
                    ),
                    ZBaseButton(
                      label: '小型按钮',
                      type: ZBaseButtonType.primary,
                      size: ZBaseButtonSize.sm,
                      onPressed: () {},
                    ),
                  ],
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '幽灵按钮（深色背景）' : 'Ghost (Dark Surface)',
            child: Container(
              padding: const EdgeInsets.all(ZSpacing.s4),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1D24),
                borderRadius: const BorderRadius.all(
                  Radius.circular(ZRadius.lg),
                ),
                border: Border.all(color: t.border, width: 0.5),
              ),
              child: Wrap(
                spacing: ZSpacing.s3,
                runSpacing: ZSpacing.s3,
                children: [
                  ZBaseButton(
                    label: '默认幽灵',
                    type: ZBaseButtonType.defaultType,
                    ghost: true,
                    onPressed: () {},
                  ),
                  ZBaseButton(
                    label: '主色幽灵',
                    type: ZBaseButtonType.primary,
                    ghost: true,
                    onPressed: () {},
                  ),
                  ZBaseButton(
                    label: '危险幽灵',
                    color: ZBaseButtonColor.danger,
                    variant: ZBaseButtonVariant.outlined,
                    ghost: true,
                    onPressed: () {},
                  ),
                  const ZBaseButton(
                    label: '禁用幽灵',
                    type: ZBaseButtonType.defaultType,
                    ghost: true,
                    disabled: true,
                    onPressed: null,
                  ),
                ],
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '按钮组' : 'Button Group',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ZBaseButtonGroup(
                  children: [
                    ZBaseButton(
                      label: '上一页',
                      type: ZBaseButtonType.defaultType,
                      onPressed: () {},
                    ),
                    ZBaseButton(
                      label: '当前页',
                      type: ZBaseButtonType.primary,
                      onPressed: () {},
                    ),
                    ZBaseButton(
                      label: '下一页',
                      type: ZBaseButtonType.defaultType,
                      onPressed: () {},
                    ),
                  ],
                ),
                const SizedBox(height: ZSpacing.s3),
                ZBaseButtonGroup(
                  compact: false,
                  spacing: ZSpacing.s2,
                  size: ZBaseButtonSize.sm,
                  shape: ZBaseButtonShape.round,
                  children: [
                    ZBaseButton(
                      label: '取消',
                      type: ZBaseButtonType.defaultType,
                      onPressed: () {},
                    ),
                    ZBaseButton(
                      label: '确认',
                      type: ZBaseButtonType.primary,
                      onPressed: () {},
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
