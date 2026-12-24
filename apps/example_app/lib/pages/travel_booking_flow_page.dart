import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import 'travel_approval_detail_page.dart';

class _TrainItem {
  const _TrainItem({
    required this.trainNo,
    required this.timeRange,
    required this.duration,
    required this.basePrice,
    required this.compliant,
    required this.tagLabel,
  });

  final String trainNo;
  final String timeRange;
  final String duration;
  final int basePrice;
  final bool compliant;
  final String tagLabel;
}

/// 真实商旅火车票预订完整链路页（路线 1）。
/// 串联 `ZAppBar`、`ZSearchBar`、`ZTabs`、`ZNoticeBanner`、`ZFormRow`、`ZCalendarSheet`、
/// `ZSwitch`、`ZRadioGroup`、`ZFilterChip`、`ZSkeletonGroup`、`ZListTile`、`ZTag`、
/// `ZEmptyState`、`ZLoadMore`、`ZCheckbox`、`ZBottomSheet`、`ZDialog` 与 `ZBottomBar`。
class TravelBookingFlowPage extends StatefulWidget {
  const TravelBookingFlowPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  State<TravelBookingFlowPage> createState() => _TravelBookingFlowPageState();
}

class _TravelBookingFlowPageState extends State<TravelBookingFlowPage> {
  static const String _route = '杭州东 → 北京南';
  static const List<_TrainItem> _allTrains = [
    _TrainItem(
      trainNo: 'G20',
      timeRange: '08:00 - 12:32',
      duration: '4h32m',
      basePrice: 538,
      compliant: true,
      tagLabel: '差规内',
    ),
    _TrainItem(
      trainNo: 'G32',
      timeRange: '09:15 - 13:58',
      duration: '4h43m',
      basePrice: 553,
      compliant: true,
      tagLabel: '协议价',
    ),
    _TrainItem(
      trainNo: 'G4',
      timeRange: '11:00 - 15:18',
      duration: '4h18m',
      basePrice: 688,
      compliant: false,
      tagLabel: '超标',
    ),
    _TrainItem(
      trainNo: 'G18',
      timeRange: '14:20 - 18:55',
      duration: '4h35m',
      basePrice: 538,
      compliant: true,
      tagLabel: '差规内',
    ),
  ];

  final TextEditingController _searchCtrl = TextEditingController();
  final TextEditingController _reasonCtrl =
      TextEditingController(text: '季度客户汇报与联调');

  int _tripTab = 0; // 0: 单程, 1: 往返
  bool _showBanner = true;
  bool _policyOnly = true;
  bool _simulateLoading = false;
  bool _agreedPolicy = false;
  String _seatClass = '二等座';
  String _selectedTrainNo = 'G20';
  String _searchQuery = '';
  ZLoadMoreStatus _loadMoreStatus = ZLoadMoreStatus.idle;
  int _visibleCount = 3;

  late DateTime _departDate;
  ZCalendarRange? _roundRange;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _departDate = DateTime(now.year, now.month, now.day + 1);
    _roundRange = ZCalendarRange(
      start: _departDate,
      end: _departDate.add(const Duration(days: 2)),
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  String _fmt(DateTime d) =>
      '${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String get _dateLabel {
    if (_tripTab == 1 && _roundRange != null) {
      return '${_fmt(_roundRange!.start)} 至 ${_fmt(_roundRange!.end)}';
    }
    return _fmt(_departDate);
  }

  int get _seatSurcharge => switch (_seatClass) {
        '一等座' => 366,
        '商务座' => 1210,
        _ => 0,
      };

  List<_TrainItem> get _filteredTrains {
    final q = _searchQuery.trim().toLowerCase();
    return _allTrains.where((item) {
      if (_policyOnly && !item.compliant) return false;
      if (q.isNotEmpty &&
          !item.trainNo.toLowerCase().contains(q) &&
          !item.timeRange.contains(q)) {
        return false;
      }
      return true;
    }).toList();
  }

