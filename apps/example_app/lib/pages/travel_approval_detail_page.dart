import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

/// 审批详情页入参（由预订页提交后传递）。
class TravelOrderSummary {
  const TravelOrderSummary({
    required this.route,
    required this.trainNo,
    required this.seatClass,
    required this.dateLabel,
    required this.price,
    required this.reason,
  });

  final String route;
  final String trainNo;
  final String seatClass;
  final String dateLabel;
  final int price;
  final String reason;
}

/// 真实商旅审批详情页：串联 `ZAppBar`、`ZNoticeBanner`、`ZStepTimeline`、`ZListTile`、
/// `ZBottomSheet.showActions` 与危险 `ZDialog.confirm`。
class TravelApprovalDetailPage extends StatefulWidget {
  const TravelApprovalDetailPage({
    super.key,
    required this.order,
    required this.themeController,
  });

  final TravelOrderSummary order;
  final ZThemeController themeController;

  @override
  State<TravelApprovalDetailPage> createState() =>
      _TravelApprovalDetailPageState();
}

class _TravelApprovalDetailPageState extends State<TravelApprovalDetailPage> {
  bool _cancelled = false;
  late String _trainNo = widget.order.trainNo;

  Future<void> _openRescheduleSheet() async {
    final next = await ZBottomSheet.showActions<String>(
      context: context,
      title: '改签车次',
      subtitle: '发车前 2 小时内支持免手续费改签一次',
      actions: const [
        ZBottomSheetAction<String>(
          label: 'G20 · 08:00 出发',
          subtitle: '推荐 · 余票充足',
          value: 'G20',
        ),
        ZBottomSheetAction<String>(
          label: 'G22 · 10:30 出发',
          subtitle: '余票紧张',
          value: 'G22',
        ),
      ],
    );
    if (next != null && mounted) {
      setState(() => _trainNo = next);
      showZToast(context, '已改签至 $next');
    }
  }

  Future<void> _confirmCancel() async {
    final confirmed = await ZDialog.confirm(
      context: context,
      title: '取消订单',
      message: '取消后已锁定席位将自动释放，且审批单状态变更为已取消。',
      danger: true,
      icon: const Icon(Icons.warning_amber_rounded),
      confirmText: '确认取消',
      cancelText: '再想想',
    );
    if (confirmed && mounted) {
      setState(() => _cancelled = true);
      showZToast(context, '订单已取消');
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final isDark = t.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: t.bgPage,
      appBar: ZAppBar(
        title: '审批进度详情',
        subtitle: '$_trainNo · ${widget.order.route}',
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
        padding: const EdgeInsets.only(bottom: ZSpacing.s6),
        children: [
          ZNoticeBanner(
            text: _cancelled ? '该行程已取消，席位已释放，无需继续审批。' : '出差申请已提交，当前正在等待直属主管审批。',
            tone: _cancelled
                ? ZNoticeBannerTone.danger
                : ZNoticeBannerTone.success,
          ),
          const SizedBox(height: ZSpacing.s3),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZSpacing.s4),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: const BorderRadius.all(
                  Radius.circular(ZRadius.lg),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(ZSpacing.s4),
                child: ZStepTimeline(
                  direction: ZStepTimelineDirection.horizontal,
                  currentStep: _cancelled ? 1 : 1,
                  steps: [
                    const ZStepItem(title: '提交申请'),
                    ZStepItem(
                      title: _cancelled ? '已取消' : '主管审批',
                      status: _cancelled ? ZStepStatus.error : null,
                    ),
                    const ZStepItem(title: '自动出票'),
                    const ZStepItem(title: '行程完成'),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: ZSpacing.s3),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZSpacing.s4),
            child: ClipRRect(
              borderRadius: const BorderRadius.all(
                Radius.circular(ZRadius.lg),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ZListTile(
                    title: widget.order.route,
                    subtitle: '${widget.order.dateLabel} · $_trainNo',
                    value: '¥${widget.order.price}',
                    tag: ZTag(
                      label: _cancelled ? '已取消' : '审批中',
                      color: _cancelled ? ZTagColor.danger : ZTagColor.primary,
                    ),
                  ),
                  ZListTile(
                    title: '席别与结算',
                    value: '${widget.order.seatClass} · 因公月结',
                  ),
                  ZListTile(
                    title: '出差事由',
                    subtitle: widget.order.reason,
                    showDivider: false,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: ZSpacing.s3),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZSpacing.s4),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: const BorderRadius.all(
                  Radius.circular(ZRadius.lg),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(ZSpacing.s4),
                child: ZStepTimeline(
                  currentStep: 1,
                  steps: [
                    const ZStepItem(
                      title: '员工已提交出差申请',
                      subtitle: '系统已自动完成差标校验',
                      time: '09:30',
                    ),
                    ZStepItem(
                      title: _cancelled ? '申请人已取消订单' : '等待直属主管审批',
                      subtitle: _cancelled ? '席位已释放，可重新发起预订' : '预计 30 分钟内完成确认',
                      time: '09:31',
                      status: _cancelled ? ZStepStatus.error : null,
                    ),
                    const ZStepItem(
                      title: '自动出票并同步电子发票',
                      subtitle: '审批通过后立即执行',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: ZBottomBar(
        secondaryLabel: '改签',
        secondaryDisabled: _cancelled,
        onSecondaryPressed: () => unawaited(_openRescheduleSheet()),
        primaryLabel: _cancelled ? '已取消' : '取消订单',
        primaryDisabled: _cancelled,
        onPrimaryPressed: () => unawaited(_confirmCancel()),
      ),
    );
  }
}
