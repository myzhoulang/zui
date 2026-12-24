import 'package:flutter/material.dart';

import '../../../l10n/generated/z_localizations.dart';
import '../../core/l10n/z_locale_controller.dart';
import '../../core/theme/theme.dart';
import '../../internal/z_pressable.dart';
import '../basic/z_base_button.dart';
import '../feedback/z_bottom_sheet.dart';

/// 日历选择模式。
enum ZCalendarSelectionMode { single, range }

/// 日期范围值对象。
@immutable
class ZCalendarRange {
  ZCalendarRange({
    required DateTime start,
    required DateTime end,
  })  : start = _normalizeDate(start),
        end = _normalizeDate(end);

  final DateTime start;
  final DateTime end;

  int get nights => end.difference(start).inDays;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ZCalendarRange && other.start == start && other.end == end;
  }

  @override
  int get hashCode => Object.hash(start, end);
}

DateTime _normalizeDate(DateTime d) => DateTime(d.year, d.month, d.day);

/// 跨端通用日历选择器（基于 [showZBottomSheet] 自研弹层 + 2B 统一按压反馈）。
/// 支持单日选择与起止日期区间选择，内置多语言星期栏、禁选规则、日期副文案与 ≥ 44×44 日期热区。
/// 仅引用组件层 tokens（`context.zTokens.calendarSheet`）。
class ZCalendarSheet extends StatefulWidget {
  const ZCalendarSheet({
    super.key,
    this.mode = ZCalendarSelectionMode.single,
    this.initialDate,
    this.initialRange,
    this.minDate,
    this.maxDate,
    this.confirmText,
    this.startLabel,
    this.endLabel,
    this.dayLabels,
    this.selectableDayPredicate,
    this.maxRangeDays,
    this.onConfirmSingle,
    this.onConfirmRange,
  });

  final ZCalendarSelectionMode mode;
  final DateTime? initialDate;
  final ZCalendarRange? initialRange;
  final DateTime? minDate;
  final DateTime? maxDate;
  final String? confirmText;
  final String? startLabel;
  final String? endLabel;
  final Map<DateTime, String>? dayLabels;
  final bool Function(DateTime date)? selectableDayPredicate;
  final int? maxRangeDays;
  final ValueChanged<DateTime>? onConfirmSingle;
  final ValueChanged<ZCalendarRange>? onConfirmRange;

  static const Key confirmButtonKey =
      ValueKey<String>('z_calendar_confirm_button');

  static Key dayKey(DateTime date) => ValueKey<String>(
        'z_calendar_day_${date.year}_${date.month}_${date.day}',
      );

  /// 弹出单日选择日历。
  static Future<DateTime?> showSingle({
    required BuildContext context,
    DateTime? initialDate,
    DateTime? minDate,
    DateTime? maxDate,
    String? title,
    String? confirmText,
    Map<DateTime, String>? dayLabels,
    bool Function(DateTime date)? selectableDayPredicate,
    bool barrierDismissible = true,
    bool enableDrag = true,
  }) {
    final effectiveTitle = title ?? context.zL10n.calendarSelectDate;
    return showZBottomSheet<DateTime>(
      context: context,
      title: effectiveTitle,
      barrierDismissible: barrierDismissible,
      enableDrag: enableDrag,
      maxHeightFactor: 0.85,
      builder: (sheetContext) => ZCalendarSheet(
        mode: ZCalendarSelectionMode.single,
        initialDate: initialDate,
        minDate: minDate,
        maxDate: maxDate,
        confirmText: confirmText,
        dayLabels: dayLabels,
        selectableDayPredicate: selectableDayPredicate,
        onConfirmSingle: (date) =>
            Navigator.of(sheetContext).pop<DateTime>(date),
      ),
    );
  }