  _TrainItem get _activeTrain {
    final list = _filteredTrains;
    return list.firstWhere(
      (e) => e.trainNo == _selectedTrainNo,
      orElse: () => list.isNotEmpty ? list.first : _allTrains.first,
    );
  }

  int get _totalPrice {
    final multiplier = _tripTab == 1 ? 2 : 1;
    return (_activeTrain.basePrice + _seatSurcharge) * multiplier;
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final maxDate = DateTime(today.year, today.month + 2, today.day);

    if (_tripTab == 0) {
      final next = await ZCalendarSheet.showSingle(
        context: context,
        initialDate: _departDate,
        minDate: today,
        maxDate: maxDate,
      );
      if (next != null && mounted) {
        setState(() => _departDate = next);
      }
      return;
    }

    final range = await ZCalendarSheet.showRange(
      context: context,
      initialRange: _roundRange,
      minDate: today,
      maxDate: maxDate,
      startLabel: '去程',
      endLabel: '返程',
    );
    if (range != null && mounted) {
      setState(() => _roundRange = range);
    }
  }

  void _handleLoadMore() {
    if (_loadMoreStatus == ZLoadMoreStatus.error) {
      setState(() {
        _visibleCount = _allTrains.length;
        _loadMoreStatus = ZLoadMoreStatus.noMore;
      });
      return;
    }
    setState(() {
      _visibleCount = _allTrains.length;
      _loadMoreStatus = ZLoadMoreStatus.error;
    });
  }

