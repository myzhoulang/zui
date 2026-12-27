import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../l10n/z_showcase_strings.dart';
import '../widgets/z_showcase_section.dart';

/// Shared stateful showcase for `ZPicker`, `ZPickerSheet`, and `ZDateTimePickerSheet`.
class ZPickerShowcase extends StatefulWidget {
  const ZPickerShowcase({
    super.key,
    this.showWheelPicker = true,
    this.showDateTimePicker = true,
  });

  final bool showWheelPicker;
  final bool showDateTimePicker;

  @override
  State<ZPickerShowcase> createState() => _ZPickerShowcaseState();
}

class _ZPickerShowcaseState extends State<ZPickerShowcase> {
  String _seat = '二等座';
  String _slot = '周二 · 上午';
  String _department = '研发中心 / 架构组';
  String _inlineLabel = '高铁';
  DateTime _pickedDate = DateTime(2026, 12, 24);
  TimeOfDay _pickedTime = const TimeOfDay(hour: 9, minute: 30);
  DateTime _pickedDateTime = DateTime(2026, 12, 24, 14, 30);

  static const _transportOptions = <ZPickerOption<String>>[
    ZPickerOption(value: 'train', label: '高铁'),
    ZPickerOption(value: 'flight', label: '飞机'),
    ZPickerOption(value: 'car', label: '专车'),
    ZPickerOption(value: 'hotel', label: '酒店'),
  ];

  static const _departmentTree = <ZPickerOption<String>>[
    ZPickerOption(
      value: '研发中心',
      label: '研发中心',
      children: [
        ZPickerOption(value: '架构组', label: '架构组'),
        ZPickerOption(value: '客户端组', label: '客户端组'),
        ZPickerOption(value: '平台运维组', label: '平台运维组'),
      ],
    ),
    ZPickerOption(
      value: '销售中心',
      label: '销售中心',
      children: [
        ZPickerOption(value: '华东大区', label: '华东大区'),
        ZPickerOption(value: '华南大区', label: '华南大区'),
        ZPickerOption(value: '华北大区', label: '华北大区'),
      ],
    ),
    ZPickerOption(
      value: '职能中心',
      label: '职能中心',
      children: [
        ZPickerOption(value: '财务部', label: '财务部'),
        ZPickerOption(value: '人力部', label: '人力部'),
      ],
    ),
  ];

  Future<void> _openSingle() async {
    final result = await ZPickerSheet.showSingle<String>(
      context: context,
      title: '选择席别',
      initialValue: _seat,
      options: const [
        ZPickerOption(value: '二等座', label: '二等座'),
        ZPickerOption(value: '一等座', label: '一等座'),
        ZPickerOption(value: '特等座', label: '特等座（暂不可选）', disabled: true),
        ZPickerOption(value: '商务座', label: '商务座'),
      ],
    );
    if (result != null && mounted) {
      setState(() => _seat = result);
    }
  }

  Future<void> _openMulti() async {
    final result = await ZPickerSheet.showMulti<String>(
      context: context,
      title: '选择出发时段',
      initialIndices: const [1, 0],
      columns: const [
        ZPickerColumn<String>(
          options: [
            ZPickerOption(value: '周一', label: '周一'),
            ZPickerOption(value: '周二', label: '周二'),
            ZPickerOption(value: '周三', label: '周三'),
            ZPickerOption(value: '周四', label: '周四'),
            ZPickerOption(value: '周五', label: '周五'),
          ],
        ),
        ZPickerColumn<String>(
          options: [
            ZPickerOption(value: '上午', label: '上午'),
            ZPickerOption(value: '下午', label: '下午'),
            ZPickerOption(value: '晚间', label: '晚间'),
          ],
        ),
      ],
    );
    if (result != null && result.length == 2 && mounted) {
      setState(() => _slot = '${result[0]} · ${result[1]}');
    }
  }

  Future<void> _openCascade() async {
    final result = await ZPickerSheet.showCascade<String>(
      context: context,
      title: '选择成本部门',
      options: _departmentTree,
      initialValues: _department.split(' / '),
    );
    if (result != null && result.isNotEmpty && mounted) {
      setState(() => _department = result.join(' / '));
    }
  }

