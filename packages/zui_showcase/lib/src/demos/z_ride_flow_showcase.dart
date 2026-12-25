import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../l10n/z_showcase_strings.dart';

/// Shared stage-aware ride-hailing showcase for `CenterPickupPin`,
/// `RideOrderStage`, and `DriverStatusCard`.
///
/// Only renders `DriverStatusCard` once a driver has been assigned
/// (`driverEnRoute`, `driverArrived`, `inTrip`, `arrivedAndPay`), hiding it
/// during `pickingOrigin` and other pre-assignment stages.
class ZRideFlowShowcase extends StatefulWidget {
  const ZRideFlowShowcase({
    super.key,
    this.initialStage = RideOrderStage.pickingOrigin,
    this.header,
  });

  final RideOrderStage initialStage;
  final Widget? header;

  static const Key stageSummaryKey = Key('z_ride_flow_stage_summary');
  static const Key nextStageButtonKey = Key('z_ride_flow_next_stage');

  /// Returns `true` when [stage] has an assigned driver and should display
  /// `DriverStatusCard`.
  static bool isDriverAssignedStage(RideOrderStage stage) => switch (stage) {
        RideOrderStage.pickingOrigin ||
        RideOrderStage.searchingAddress ||
        RideOrderStage.selectingVehicle ||
        RideOrderStage.dispatching =>
          false,
        RideOrderStage.driverEnRoute ||
        RideOrderStage.driverArrived ||
        RideOrderStage.inTrip ||
        RideOrderStage.arrivedAndPay =>
          true,
      };

  @override
  State<ZRideFlowShowcase> createState() => _ZRideFlowShowcaseState();
}

class _ZRideFlowShowcaseState extends State<ZRideFlowShowcase> {
  late RideOrderStage _stage = widget.initialStage;
  bool _isDragging = false;

  void _nextStage() {
    const values = RideOrderStage.values;
    final nextIndex = (values.indexOf(_stage) + 1) % values.length;
    setState(() => _stage = values[nextIndex]);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final s = ZShowcaseStrings.of(context);
    final stageLabel = s.rideStageLabel(_stage);
    final showDriverCard = ZRideFlowShowcase.isDriverAssignedStage(_stage);

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(ZSpacing.s4),
            children: [
              if (widget.header != null) ...[
                widget.header!,
                const SizedBox(height: ZSpacing.s4),
              ],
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
                  title: s.pick('西湖文化广场南门', 'West Lake Square South Gate'),
                  subtitle: s.pick(
                    '推荐上车点 · 步行 40m',
                    'Recommended pickup · 40m walk',
                  ),
                  isDragging: _isDragging,
                ),
              ),
              const SizedBox(height: ZSpacing.s2),
              Align(
                alignment: Alignment.centerLeft,
                child: ZFilterChip(
                  label: s.pick('模拟拖动抬起态', 'Simulate Dragging'),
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
                      label: s.rideStageLabel(stage),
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
                  if (showDriverCard)
                    DriverStatusCard(
                      plateNumber: '浙A·D88296',
                      vehicleDesc: s.pick(
                        '白色 比亚迪汉 EV',
                        'White BYD Han EV',
                      ),
                      driverName: s.pick('陈师傅', 'Driver Chen'),
                      statusHeadline: s.rideStageHeadline(_stage),
                      tagLabel: stageLabel,
                      onCallPressed: () => showZToast(
                        context,
                        s.pick('拨打司机电话', 'Calling driver'),
                      ),
                      onChatPressed: () => showZToast(
                        context,
                        s.pick('打开司机消息', 'Opening driver chat'),
                      ),
                    )
                  else
                    Container(
                      key: ZRideFlowShowcase.stageSummaryKey,
                      padding: const EdgeInsets.all(ZSpacing.s3),
                      decoration: BoxDecoration(
                        color: t.bgPage,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(ZRadius.md),
                        ),
                        border: Border.all(color: t.border, width: 0.5),
                      ),
                      child: Row(
                        children: [
                          ZTag(
                            label: stageLabel,
                            color: ZTagColor.primary,
                            variant: ZTagVariant.soft,
                            size: ZTagSize.sm,
                          ),
                          const SizedBox(width: ZSpacing.s2),
                          Expanded(
                            child: Text(
                              s.rideStageHeadline(_stage),
                              textHeightBehavior:
                                  ZTextStyles.defaultTextHeightBehavior,
                              style: ZTextStyles.caption.copyWith(
                                color: t.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: ZSpacing.s3),
                  ZBaseButton(
                    key: ZRideFlowShowcase.nextStageButtonKey,
                    label: s.pick(
                      '切换下一阶段（$stageLabel →）',
                      'Next Stage ($stageLabel →)',
                    ),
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
    );
  }
}
