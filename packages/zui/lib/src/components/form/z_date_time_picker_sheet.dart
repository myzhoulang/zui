import 'package:flutter/material.dart';

import '../../core/l10n/z_locale_controller.dart';
import '../feedback/z_bottom_sheet.dart';
import 'z_picker.dart';

/// 日期时间滚轮选择器模式。
enum ZDateTimePickerMode { date, time, dateTime }

/// 跨端日期 / 时间 / 日期时间滚轮选择器（复用 [ZPicker] 与 [showZBottomSheet]）。
/// 自动处理闰年大小月、边界年月/日期/小时/分钟联动与 `minuteStep` 分钟步进。
class ZDateTimePickerSheet extends StatefulWidget {
  const ZDateTimePickerSheet({
    super.key,
    this.mode = ZDateTimePickerMode.date,
    this.initialDateTime,
    this.minDate,
    this.maxDate,
    this.minuteStep = 1,
    this.onChanged,
    this.visibleItemCount,
  }) : assert(minuteStep >= 1 && minuteStep <= 60);

  final ZDateTimePickerMode mode;
  final DateTime? initialDateTime;
  final DateTime? minDate;
  final DateTime? maxDate;
  final int minuteStep;
  final ValueChanged<DateTime>? onChanged;
  final int? visibleItemCount;

  static DateTime _defaultMinDate() => DateTime(1970, 1, 1);
  static DateTime _defaultMaxDate() => DateTime(2100, 12, 31, 23, 59);

  /// 弹出日期滚轮选择器（年 / 月 / 日）。
  static Future<DateTime?> showDate({
    required BuildContext context,
    DateTime? initialDate,
    DateTime? minDate,
    DateTime? maxDate,
    String? title,
    String? subtitle,
    String? cancelText,
    String? confirmText,
    bool barrierDismissible = true,
    bool enableDrag = true,
    bool useRootNavigator = false,
  }) {
    final l10n = context.zL10n;
    final effectiveMin = _stripTime(minDate ?? _defaultMinDate());
    final effectiveMax = _stripTime(maxDate ?? _defaultMaxDate());
    var current = _clampDateTime(
      _stripTime(initialDate ?? DateTime.now()),
      effectiveMin,
      effectiveMax,
      minuteStep: 1,
    );
    BuildContext? sheetContext;

    return showZBottomSheet<DateTime>(
      context: context,
      title: title ?? l10n.pickerSelectDate,
      subtitle: subtitle,
      cancelText: cancelText ?? l10n.actionCancel,
      confirmText: confirmText ?? l10n.actionConfirm,
      showDragHandle: false,
      showHeaderDivider: true,
      showCloseButton: false,
      barrierDismissible: barrierDismissible,
      enableDrag: enableDrag,
      useRootNavigator: useRootNavigator,
      onConfirm: () {
        final ctx = sheetContext;
        if (ctx == null || !ctx.mounted) return;
        Navigator.of(ctx).pop<DateTime>(_stripTime(current));
      },
      builder: (ctx) {
        sheetContext = ctx;
        return ZDateTimePickerSheet(
          mode: ZDateTimePickerMode.date,
          initialDateTime: current,
          minDate: effectiveMin,
          maxDate: effectiveMax,
          onChanged: (next) => current = next,
        );
      },
    );
  }