  Future<void> _showPriceBreakdown() async {
    final train = _activeTrain;
    await ZBottomSheet.show<void>(
      context: context,
      title: '费用明细',
      subtitle: '$_route · ${train.trainNo}',
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ZFormRow(label: '基础票价', value: '¥${train.basePrice}'),
          ZFormRow(label: '席别差价（$_seatClass）', value: '¥$_seatSurcharge'),
          ZFormRow(
            label: '行程倍数',
            value: _tripTab == 1 ? '往返 × 2' : '单程 × 1',
          ),
          ZFormRow(
            label: '预估总计',
            value: '¥$_totalPrice',
            showDivider: false,
          ),
        ],
      ),
    );
  }

  Future<void> _submitOrder() async {
    if (!_agreedPolicy) {
      showZToast(context, '请先勾选同意企业差旅政策');
      return;
    }
    final train = _activeTrain;
    final confirmed = await ZDialog.confirm(
      context: context,
      title: '确认提交差旅申请',
      message: '$_route · ${train.trainNo}（$_seatClass）\n预估总价 ¥$_totalPrice',
      confirmText: '提交审批',
      cancelText: '返回修改',
      onBeforeConfirm: () async => true,
    );
    if (!confirmed || !mounted) return;

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TravelApprovalDetailPage(
          themeController: widget.themeController,
          order: TravelOrderSummary(
            route: _route,
            trainNo: train.trainNo,
            seatClass: _seatClass,
            dateLabel: _dateLabel,
            price: _totalPrice,
            reason: _reasonCtrl.text.trim().isEmpty
                ? '因公出差'
                : _reasonCtrl.text.trim(),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final isDark = t.brightness == Brightness.dark;
    final filtered = _filteredTrains;
    final visible = filtered.take(_visibleCount).toList();

    return Scaffold(
      backgroundColor: t.bgPage,
      appBar: ZAppBar(
        title: '商旅车次预订',
        subtitle: _route,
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
          ZTabs(
            activeIndex: _tripTab,
            border: true,
            onChange: (i) => setState(() => _tripTab = i),
            tabs: const [
              ZTabPane(title: '单程'),
              ZTabPane(title: '往返'),
            ],
          ),
          if (_showBanner)
            ZNoticeBanner(
              text: '当前路线支持企业协议价直减，符合差标自动免垫付。',
              tone: ZNoticeBannerTone.warning,
              closable: true,
              onClose: () => setState(() => _showBanner = false),
            ),
          ZSearchBar(
            controller: _searchCtrl,
            placeholder: '筛选车次号（如 G20 / G4）',
            clearable: true,
            onChanged: (v) => setState(() => _searchQuery = v),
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
                      label: _tripTab == 1 ? '往返日期' : '出发日期',
                      value: _dateLabel,
                      required: true,
                      isLink: true,
                      leading: const Icon(Icons.calendar_today_outlined),
                      onTap: () => unawaited(_pickDate()),
                    ),
                    ZFormRow(
                      label: '仅看差规内',
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: ZSwitch(
                          value: _policyOnly,
                          semanticLabel: '仅看差规内',
                          onChanged: (v) => setState(() => _policyOnly = v),
                        ),
                      ),
                    ),
                    ZFormRow(
                      label: '席别偏好',
                      layout: ZFormRowLayout.vertical,
                      child: ZRadioGroup<String>(
                        value: _seatClass,
                        direction: Axis.horizontal,
                        options: const [
                          ZRadioOption(value: '二等座', label: '二等座'),
                          ZRadioOption(value: '一等座', label: '一等座'),
                          ZRadioOption(value: '商务座', label: '商务座'),
                        ],
                        onChanged: (v) => setState(() => _seatClass = v),
                      ),
                    ),
                    ZFormRow(
                      label: '出差事由',
                      controller: _reasonCtrl,
                      clearable: true,
                      placeholder: '请输入事由',
                      showDivider: false,
                      onChanged: (_) {},
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              ZSpacing.s4,
              ZSpacing.s3,
              ZSpacing.s4,
              ZSpacing.s2,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '可选车次（${filtered.length}）',
                    textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                    style: ZTextStyles.section.copyWith(color: t.textPrimary),
                  ),
                ),
                ZFilterChip(
                  label: '模拟加载态',
                  selected: _simulateLoading,
                  onTap: () =>
                      setState(() => _simulateLoading = !_simulateLoading),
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
                child: ZSkeletonGroup(
                  loading: _simulateLoading,
                  preset: ZSkeletonPreset.listItem,
                  count: 2,
                  child: filtered.isEmpty
                      ? ZEmptyState(
                          preset: ZEmptyStatePreset.search,
                          compact: true,
                          description: '当前筛选条件下没有匹配车次',
                          actionLabel: '重置筛选',
                          onActionPressed: () {
                            _searchCtrl.clear();
                            setState(() {
                              _searchQuery = '';
                              _policyOnly = false;
                            });
                          },
                        )
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (var i = 0; i < visible.length; i++)
                              ZListTile(
                                title:
                                    '${visible[i].trainNo}  ${visible[i].timeRange}',
                                subtitle:
                                    '全程 ${visible[i].duration} · $_seatClass',
                                value:
                                    '¥${visible[i].basePrice + _seatSurcharge}',
                                selected:
                                    _activeTrain.trainNo == visible[i].trainNo,
                                tag: ZTag(
                                  label: visible[i].tagLabel,
                                  color: visible[i].compliant
                                      ? ZTagColor.success
                                      : ZTagColor.warning,
                                ),
                                showDivider: i < visible.length - 1,
                                onTap: () => setState(
                                  () => _selectedTrainNo = visible[i].trainNo,
                                ),
                              ),
                            if (filtered.length >= 3)
                              ZLoadMore(
                                status: _loadMoreStatus,
                                onLoadMore: _handleLoadMore,
                                onRetry: _handleLoadMore,
                              ),
                          ],
                        ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              ZSpacing.s4,
              ZSpacing.s3,
              ZSpacing.s4,
              0,
            ),
            child: ZCheckbox(
              value: _agreedPolicy,
              label: '同意企业差旅政策与自动报销授权',
              onChanged: (v) => setState(() => _agreedPolicy = v),
            ),
          ),
        ],
      ),
      bottomNavigationBar: ZBottomBar(
        tipText:
            _activeTrain.compliant ? '当前方案符合企业差旅标准' : '提示：所选车次超出差标，提交后需额外审批',
        price: '$_totalPrice',
        priceLabel: '预估',
        onPriceTap: () => unawaited(_showPriceBreakdown()),
        primaryLabel: '提交申请',
        primaryDisabled: filtered.isEmpty,
        onPrimaryPressed: () => unawaited(_submitOrder()),
      ),
    );
  }
}
