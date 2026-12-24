import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// CalendarSheet 日历选择弹窗独立演示页。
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

  String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _pickSingle() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final result = await ZCalendarSheet.showSingle(
      context: context,
      initialDate: _singleDate ?? today,
      minDate: today,
      maxDate: DateTime(today.year, today.month + 2, today.day),
      dayLabels: {
        today.add(const Duration(days: 3)): '低价',
        today.add(const Duration(days: 7)): '推荐',
      },
    );
    if (result != null && mounted) {
      setState(() => _singleDate = result);
      showZToast(context, '已选日期：${_fmt(result)}');
    }
  }

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final result = await ZCalendarSheet.showRange(
      context: context,
      initialRange: _range,
      minDate: today,
      maxDate: DateTime(today.year, today.month + 2, today.day),
      maxRangeDays: 14,
      startLabel: '入住',
      endLabel: '离店',
    );
    if (result != null && mounted) {
      setState(() => _range = result);
      showZToast(
        context,
        '${_fmt(result.start)} 至 ${_fmt(result.end)}（${result.nights} 晚）',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isZh = Localizations.localeOf(context).languageCode == 'zh';

    return DemoPageScaffold(
      title: isZh ? 'CalendarSheet 日历选择器' : 'CalendarSheet',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '单日选择（带低价角标）' : 'Single Date',
            child: DemoPillTile(
              label: '选择出发日期',
              subtitle:
                  _singleDate == null ? '未选择' : '已选：${_fmt(_singleDate!)}',
              onTap: () => unawaited(_pickSingle()),
            ),
          ),
          DemoSection(
            title: isZh ? '日期范围选择（酒店入住/离店）' : 'Date Range',
            child: DemoPillTile(
              label: '选择入住与离店日期',
              subtitle: _range == null
                  ? '未选择（最多连续 14 晚）'
                  : '${_fmt(_range!.start)} → ${_fmt(_range!.end)}（${_range!.nights} 晚）',
              onTap: () => unawaited(_pickRange()),
            ),
          ),
        ],
      ),
    );
  }
}