  /// 弹出日期范围选择日历。
  static Future<ZCalendarRange?> showRange({
    required BuildContext context,
    ZCalendarRange? initialRange,
    DateTime? minDate,
    DateTime? maxDate,
    String? title,
    String? confirmText,
    String? startLabel,
    String? endLabel,
    Map<DateTime, String>? dayLabels,
    bool Function(DateTime date)? selectableDayPredicate,
    int? maxRangeDays,
    bool barrierDismissible = true,
    bool enableDrag = true,
  }) {
    final effectiveTitle = title ?? context.zL10n.calendarRangeSelectPrompt;
    return showZBottomSheet<ZCalendarRange>(
      context: context,
      title: effectiveTitle,
      barrierDismissible: barrierDismissible,
      enableDrag: enableDrag,
      maxHeightFactor: 0.85,
      builder: (sheetContext) => ZCalendarSheet(
        mode: ZCalendarSelectionMode.range,
        initialRange: initialRange,
        minDate: minDate,
        maxDate: maxDate,
        confirmText: confirmText,
        startLabel: startLabel,
        endLabel: endLabel,
        dayLabels: dayLabels,
        selectableDayPredicate: selectableDayPredicate,
        maxRangeDays: maxRangeDays,
        onConfirmRange: (range) =>
            Navigator.of(sheetContext).pop<ZCalendarRange>(range),
      ),
    );
  }

  @override
  State<ZCalendarSheet> createState() => _ZCalendarSheetState();
}

class _ZCalendarSheetState extends State<ZCalendarSheet> {
  late final DateTime _today;
  late final DateTime _minDate;
  late final DateTime _maxDate;
  late final List<DateTime> _months;
  late final Map<DateTime, String> _normalizedLabels;

  DateTime? _selectedDate;
  DateTime? _rangeStart;
  DateTime? _rangeEnd;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _today = _normalizeDate(now);
    _minDate =
        widget.minDate != null ? _normalizeDate(widget.minDate!) : _today;
    _maxDate = widget.maxDate != null
        ? _normalizeDate(widget.maxDate!)
        : DateTime(_today.year, _today.month + 3, _today.day);

    _normalizedLabels = {
      if (widget.dayLabels != null)
        for (final entry in widget.dayLabels!.entries)
          _normalizeDate(entry.key): entry.value,
    };

    if (widget.mode == ZCalendarSelectionMode.single) {
      _selectedDate = widget.initialDate != null
          ? _normalizeDate(widget.initialDate!)
          : null;
    } else if (widget.initialRange != null) {
      _rangeStart = widget.initialRange!.start;
      _rangeEnd = widget.initialRange!.end;
    }

