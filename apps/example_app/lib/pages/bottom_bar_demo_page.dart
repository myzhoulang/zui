import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// BottomBar 底部操作栏独立演示页。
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
    final isZh = Localizations.localeOf(context).languageCode == 'zh';

    return DemoPageScaffold(
      title: isZh ? 'BottomBar 底部操作栏' : 'BottomBar',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '图标组 + 价格明细 + 主按钮' : 'Icons, Price & Primary CTA',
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
            title: isZh ? '双主次按钮（Full-Width Dual CTA）' : 'Dual CTA',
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
            title: isZh ? '加载态与禁用态' : 'Loading & Disabled',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _frame(
                  ZBottomBar(
                    useSafeArea: false,
                    secondaryLabel: '暂存草稿',
                    secondaryDisabled: _secondaryDisabled,
                    onSecondaryPressed: () => showZToast(context, '已暂存'),
                    primaryLabel: _primaryLoading ? '提交中' : '提交审批',
                    primaryLoading: _primaryLoading,
                    onPrimaryPressed: () => showZToast(context, '提交成功'),
                  ),
                ),
                const SizedBox(height: ZSpacing.s3),
                Wrap(
                  spacing: ZSpacing.s2,
                  children: [
                    ZFilterChip(
                      label: isZh ? '主按钮加载中' : 'Primary Loading',
                      selected: _primaryLoading,
                      onTap: () =>
                          setState(() => _primaryLoading = !_primaryLoading),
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
