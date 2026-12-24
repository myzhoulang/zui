import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// CalendarSheet 日历选择弹窗独立演示页（覆盖单日、区间、跨度限制、禁选、自定义文案及页面内嵌模式）。
class CalendarSheetDemoPage extends StatefulWidget {
  const CalendarSheetDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  State<CalendarSheetDemoPage> createState() => _CalendarSheetDemoPageState();
}

class _CalendarSheetDemoPageState extends State<CalendarSheetDemoPage> {
  DateTime? _singleDate;
  ZCalendarRange? _range;
  ZCalendarRange? _limitedRange;
  DateTime? _workdayDate;
  ZCalendarRange? _labeledRange;
  DateTime? _embeddedDate;

  DateTime get _today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  bool _isWorkday(DateTime d) =>
      d.weekday != DateTime.saturday && d.weekday != DateTime.sunday;

  Widget _card(BuildContext context, Widget child) {
    final t = context.zTokens;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: const BorderRadius.all(Radius.circular(ZRadius.lg)),
      ),
      child: child,
    );
  }

  Future<void> _pickSingle() async {
    final today = _today;
    final result = await ZCalendarSheet.showSingle(
      context: context,
      initialDate: _singleDate ?? today,
      minDate: today,
      maxDate: DateTime(today.year, today.month + 2, today.day),
      dayLabels: {
        today.add(const Duration(days: 2)): '低价',
        today.add(const Duration(days: 5)): '省¥120',
        today.add(const Duration(days: 7)): '推荐',
      },
    );
    if (result != null && mounted) {
      setState(() => _singleDate = result);
      showZToast(context, '已选日期：${_fmt(result)}');
    }
  }

  Future<void> _pickRange() async {
    final today = _today;
    final result = await ZCalendarSheet.showRange(
      context: context,
      initialRange: _range,
      minDate: today,
      maxDate: DateTime(today.year, today.month + 3, today.day),
      startLabel: '出发',
      endLabel: '返程',
    );
    if (result != null && mounted) {
      setState(() => _range = result);
      showZToast(
        context,
        '${_fmt(result.start)} 至 ${result.end.month}-${result.end.day}（${result.nights} 晚）',
      );
    }
  }

  Future<void> _pickLimitedRange() async {
    final today = _today;
    final result = await ZCalendarSheet.showRange(
      context: context,
      initialRange: _limitedRange,
      minDate: today,
      maxDate: DateTime(today.year, today.month + 2, today.day),
      maxRangeDays: 5,
      title: '选择最多 5 晚行程',
    );
    if (result != null && mounted) {
      setState(() => _limitedRange = result);
      showZToast(context, '已选 ${result.nights} 晚');
    }
  }

  Future<void> _pickWorkday() async {
    final today = _today;
    final initial = _workdayDate ??
        (List.generate(7, (i) => today.add(Duration(days: i)))
            .firstWhere(_isWorkday));
    final result = await ZCalendarSheet.showSingle(
      context: context,
      initialDate: initial,
      minDate: today,
      maxDate: DateTime(today.year, today.month + 2, today.day),
      title: '选择工作日（禁选周末）',
      selectableDayPredicate: _isWorkday,
    );
    if (result != null && mounted) {
      setState(() => _workdayDate = result);
      showZToast(context, '已选工作日：${_fmt(result)}');
    }
  }

  Future<void> _pickLabeledRange() async {
    final today = _today;
    final result = await ZCalendarSheet.showRange(
      context: context,
      initialRange: _labeledRange,
      minDate: today,
      maxDate: DateTime(today.year, today.month + 2, today.day),
      title: '酒店入住 / 离店',
      confirmText: '确定入住日期',
      startLabel: '入住',
      endLabel: '离店',
      dayLabels: {
        today.add(const Duration(days: 1)): '¥420',
        today.add(const Duration(days: 2)): '¥388',
        today.add(const Duration(days: 3)): '¥399',
        today.add(const Duration(days: 4)): '满房',
      },
      selectableDayPredicate: (d) => d != today.add(const Duration(days: 4)),
    );
    if (result != null && mounted) {
      setState(() => _labeledRange = result);
      showZToast(context, '共 ${result.nights} 晚');
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    final today = _today;

    return DemoPageScaffold(
      title: isZh ? 'CalendarSheet 日历选择器' : 'CalendarSheet',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '单日选择（带低价角标）' : 'Single Date with Labels',
            description: isZh
                ? '通过 dayLabels 为指定日期附加低价、推荐等副文案角标'
                : 'Attach custom labels such as price hints via dayLabels',
            child: DemoPillTile(
              label: isZh ? '选择出发日期' : 'Pick Departure Date',
              subtitle:
                  _singleDate == null ? '未选择' : '已选：${_fmt(_singleDate!)}',
              onTap: () => unawaited(_pickSingle()),
            ),
          ),
          DemoSection(
            title: isZh ? '区间选择（往返机酒行程）' : 'Date Range',
            description: isZh
                ? '选择起止日期并实时计算晚数，下方卡片同步展示当前区间'
                : 'Select start and end dates with live nights readout',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DemoPillTile(
                  label: isZh ? '选择往返日期' : 'Pick Round-Trip Dates',
                  subtitle: _range == null
                      ? '未选择'
                      : '${_fmt(_range!.start)} → ${_fmt(_range!.end)}（${_range!.nights} 晚）',
                  onTap: () => unawaited(_pickRange()),
                ),
                if (_range != null) ...[
                  const SizedBox(height: ZSpacing.s2),
                  _card(
                    context,
                    Padding(
                      padding: const EdgeInsets.all(ZSpacing.s3),
                      child: Row(
                        children: [
                          const ZTag(
                            label: '已选行程',
                            color: ZTagColor.primary,
                            variant: ZTagVariant.soft,
                            size: ZTagSize.sm,
                          ),
                          const SizedBox(width: ZSpacing.s2),
                          Expanded(
                            child: Text(
                              '${_fmt(_range!.start)} 至 ${_fmt(_range!.end)} · 共 ${_range!.nights} 晚',
                              textHeightBehavior:
                                  ZTextStyles.defaultTextHeightBehavior,
                              style: ZTextStyles.caption.copyWith(
                                color: t.textPrimary,
                              ),
                            ),
                          ),
                          ZBaseButton(
                            label: '清空',
                            size: ZBaseButtonSize.sm,
                            variant: ZBaseButtonVariant.text,
                            autoInsertSpace: false,
                            onPressed: () => setState(() => _range = null),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '最大跨度限制（maxRangeDays）' : 'Max Range Limit',
            description: isZh
                ? '限制最多连续选择 5 晚，超出范围将自动拦截或重置'
                : 'Cap selectable span at 5 nights using maxRangeDays',
            child: DemoPillTile(
              label: isZh ? '选择差旅区间（最多 5 晚）' : 'Pick Trip (Max 5 Nights)',
              subtitle: _limitedRange == null
                  ? '未选择'
                  : '${_fmt(_limitedRange!.start)} → ${_fmt(_limitedRange!.end)}（${_limitedRange!.nights} 晚）',
              onTap: () => unawaited(_pickLimitedRange()),
            ),
          ),
          DemoSection(
            title: isZh ? '禁用特定日期（selectableDayPredicate）' : 'Disabled Dates',
            description: isZh
                ? '禁用周六与周日，仅允许选择工作日办理审批与出差'
                : 'Disable weekends via selectableDayPredicate',
            child: DemoPillTile(
              label: isZh ? '选择工作日' : 'Pick Workday',
              subtitle: _workdayDate == null
                  ? '未选择（周末不可点）'
                  : '已选工作日：${_fmt(_workdayDate!)}',
              onTap: () => unawaited(_pickWorkday()),
            ),
          ),
          DemoSection(
            title: isZh ? '自定义起止角标与房价/满房' : 'Custom Labels & Sold Out',
            description: isZh
                ? '结合 startLabel、endLabel、confirmText 与禁选规则模拟酒店选房'
                : 'Combine custom start/end labels with prices and disabled dates',
            child: DemoPillTile(
              label: isZh ? '选择酒店入住 / 离店' : 'Pick Hotel Stay',
              subtitle: _labeledRange == null
                  ? '未选择（第 4 天设为满房不可选）'
                  : '${_fmt(_labeledRange!.start)} 入住 → ${_fmt(_labeledRange!.end)} 离店',
              onTap: () => unawaited(_pickLabeledRange()),
            ),
          ),
          DemoSection(
            title: isZh ? '页面内嵌模式（声明式组件）' : 'Embedded Inline Mode',
            description: isZh
                ? '无需弹窗，直接把 ZCalendarSheet 放入卡片容器中交互'
                : 'Render ZCalendarSheet directly inside a card without modal',
            child: ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(ZRadius.lg)),
              child: _card(
                context,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        ZSpacing.s4,
                        ZSpacing.s3,
                        ZSpacing.s4,
                        ZSpacing.s1,
                      ),
                      child: Row(
                        children: [
                          Text(
                            isZh ? '内嵌选中：' : 'Selected: ',
                            textHeightBehavior:
                                ZTextStyles.defaultTextHeightBehavior,
                            style: ZTextStyles.caption.copyWith(
                              color: t.textSecondary,
                            ),
                          ),
                          Text(
                            _embeddedDate == null
                                ? '点击下方日期确认'
                                : _fmt(_embeddedDate!),
                            textHeightBehavior:
                                ZTextStyles.defaultTextHeightBehavior,
                            style: ZTextStyles.caption.copyWith(
                              color: t.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 400,
                      child: ZCalendarSheet(
                        mode: ZCalendarSelectionMode.single,
                        initialDate: _embeddedDate ?? today,
                        minDate: today,
                        maxDate:
                            DateTime(today.year, today.month + 1, today.day),
                        confirmText: '确认选中该日',
                        onConfirmSingle: (d) {
                          setState(() => _embeddedDate = d);
                          showZToast(context, '内嵌日历已确认：${_fmt(d)}');
                        },
                      ),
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