    _months = _buildMonthList(_minDate, _maxDate);
  }

  List<DateTime> _buildMonthList(DateTime min, DateTime max) {
    final list = <DateTime>[];
    var current = DateTime(min.year, min.month);
    final end = DateTime(max.year, max.month);
    while (!current.isAfter(end)) {
      list.add(current);
      current = DateTime(current.year, current.month + 1);
    }
    return list;
  }

  bool _isDisabled(DateTime day) {
    if (day.isBefore(_minDate) || day.isAfter(_maxDate)) return true;
    if (widget.selectableDayPredicate != null &&
        !widget.selectableDayPredicate!(day)) {
      return true;
    }
    if (widget.mode == ZCalendarSelectionMode.range &&
        _rangeStart != null &&
        _rangeEnd == null &&
        widget.maxRangeDays != null &&
        day.isAfter(_rangeStart!)) {
      final diff = day.difference(_rangeStart!).inDays;
      if (diff > widget.maxRangeDays!) return true;
    }
    return false;
  }

  void _onDayTap(DateTime day) {
    if (widget.mode == ZCalendarSelectionMode.single) {
      setState(() => _selectedDate = day);
      return;
    }

    setState(() {
      if (_rangeStart == null || _rangeEnd != null) {
        _rangeStart = day;
        _rangeEnd = null;
      } else if (day.isBefore(_rangeStart!) || day == _rangeStart) {
        _rangeStart = day;
        _rangeEnd = null;
      } else {
        _rangeEnd = day;
      }
    });
  }

  bool get _canConfirm {
    if (widget.mode == ZCalendarSelectionMode.single) {
      return _selectedDate != null;
    }
    return _rangeStart != null && _rangeEnd != null;
  }

  void _handleConfirm() {
    if (!_canConfirm) return;
    if (widget.mode == ZCalendarSelectionMode.single) {
      widget.onConfirmSingle?.call(_selectedDate!);
    } else {
      widget.onConfirmRange?.call(
        ZCalendarRange(start: _rangeStart!, end: _rangeEnd!),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.calendarSheet;
    final l10n = context.zL10n;
    final weekdays = l10n.calendarWeekdays.split(',');
    final effectiveConfirmText = widget.confirmText ?? l10n.actionConfirm;
    final effectiveStartLabel = widget.startLabel ?? l10n.calendarStart;
    final effectiveEndLabel = widget.endLabel ?? l10n.calendarEnd;

    return ColoredBox(
      color: t.bg,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: t.weekdayHeight,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: t.paddingH),
              child: Row(
                children: [
                  for (final label in weekdays)
                    Expanded(
                      child: Center(
                        child: Text(
                          label,
                          textHeightBehavior:
                              ZTextStyles.defaultTextHeightBehavior,
                          style: ZTextStyles.caption.copyWith(
                            color: t.weekdayTextColor,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          SizedBox(height: 1, child: ColoredBox(color: t.dividerColor)),
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                t.paddingH,
                ZSpacing.s3,
                t.paddingH,
                ZSpacing.s4,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < _months.length; i++) ...[
                    if (i > 0) SizedBox(height: t.monthGap),
                    _buildMonthSection(
                      t: t,
                      l10n: l10n,
                      month: _months[i],
                      startLabel: effectiveStartLabel,
                      endLabel: effectiveEndLabel,
                    ),
                  ],
                ],
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: t.bg,
              border: Border(
                top: BorderSide(color: t.dividerColor, width: 1),
              ),
              boxShadow: [
                BoxShadow(
                  color: t.dividerColor.withValues(alpha: 0.65),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: ZSpacing.s4,
                vertical: ZSpacing.s3,
              ),
              child: ZBaseButton(
                key: ZCalendarSheet.confirmButtonKey,
                label: effectiveConfirmText,
                type: ZBaseButtonType.primary,
                size: ZBaseButtonSize.lg,
                shape: ZBaseButtonShape.round,
                block: true,
                disabled: !_canConfirm,
                onPressed: _canConfirm ? _handleConfirm : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthSection({
    required ZCalendarSheetTokens t,
    required ZLocalizations l10n,
    required DateTime month,
    required String startLabel,
    required String endLabel,
  }) {
    final daysInMonth = DateUtils.getDaysInMonth(month.year, month.month);
    final firstWeekday = DateTime(month.year, month.month, 1).weekday % 7;
    final totalCells = firstWeekday + daysInMonth;
    final rowCount = (totalCells / 7).ceil();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ZSpacing.s2,
            vertical: ZSpacing.s2,
          ),
          child: Text(
            '${month.year}-${month.month.toString().padLeft(2, '0')}',
            textAlign: TextAlign.center,
            textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
            style: ZTextStyles.section.copyWith(
              color: t.monthTitleColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        for (var r = 0; r < rowCount; r++)
          Row(
            children: [
              for (var c = 0; c < 7; c++)
                Expanded(
                  child: _buildDayCell(
                    t: t,
                    todayLabel: l10n.calendarToday,
                    month: month,
                    cellIndex: r * 7 + c,
                    firstWeekday: firstWeekday,
                    daysInMonth: daysInMonth,
                    startLabel: startLabel,
                    endLabel: endLabel,
                  ),
                ),
            ],
          ),
      ],
    );
  }

  Widget _buildDayCell({
    required ZCalendarSheetTokens t,
    required String todayLabel,
    required DateTime month,
    required int cellIndex,
    required int firstWeekday,
    required int daysInMonth,
    required String startLabel,
    required String endLabel,
  }) {
    final dayNum = cellIndex - firstWeekday + 1;
    if (dayNum < 1 || dayNum > daysInMonth) {
      return SizedBox(height: t.dayCellMinHeight);
    }

    final day = DateTime(month.year, month.month, dayNum);
    final disabled = _isDisabled(day);
    final isToday = day == _today;

    final isSingleSelected =
        widget.mode == ZCalendarSelectionMode.single && _selectedDate == day;
    final isRangeStart =
        widget.mode == ZCalendarSelectionMode.range && _rangeStart == day;
    final isRangeEnd =
        widget.mode == ZCalendarSelectionMode.range && _rangeEnd == day;
    final isInRange = widget.mode == ZCalendarSelectionMode.range &&
        _rangeStart != null &&
        _rangeEnd != null &&
        day.isAfter(_rangeStart!) &&
        day.isBefore(_rangeEnd!);
    final isSelectedEndpoint = isSingleSelected || isRangeStart || isRangeEnd;

    final bgColor =
        isSelectedEndpoint ? t.selectedBg : (isInRange ? t.rangeBg : null);
    final fgColor = isSelectedEndpoint
        ? t.selectedText
        : (disabled
            ? t.disabledDayColor
            : (isInRange
                ? t.rangeText
                : (isToday ? t.todayTextColor : t.dayTextColor)));
    final subLabel = isRangeStart
        ? startLabel
        : (isRangeEnd
            ? endLabel
            : (_normalizedLabels[day] ?? (isToday ? todayLabel : null)));
    final subColor = isSelectedEndpoint
        ? t.selectedSubLabelColor
        : (disabled ? t.disabledDayColor : t.subLabelColor);

    final isRowStart = cellIndex % 7 == 0 || dayNum == 1;
    final isRowEnd = cellIndex % 7 == 6 || dayNum == daysInMonth;
    final bool roundLeft;
    final bool roundRight;
    if (isSingleSelected) {
      roundLeft = true;
      roundRight = true;
    } else if (isRangeStart) {
      roundLeft = true;
      roundRight = _rangeEnd == null || isRowEnd;
    } else if (isRangeEnd) {
      roundLeft = isRowStart;
      roundRight = true;
    } else if (isInRange) {
      roundLeft = isRowStart;
      roundRight = isRowEnd;
    } else {
      roundLeft = true;
      roundRight = true;
    }
    final borderRadius = BorderRadius.only(
      topLeft: roundLeft ? Radius.circular(t.radius) : Radius.zero,
      bottomLeft: roundLeft ? Radius.circular(t.radius) : Radius.zero,
      topRight: roundRight ? Radius.circular(t.radius) : Radius.zero,
      bottomRight: roundRight ? Radius.circular(t.radius) : Radius.zero,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: ZPressable(
        key: ZCalendarSheet.dayKey(day),
        disabled: disabled,
        onTap: disabled ? null : () => _onDayTap(day),
        normalColor: bgColor,
        pressedColor: isSelectedEndpoint ? t.selectedBg : t.pressedBg,
        pressedOpacity: isSelectedEndpoint ? 0.80 : 1.0,
        borderRadius: borderRadius,
        minHeight: t.dayCellMinHeight,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$dayNum',
                maxLines: 1,
                textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                style: ZTextStyles.body.copyWith(
                  color: fgColor,
                  fontWeight: isSelectedEndpoint || isToday
                      ? FontWeight.w600
                      : FontWeight.w400,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              if (subLabel != null && subLabel.isNotEmpty)
                Text(
                  subLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                  style: ZTextStyles.tag.copyWith(color: subColor),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
