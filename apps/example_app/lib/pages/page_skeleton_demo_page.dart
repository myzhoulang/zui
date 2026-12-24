import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

/// 1A 轻盈密度 + 2B 三端统一按压反馈 端到端商旅页面骨架示例。
class PageSkeletonDemoPage extends StatefulWidget {
  const PageSkeletonDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  State<PageSkeletonDemoPage> createState() => _PageSkeletonDemoPageState();
}

class _PageSkeletonDemoPageState extends State<PageSkeletonDemoPage> {
  final TextEditingController _reasonCtrl =
      TextEditingController(text: '季度客户拜访');
  String _route = '杭州东 → 北京南';
  String _price = '518';

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickRoute() async {
    final next = await ZBottomSheet.showActions<(String, String)>(
      context: context,
      title: '切换出行路线',
      subtitle: '实时匹配企业协议价',
      actions: const [
        ZBottomSheetAction<(String, String)>(
          label: '杭州东 → 北京南',
          subtitle: '推荐 · G20 约 4h32m',
          value: ('杭州东 → 北京南', '518'),
        ),
        ZBottomSheetAction<(String, String)>(
          label: '上海虹桥 → 北京南',
          subtitle: 'G4 约 4h18m',
          value: ('上海虹桥 → 北京南', '598'),
        ),
      ],
    );
    if (next != null && mounted) {
      setState(() {
        _route = next.$1;
        _price = next.$2;
      });
    }
  }

  Future<void> _showPriceSheet() async {
    await ZBottomSheet.show<void>(
      context: context,
      title: '费用明细',
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ZFormRow(label: '行程路线', value: _route),
          ZFormRow(label: '二等座预估', value: '¥$_price'),
          const ZFormRow(
            label: '报销类型',
            value: '企业公对公月结',
            showDivider: false,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final isDark = t.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: t.bgPage,
      appBar: ZAppBar(
        title: '商旅车次预订',
        subtitle: '1A 轻盈密度 · 2B 统一按压反馈',
        actions: [
          ZAppBarAction(
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
            semanticLabel: isDark ? '切换亮色' : '切换暗色',
            onTap: () => unawaited(widget.themeController.toggleBrightness()),
          ),
        ],
      ),
      body: ListView(
        children: [
          ZSearchBar(
            readOnly: true,
            placeholder: '搜索车次、出发/到达站点',
            onTap: () => showZToast(context, '打开车次搜索页'),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(
              horizontal: ZSpacing.s4,
              vertical: ZSpacing.s3,
            ),
            child: Wrap(
              spacing: ZSpacing.s2,
              runSpacing: ZSpacing.s2,
              children: [
                ZTag(
                  label: '差规内',
                  color: ZTagColor.success,
                  icon: Icon(Icons.verified_outlined),
                ),
                ZTag(
                  label: '可退改',
                  color: ZTagColor.primary,
                ),
                ZTag(
                  label: '临近发车',
                  color: ZTagColor.warning,
                  shape: ZTagShape.mark,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZSpacing.s4),
            child: ClipRRect(
              borderRadius: const BorderRadius.all(
                Radius.circular(ZRadius.lg),
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(color: t.surface),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ZFormRow(
                      label: '出行路线',
                      value: _route,
                      required: true,
                      isLink: true,
                      leading: const Icon(Icons.train_outlined),
                      onTap: () => unawaited(_pickRoute()),
                    ),
                    const ZFormRow(
                      label: '乘车人',
                      value: '张三（因公）',
                    ),
                    ZFormRow(
                      label: '出差事由',
                      controller: _reasonCtrl,
                      placeholder: '请输入事由',
                      clearable: true,
                      onChanged: (_) {},
                    ),
                    const ZFormRow(
                      label: '备注说明',
                      layout: ZFormRowLayout.vertical,
                      placeholder: '选填：可补充靠窗/靠过道偏好',
                      maxLines: 2,
                      showDivider: false,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: ZSpacing.s6),
        ],
      ),
      bottomNavigationBar: ZBottomBar(
        tipText: '已自动匹配企业协议价',
        iconActions: [
          ZBottomBarIconAction(
            icon: const Icon(Icons.headset_mic_outlined),
            label: '客服',
            onTap: () => showZToast(context, '联系企业客服'),
          ),
        ],
        price: _price,
        priceLabel: '总价',
        onPriceTap: () => unawaited(_showPriceSheet()),
        primaryLabel: '提交申请',
        onPrimaryPressed: () => showZToast(context, '提交成功：$_route'),
      ),
    );
  }
}