  /// 弹出时间滚轮选择器（时 / 分）。
  static Future<TimeOfDay?> showTime({
    required BuildContext context,
    TimeOfDay? initialTime,
    TimeOfDay? minTime,
    TimeOfDay? maxTime,
    int minuteStep = 1,
    String? title,
    String? subtitle,
    String? cancelText,
    String? confirmText,
    bool barrierDismissible = true,
    bool enableDrag = true,
    bool useRootNavigator = false,
  }) {
    final l10n = context.zL10n;
    final anchor = DateTime(2000, 1, 1);
    final effectiveMin = DateTime(
      anchor.year,
      anchor.month,
      anchor.day,
      minTime?.hour ?? 0,
      minTime?.minute ?? 0,
    );
    final effectiveMax = DateTime(
      anchor.year,
      anchor.month,
      anchor.day,
      maxTime?.hour ?? 23,
      maxTime?.minute ?? 59,
    );
    final init = initialTime ?? const TimeOfDay(hour: 9, minute: 0);
    var current = _clampDateTime(
      DateTime(anchor.year, anchor.month, anchor.day, init.hour, init.minute),
      effectiveMin,
      effectiveMax,
      minuteStep: minuteStep,
    );
    BuildContext? sheetContext;

    return showZBottomSheet<TimeOfDay>(
      context: context,
      title: title ?? l10n.pickerSelectTime,
      subtitle: subtitle,
      cancelText: cancelText ?? l10n.actionCancel,
      confirmText: confirmText ?? l10n.actionConfirm,
      showDragHandle: false,
      showHeaderDivider: true,
      showCloseButton: false,
      barrierDismissible: barrierDismissible,
      enableDrag: enableDrag,
      useRootNavigator: useRootNavigator,
      onConfirm: () {
        final ctx = sheetContext;
        if (ctx == null || !ctx.mounted) return;
        Navigator.of(ctx).pop<TimeOfDay>(
          TimeOfDay(hour: current.hour, minute: current.minute),
        );
      },
      builder: (ctx) {
        sheetContext = ctx;
        return ZDateTimePickerSheet(
          mode: ZDateTimePickerMode.time,
          initialDateTime: current,
          minDate: effectiveMin,
          maxDate: effectiveMax,
          minuteStep: minuteStep,
          onChanged: (next) => current = next,
        );
      },
    );
  }

  /// 弹出日期时间滚轮选择器（年 / 月 / 日 / 时 / 分）。
  static Future<DateTime?> showDateTime({
    required BuildContext context,
    DateTime? initialDateTime,
    DateTime? minDate,
    DateTime? maxDate,
    int minuteStep = 1,
    String? title,
    String? subtitle,
    String? cancelText,
    String? confirmText,
    bool barrierDismissible = true,
    bool enableDrag = true,
    bool useRootNavigator = false,
  }) {
    final l10n = context.zL10n;
    final effectiveMin = _stripSeconds(minDate ?? _defaultMinDate());
    final effectiveMax = _stripSeconds(maxDate ?? _defaultMaxDate());
    var current = _clampDateTime(
      _stripSeconds(initialDateTime ?? DateTime.now()),
      effectiveMin,
      effectiveMax,
      minuteStep: minuteStep,
    );
    BuildContext? sheetContext;

    return showZBottomSheet<DateTime>(
      context: context,
      title: title ?? l10n.pickerSelectDateTime,
      subtitle: subtitle,
      cancelText: cancelText ?? l10n.actionCancel,
      confirmText: confirmText ?? l10n.actionConfirm,
      showDragHandle: false,
      showHeaderDivider: true,
      showCloseButton: false,
      barrierDismissible: barrierDismissible,
      enableDrag: enableDrag,
      useRootNavigator: useRootNavigator,
      onConfirm: () {
        final ctx = sheetContext;
        if (ctx == null || !ctx.mounted) return;
        Navigator.of(ctx).pop<DateTime>(current);
      },
      builder: (ctx) {
        sheetContext = ctx;
        return ZDateTimePickerSheet(
          mode: ZDateTimePickerMode.dateTime,
          initialDateTime: current,
          minDate: effectiveMin,
          maxDate: effectiveMax,
          minuteStep: minuteStep,
          onChanged: (next) => current = next,
        );
      },
    );
  }

  @override
  State<ZDateTimePickerSheet> createState() => _ZDateTimePickerSheetState();
}

