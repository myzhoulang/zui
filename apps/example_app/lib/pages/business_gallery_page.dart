import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../routes/app_routes.dart';

class BusinessGalleryPage extends StatefulWidget {
  const BusinessGalleryPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  State<BusinessGalleryPage> createState() => _BusinessGalleryPageState();
}

class _BusinessGalleryPageState extends State<BusinessGalleryPage> {
  RideOrderStage _stage = RideOrderStage.pickingOrigin;
  bool _isDragging = false;

  void _nextStage() {
    const values = RideOrderStage.values;
    final nextIndex = (values.indexOf(_stage) + 1) % values.length;
    setState(() => _stage = values[nextIndex]);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    final isDark = t.brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: t.bgPage,
      appBar: AppBar(
        title: Text(isZh ? '业务组件演示' : 'Business Components'),
        centerTitle: true,
        backgroundColor: t.surface,
        foregroundColor: t.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: isDark
                ? (isZh ? '切换亮色' : 'Light mode')
                : (isZh ? '切换暗色' : 'Dark mode'),
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
            onPressed: () =>
                unawaited(widget.themeController.toggleBrightness()),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(0.5),
          child: ColoredBox(
            color: t.border,
            child: const SizedBox(width: double.infinity, height: 0.5),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(ZSpacing.s4),
              children: [
                ZListTile(
                  title: isZh ? '商旅双品牌业务组件' : 'Travel Feature Components',
                  subtitle: isZh
                      ? '城市选择 / 检索卡 / 行程卡 / 审批卡 / 费用明细 / 隐私弹窗'
                      : 'City picker, search, journey, approval, price & privacy',
                  leading: const Icon(Icons.business_center_outlined),
                  tag: const ZTag(label: 'FIGMA', color: ZTagColor.success),
                  isLink: true,
                  showDivider: true,
                  onTap: () => unawaited(
                    Navigator.of(context).pushNamed(
                      AppRoutes.travelComponents,
                    ),
                  ),
                ),
                ZListTile(
                  title: isZh ? '商旅预订与审批全链路' : 'Travel Booking Flow',
                  subtitle: isZh
                      ? '串联全部 21 个通用组件（筛选/日历/表单/弹窗/时间轴）'
                      : 'End-to-end flow composing ZUI components',
                  leading: const Icon(Icons.route_outlined),
                  tag: const ZTag(label: 'NEW', color: ZTagColor.primary),
                  isLink: true,
                  showDivider: false,
                  onTap: () => unawaited(
                    Navigator.of(context).pushNamed(
                      AppRoutes.travelBookingFlow,
                    ),
                  ),
                ),
                const SizedBox(height: ZSpacing.s4),
                const Text('CenterPickupPin', style: ZTextStyles.section),
                const SizedBox(height: ZSpacing.s3),
                Container(
                  height: 180,
                  decoration: BoxDecoration(
                    color: t.surface,
                    borderRadius: const BorderRadius.all(
                      Radius.circular(ZRadius.lg),
                    ),
                    border: Border.all(color: t.border),
                  ),
                  alignment: Alignment.center,
                  child: CenterPickupPin(
                    title: '西湖文化广场南门',
                    subtitle: '推荐上车点 · 步行 40m',
                    isDragging: _isDragging,
                  ),
                ),
                const SizedBox(height: ZSpacing.s2),
                Align(
                  alignment: Alignment.centerLeft,
                  child: ZFilterChip(
                    label: '模拟拖动抬起态',
                    selected: _isDragging,
                    onTap: () => setState(() => _isDragging = !_isDragging),
                  ),
                ),
                const SizedBox(height: ZSpacing.s6),
                const Text('RideOrderStage', style: ZTextStyles.section),
                const SizedBox(height: ZSpacing.s2),
                Wrap(
                  spacing: ZSpacing.s2,
                  runSpacing: ZSpacing.s2,
                  children: [
                    for (final stage in RideOrderStage.values)
                      ZFilterChip(
                        label: stage.label,
                        selected: _stage == stage,
                        onTap: () => setState(() => _stage = stage),
                      ),
                  ],
                ),
              ],
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(ZRadius.lg),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  ZSpacing.s4,
                  ZSpacing.s2,
                  ZSpacing.s4,
                  ZSpacing.s4,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: t.border,
                          borderRadius: const BorderRadius.all(
                            Radius.circular(ZRadius.pill),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: ZSpacing.s3),
                    DriverStatusCard(
                      plateNumber: '浙A·D88296',
                      vehicleDesc: '白色 比亚迪汉 EV',
                      driverName: '陈师傅',
                      statusHeadline: switch (_stage) {
                        RideOrderStage.driverEnRoute =>
                          '司机距您 1.1km · 预计 3 分钟到达',
                        RideOrderStage.driverArrived => '司机已到达上车点 · 免费等候 02:45',
                        RideOrderStage.inTrip => '正在前往终点 · 预计 14:25 到达',
                        _ => '当前业务态：${_stage.label}',
                      },
                      tagLabel: _stage.label,
                      onCallPressed: () => showZToast(context, '拨打司机电话'),
                      onChatPressed: () => showZToast(context, '打开司机消息'),
                    ),
                    const SizedBox(height: ZSpacing.s3),
                    ZBaseButton(
                      label: '切换下一阶段（${_stage.label} →）',
                      type: ZBaseButtonType.primary,
                      block: true,
                      onPressed: _nextStage,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
