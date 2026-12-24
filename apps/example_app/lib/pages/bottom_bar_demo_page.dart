import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// BottomBar 底部操作栏独立演示页（覆盖图标+价格、单通栏、双等宽、提示条、阴影对比及加载禁用态）。
class BottomBarDemoPage extends StatefulWidget {
  const BottomBarDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  State<BottomBarDemoPage> createState() => _BottomBarDemoPageState();
}

class _BottomBarDemoPageState extends State<BottomBarDemoPage> {
  bool _primaryLoading = false;
  bool _secondaryDisabled = true;
  bool _primaryDisabled = false;
  bool _elevated = true;

  Widget _frame(Widget child) {
    return ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(ZRadius.lg)),
      child: child,
    );
  }

  Future<void> _showPriceBreakdown() async {
    await ZBottomSheet.show<void>(
      context: context,
      title: '费用明细',
      showCloseButton: true,
      builder: (_) => const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ZFormRow(label: '二等座票价', value: '¥538'),
          ZFormRow(label: '企业协议优惠', value: '-¥20'),
          ZFormRow(
            label: '应付总额',
            value: '¥518',
            showDivider: false,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final isZh = Localizations.localeOf(context).languageCode == 'zh';

    return DemoPageScaffold(
      title: isZh ? 'BottomBar 底部操作栏' : 'BottomBar',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '图标组 + 价格明细 + 主按钮' : 'Icons, Price & Primary CTA',
            description: isZh
                ? '经典商旅下单底栏，点击价格区域弹出费用明细抽屉'
                : 'Classic booking footer with icon badges and expandable price summary',
            child: _frame(
              ZBottomBar(
                tipText: '当前行程符合企业差旅标准',
                useSafeArea: false,
                iconActions: [
                  ZBottomBarIconAction(
                    icon: const Icon(Icons.headset_mic_outlined),
                    label: '客服',
                    badge: '1',
                    onTap: () => showZToast(context, '联系客服'),
                  ),
                  ZBottomBarIconAction(
                    icon: const Icon(Icons.star_border),
                    label: '收藏',
                    dot: true,
                    onTap: () => showZToast(context, '已收藏'),
                  ),
                ],
                price: '518',
                priceLabel: '预估',
                priceSuffix: '含税费明细',
                onPriceTap: () => unawaited(_showPriceBreakdown()),
                primaryLabel: '立即预订',
                onPrimaryPressed: () => showZToast(context, '提交订单'),
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '单通栏主按钮（Block CTA）' : 'Single Full-Width CTA',
            description: isZh
                ? '仅传 primaryLabel 时自动撑满整行宽度，适合确认与提交页'
                : 'Spans full width when only primaryLabel is provided',
            child: _frame(
              ZBottomBar(
                useSafeArea: false,
                primaryLabel: '确认提交出差申请',
                onPrimaryPressed: () => showZToast(context, '已提交出差申请'),
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '双主次按钮（Full-Width Dual CTA）' : 'Dual CTA',
            description: isZh
                ? '等宽展示次操作与主操作，适用于筛选弹窗或审批底栏'
                : 'Equal-width secondary and primary buttons',
            child: _frame(
              ZBottomBar(
                useSafeArea: false,
                elevated: true,
                secondaryLabel: '重置筛选',
                onSecondaryPressed: () => showZToast(context, '已重置筛选'),
                primaryLabel: '确认选择',
                onPrimaryPressed: () => showZToast(context, '已确认选择'),
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '顶部自定义提示条（tip 插槽）' : 'Custom Tip Banner',
            description: isZh
                ? '除了 tipText 纯文案外，也可通过 tip 插入带图标与标签的政策提示'
                : 'Replace plain tipText with a custom tip widget',
            child: _frame(
              ZBottomBar(
                useSafeArea: false,
                tip: ColoredBox(
                  color: t.primary.withValues(alpha: 0.08),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: ZSpacing.s4,
                      vertical: ZSpacing.s2,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.verified_outlined,
                          size: 16,
                          color: t.primary,
                        ),
                        const SizedBox(width: ZSpacing.s2),
                        Expanded(
                          child: Text(
                            '已启用企业月结协议价，预计节省 ¥65',
                            textHeightBehavior:
                                ZTextStyles.defaultTextHeightBehavior,
                            style: ZTextStyles.caption.copyWith(
                              color: t.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                price: '453',
                priceLabel: '实付',
                primaryLabel: '去支付',
                onPrimaryPressed: () => showZToast(context, '发起支付'),
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '悬浮阴影 vs 顶部分割线' : 'Elevation vs Divider',
            description: isZh
                ? '切换 elevated 与 showDivider 适配浅色列表或地图浮层背景'
                : 'Toggle top shadow and divider border for page contrast',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _frame(
                  ZBottomBar(
                    useSafeArea: false,
                    elevated: _elevated,
                    showDivider: !_elevated,
                    price: '626',
                    priceLabel: '合计',
                    primaryLabel: '继续',
                    onPrimaryPressed: () => showZToast(context, '下一步'),
                  ),
                ),
                const SizedBox(height: ZSpacing.s3),
                Wrap(
                  spacing: ZSpacing.s2,
                  children: [
                    ZFilterChip(
                      label: _elevated ? '当前：悬浮阴影' : '当前：顶部分割线',
                      selected: _elevated,
                      onTap: () => setState(() => _elevated = !_elevated),
                    ),
                  ],
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '加载态与禁用态动态切换' : 'Loading & Disabled',
            description: isZh
                ? '通过下方芯片实时控制主次按钮 loading 与 disabled，并演示 leading/trailing 插槽'
                : 'Toggle loading and disabled states live with interactive chips',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _frame(
                  ZBottomBar(
                    useSafeArea: false,
                    leading: Text(
                      '已选 2 人同行',
                      textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                      style: ZTextStyles.caption.copyWith(
                        color: t.textSecondary,
                      ),
                    ),
                    secondaryLabel: '暂存草稿',
                    secondaryDisabled: _secondaryDisabled,
                    onSecondaryPressed: () => showZToast(context, '已暂存'),
                    primaryLabel: _primaryLoading ? '提交中' : '提交审批',
                    primaryLoading: _primaryLoading,
                    primaryDisabled: _primaryDisabled,
                    onPrimaryPressed: () => showZToast(context, '提交成功'),
                  ),
                ),
                const SizedBox(height: ZSpacing.s3),
                Wrap(
                  spacing: ZSpacing.s2,
                  runSpacing: ZSpacing.s2,
                  children: [
                    ZFilterChip(
                      label: isZh ? '主按钮加载中' : 'Primary Loading',
                      selected: _primaryLoading,
                      onTap: () =>
                          setState(() => _primaryLoading = !_primaryLoading),
                    ),
                    ZFilterChip(
                      label: isZh ? '主按钮禁用' : 'Primary Disabled',
                      selected: _primaryDisabled,
                      onTap: () =>
                          setState(() => _primaryDisabled = !_primaryDisabled),
                    ),
                    ZFilterChip(
                      label: isZh ? '次按钮禁用' : 'Secondary Disabled',
                      selected: _secondaryDisabled,
                      onTap: () => setState(
                        () => _secondaryDisabled = !_secondaryDisabled,
                      ),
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