DateTime _stripTime(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime _stripSeconds(DateTime d) =>
    DateTime(d.year, d.month, d.day, d.hour, d.minute);

List<int> _buildMinuteValues(int minM, int maxM, int step) {
  final values = <int>[];
  for (var m = 0; m < 60; m += step) {
    if (m >= minM && m <= maxM) {
      values.add(m);
    }
  }
  if (values.isEmpty) {
    values.add(minM.clamp(0, 59));
  }
  return values;
}

int _nearestValue(List<int> values, int target) {
  if (values.isEmpty) return target;
  var best = values.first;
  var bestDiff = (target - best).abs();
  for (final v in values.skip(1)) {
    final diff = (target - v).abs();
    if (diff < bestDiff) {
      best = v;
      bestDiff = diff;
    }
  }
  return best;
}

DateTime _clampDateTime(
  DateTime value,
  DateTime minDate,
  DateTime maxDate, {
  required int minuteStep,
}) {
  var clamped = value;
  if (clamped.isBefore(minDate)) {
    clamped = minDate;
  } else if (clamped.isAfter(maxDate)) {
    clamped = maxDate;
  }

  final isMinHour = clamped.year == minDate.year &&
      clamped.month == minDate.month &&
      clamped.day == minDate.day &&
      clamped.hour == minDate.hour;
  final isMaxHour = clamped.year == maxDate.year &&
      clamped.month == maxDate.month &&
      clamped.day == maxDate.day &&
      clamped.hour == maxDate.hour;
  final minM = isMinHour ? minDate.minute : 0;
  final maxM = isMaxHour ? maxDate.minute : 59;
  final minutes = _buildMinuteValues(minM, maxM, minuteStep);
  final alignedMinute = _nearestValue(minutes, clamped.minute);

  return DateTime(
    clamped.year,
    clamped.month,
    clamped.day,
    clamped.hour,
    alignedMinute,
  );
}

class _ZDateTimePickerSheetState extends State<ZDateTimePickerSheet> {
  late DateTime _minDate;
  late DateTime _maxDate;
  late DateTime _current;

  @override
  void initState() {
    super.initState();
    _syncBounds(resetCurrent: true);
  }

  @override
  void didUpdateWidget(ZDateTimePickerSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.minDate != widget.minDate ||
        oldWidget.maxDate != widget.maxDate ||
        oldWidget.minuteStep != widget.minuteStep ||
        oldWidget.mode != widget.mode) {
      _syncBounds(resetCurrent: false);
    }
  }

  void _syncBounds({required bool resetCurrent}) {
    final rawMin = widget.minDate ?? ZDateTimePickerSheet._defaultMinDate();
    final rawMax = widget.maxDate ?? ZDateTimePickerSheet._defaultMaxDate();
    _minDate = widget.mode == ZDateTimePickerMode.date
        ? _stripTime(rawMin)
        : _stripSeconds(rawMin);
    _maxDate = widget.mode == ZDateTimePickerMode.date
        ? _stripTime(rawMax)
        : _stripSeconds(rawMax);
    if (_maxDate.isBefore(_minDate)) {
      _maxDate = _minDate;
    }
    final seed =
        resetCurrent ? (widget.initialDateTime ?? DateTime.now()) : _current;
    _current = _clampDateTime(
      widget.mode == ZDateTimePickerMode.date
          ? _stripTime(seed)
          : _stripSeconds(seed),
      _minDate,
      _maxDate,
      minuteStep: widget.minuteStep,
    );
  }

  List<int> _years() => <int>[
        for (var y = _minDate.year; y <= _maxDate.year; y++) y,
      ];

  List<int> _months(int year) {
    final start = year == _minDate.year ? _minDate.month : 1;
    final end = year == _maxDate.year ? _maxDate.month : 12;
    return <int>[for (var m = start; m <= end; m++) m];
  }

  List<int> _days(int year, int month) {
    final maxInMonth = DateUtils.getDaysInMonth(year, month);
    final start =
        (year == _minDate.year && month == _minDate.month) ? _minDate.day : 1;
    final end = (year == _maxDate.year && month == _maxDate.month)
        ? _maxDate.day.clamp(1, maxInMonth)
        : maxInMonth;
    return <int>[for (var d = start; d <= end; d++) d];
  }

  List<int> _hours(int year, int month, int day) {
    final start = (year == _minDate.year &&
            month == _minDate.month &&
            day == _minDate.day)
        ? _minDate.hour
        : 0;
    final end = (year == _maxDate.year &&
            month == _maxDate.month &&
            day == _maxDate.day)
        ? _maxDate.hour
        : 23;
    return <int>[for (var h = start; h <= end; h++) h];
  }

  List<int> _minutes(int year, int month, int day, int hour) {
    final start = (year == _minDate.year &&
            month == _minDate.month &&
            day == _minDate.day &&
            hour == _minDate.hour)
        ? _minDate.minute
        : 0;
    final end = (year == _maxDate.year &&
            month == _maxDate.month &&
            day == _maxDate.day &&
            hour == _maxDate.hour)
        ? _maxDate.minute
        : 59;
    return _buildMinuteValues(start, end, widget.minuteStep);
  }

  void _handleChanged(List<int> indices) {
    var year = _current.year;
    var month = _current.month;
    var day = _current.day;
    var hour = _current.hour;
    var minute = _current.minute;

    final years = _years();
    if (widget.mode == ZDateTimePickerMode.date) {
      if (indices.length < 3) return;
      year = years[indices[0].clamp(0, years.length - 1)];
      final months = _months(year);
      month = months[indices[1].clamp(0, months.length - 1)];
      final days = _days(year, month);
      day = days[indices[2].clamp(0, days.length - 1)];
      hour = 0;
      minute = 0;
    } else if (widget.mode == ZDateTimePickerMode.time) {
      if (indices.length < 2) return;
      final hours = _hours(year, month, day);
      hour = hours[indices[0].clamp(0, hours.length - 1)];
      final minutes = _minutes(year, month, day, hour);
      minute = minutes[indices[1].clamp(0, minutes.length - 1)];
    } else {
      if (indices.length < 5) return;
      year = years[indices[0].clamp(0, years.length - 1)];
      final months = _months(year);
      month = months[indices[1].clamp(0, months.length - 1)];
      final days = _days(year, month);
      day = days[indices[2].clamp(0, days.length - 1)];
      final hours = _hours(year, month, day);
      hour = hours[indices[3].clamp(0, hours.length - 1)];
      final minutes = _minutes(year, month, day, hour);
      minute = minutes[indices[4].clamp(0, minutes.length - 1)];
    }

    final next = _clampDateTime(
      DateTime(year, month, day, hour, minute),
      _minDate,
      _maxDate,
      minuteStep: widget.minuteStep,
    );
    if (next == _current) return;
    setState(() => _current = next);
    widget.onChanged?.call(next);
  }

  String _pad2(int v) => v.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final l10n = context.zL10n;
    final years = _years();
    final months = _months(_current.year);
    final days = _days(_current.year, _current.month);
    final hours = _hours(_current.year, _current.month, _current.day);
    final minutes =
        _minutes(_current.year, _current.month, _current.day, _current.hour);

    final columns = <ZPickerColumn<int>>[];
    final selectedIndices = <int>[];

    if (widget.mode != ZDateTimePickerMode.time) {
      columns.add(
        ZPickerColumn<int>(
          flex: widget.mode == ZDateTimePickerMode.dateTime ? 4 : 1,
          options: [
            for (final y in years)
              ZPickerOption<int>(value: y, label: '$y${l10n.pickerYearUnit}'),
          ],
        ),
      );
      selectedIndices
          .add(years.indexOf(_current.year).clamp(0, years.length - 1));

      columns.add(
        ZPickerColumn<int>(
          flex: widget.mode == ZDateTimePickerMode.dateTime ? 3 : 1,
          options: [
            for (final m in months)
              ZPickerOption<int>(
                value: m,
                label: '${_pad2(m)}${l10n.pickerMonthUnit}',
              ),
          ],
        ),
      );
      selectedIndices
          .add(months.indexOf(_current.month).clamp(0, months.length - 1));

      columns.add(
        ZPickerColumn<int>(
          flex: widget.mode == ZDateTimePickerMode.dateTime ? 3 : 1,
          options: [
            for (final d in days)
              ZPickerOption<int>(
                value: d,
                label: '${_pad2(d)}${l10n.pickerDayUnit}',
              ),
          ],
        ),
      );
      selectedIndices.add(days.indexOf(_current.day).clamp(0, days.length - 1));
    }

    if (widget.mode != ZDateTimePickerMode.date) {
      columns.add(
        ZPickerColumn<int>(
          flex: widget.mode == ZDateTimePickerMode.dateTime ? 3 : 1,
          options: [
            for (final h in hours)
              ZPickerOption<int>(
                value: h,
                label: '${_pad2(h)}${l10n.pickerHourUnit}',
              ),
          ],
        ),
      );
      selectedIndices
          .add(hours.indexOf(_current.hour).clamp(0, hours.length - 1));

      columns.add(
        ZPickerColumn<int>(
          flex: widget.mode == ZDateTimePickerMode.dateTime ? 3 : 1,
          options: [
            for (final min in minutes)
              ZPickerOption<int>(
                value: min,
                label: '${_pad2(min)}${l10n.pickerMinuteUnit}',
              ),
          ],
        ),
      );
      selectedIndices
          .add(minutes.indexOf(_current.minute).clamp(0, minutes.length - 1));
    }

    return ZPicker<int>(
      columns: columns,
      selectedIndices: selectedIndices,
      visibleItemCount: widget.visibleItemCount,
      onChanged: _handleChanged,
    );
  }
}