  Future<void> _openDate() async {
    final result = await ZDateTimePickerSheet.showDate(
      context: context,
      initialDate: _pickedDate,
      minDate: DateTime(2020, 1, 1),
      maxDate: DateTime(2030, 12, 31),
    );
    if (result != null && mounted) {
      setState(() => _pickedDate = result);
    }
  }

  Future<void> _openTime() async {
    final result = await ZDateTimePickerSheet.showTime(
      context: context,
      initialTime: _pickedTime,
      minuteStep: 15,
    );
    if (result != null && mounted) {
      setState(() => _pickedTime = result);
    }
  }

  Future<void> _openDateTime() async {
    final result = await ZDateTimePickerSheet.showDateTime(
      context: context,
      initialDateTime: _pickedDateTime,
      minDate: DateTime(2024, 1, 1),
      maxDate: DateTime(2030, 12, 31, 23, 59),
      minuteStep: 15,
    );
    if (result != null && mounted) {
      setState(() => _pickedDateTime = result);
    }
  }

  String _fmtDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String _fmtTime(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final s = ZShowcaseStrings.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.showWheelPicker)
          ZShowcaseSection(
            title: s.pick('单列与多列滚轮选择', 'Single, Multi & Cascade'),
            description: s.pick(
              '基于自研滚轮内核，支持禁用项跳过、键盘方向键、鼠标滚轮与无障碍步进',
              'Custom wheel engine with disabled-item skipping, keyboard, mouse wheel, and semantics',
            ),
            child: ZFormGroup(
              bordered: true,
              children: [
                ZFormRow(
                  label: s.pick('席别（单列）', 'Seat (Single)'),
                  value: _seat,
                  isLink: true,
                  onTap: () => unawaited(_openSingle()),
                ),
                ZFormRow(
                  label: s.pick('出发时段（多列）', 'Slot (Multi)'),
                  value: _slot,
                  isLink: true,
                  onTap: () => unawaited(_openMulti()),
                ),
                ZFormRow(
                  label: s.pick('成本部门（级联）', 'Department (Cascade)'),
                  value: _department,
                  isLink: true,
                  showDivider: false,
                  onTap: () => unawaited(_openCascade()),
                ),
              ],
            ),
          ),
        if (widget.showDateTimePicker)
          ZShowcaseSection(
            title: s.pick('日期时间滚轮选择', 'Date & Time Wheel Picker'),
            description: s.pick(
              '复用 ZPicker 内核，自动处理闰年大小月、边界约束与 15 分钟步进',
              'Handles leap years, min/max clamping, and minute steps',
            ),
            child: ZFormGroup(
              bordered: true,
              children: [
                ZFormRow(
                  label: s.pick('出生/入职日期', 'Date'),
                  value: _fmtDate(_pickedDate),
                  isLink: true,
                  onTap: () => unawaited(_openDate()),
                ),
                ZFormRow(
                  label: s.pick('预约时间（15分步进）', 'Time (15m step)'),
                  value: _fmtTime(_pickedTime),
                  isLink: true,
                  onTap: () => unawaited(_openTime()),
                ),
                ZFormRow(
                  label: s.pick('接送日期时间', 'Date & Time'),
                  value:
                      '${_fmtDate(_pickedDateTime)} ${_fmtTime(TimeOfDay.fromDateTime(_pickedDateTime))}',
                  isLink: true,
                  showDivider: false,
                  onTap: () => unawaited(_openDateTime()),
                ),
              ],
            ),
          ),
        if (widget.showWheelPicker)
          ZShowcaseSection(
            title: s.pick('内联滚轮（ZPicker）', 'Inline Wheel Picker'),
            description: s.pick(
              '当前选中：$_inlineLabel',
              'Selected: $_inlineLabel',
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(ZRadius.lg)),
              child: ZPicker<String>(
                columns: const [
                  ZPickerColumn<String>(options: _transportOptions),
                ],
                onChanged: (indices) {
                  if (indices.isNotEmpty) {
                    setState(
                      () =>
                          _inlineLabel = _transportOptions[indices.first].label,
                    );
                  }
                },
              ),
            ),
          ),
      ],
    );
  }
}
