import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../l10n/generated/z_localizations.dart';
import '../../core/l10n/z_locale_controller.dart';
import '../../core/theme/theme.dart';
import '../feedback/z_bottom_sheet.dart';

/// 滚轮选择器选项定义（支持可选级联子节点 [children] 与禁用态 [disabled]）。
@immutable
class ZPickerOption<T> {
  const ZPickerOption({
    required this.value,
    required this.label,
    this.disabled = false,
    this.children = const [],
  });

  final T value;
  final String label;
  final bool disabled;
  final List<ZPickerOption<T>> children;
}

/// 滚轮选择器单列配置。
@immutable
class ZPickerColumn<T> {
  const ZPickerColumn({
    required this.options,
    this.initialIndex = 0,
    this.flex = 1,
    this.semanticLabel,
  });

  final List<ZPickerOption<T>> options;
  final int initialIndex;
  final int flex;
  final String? semanticLabel;
}

int _nearestEnabledIndex<T>(
  List<ZPickerOption<T>> options,
  int target, {
  int direction = 1,
}) {
  if (options.isEmpty) return -1;
  final clamped = target.clamp(0, options.length - 1);
  if (!options[clamped].disabled) return clamped;

  final step = direction >= 0 ? 1 : -1;
  for (var i = clamped + step; i >= 0 && i < options.length; i += step) {
    if (!options[i].disabled) return i;
  }
  for (var i = clamped - step; i >= 0 && i < options.length; i -= step) {
    if (!options[i].disabled) return i;
  }
  return -1;
}

int? _findAdjacentEnabledIndex<T>(
  List<ZPickerOption<T>> options,
  int current,
  int step,
) {
  if (options.isEmpty) return null;
  for (var i = current + step; i >= 0 && i < options.length; i += step) {
    if (!options[i].disabled) return i;
  }
  return null;
}

/// 跨端自研滚轮选择器（支持单列 / 多列 / 动态级联列变化）：
/// - 基于 [ListWheelScrollView.useDelegate] 与动态 `itemExtent` 适配任意 `textScaler`
/// - `CallbackShortcuts` 包裹 [Focus]，完整支持 `ArrowDown` / `ArrowUp` / `Home` / `End`
/// - 通过 [ScrollConfiguration] 开启鼠标/触控板拖拽与滚轮，避免双重滚动跳格
/// - 完整 [Semantics] 增减值与动作，支持读屏步进
/// 仅引用组件层 tokens（`context.zTokens.picker`）。
class ZPicker<T> extends StatefulWidget {
  const ZPicker({
    super.key,
    required this.columns,
    this.selectedIndices,
    this.onChanged,
    this.visibleItemCount,
    this.itemExtent,
    this.diameterRatio = 3.2,
    this.squeeze = 1.0,
    this.focusNodes,
  });

  final List<ZPickerColumn<T>> columns;
  final List<int>? selectedIndices;
  final ValueChanged<List<int>>? onChanged;
  final int? visibleItemCount;
  final double? itemExtent;
  final double diameterRatio;
  final double squeeze;
  final List<FocusNode>? focusNodes;

  static Key columnWheelKey(int columnIndex) =>
      ValueKey<String>('z_picker_wheel_$columnIndex');

  static Key columnSemanticsKey(int columnIndex) =>
      ValueKey<String>('z_picker_semantics_$columnIndex');

  static const Key indicatorKey = ValueKey<String>('z_picker_indicator');
  static const Key topFadeMaskKey = ValueKey<String>('z_picker_top_fade_mask');
  static const Key bottomFadeMaskKey =
      ValueKey<String>('z_picker_bottom_fade_mask');

  @override
  State<ZPicker<T>> createState() => _ZPickerState<T>();
}

class _ZPickerState<T> extends State<ZPicker<T>> {
  final List<FixedExtentScrollController> _controllers =
      <FixedExtentScrollController>[];
  final List<int> _indices = <int>[];
  final Set<int> _focusedColumns = <int>{};
  bool _isSyncing = false;

  int _resolveDesiredIndex(int colIndex) {
    final col = widget.columns[colIndex];
    final controlled = widget.selectedIndices;
    final raw = (controlled != null && colIndex < controlled.length)
        ? controlled[colIndex]
        : col.initialIndex;
    return _nearestEnabledIndex(col.options, raw);
  }

  void _initControllers() {
    for (var i = 0; i < widget.columns.length; i++) {
      final resolved = _resolveDesiredIndex(i);
      final initialScroll = resolved >= 0 ? resolved : 0;
      _indices.add(resolved);
      _controllers.add(FixedExtentScrollController(initialItem: initialScroll));
    }
  }

  void _scheduleJump(int colIndex, int targetItem) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || colIndex >= _controllers.length) return;
      final ctrl = _controllers[colIndex];
      if (!ctrl.hasClients) return;
      final maxIndex = widget.columns[colIndex].options.length - 1;
      if (maxIndex < 0) return;
      final clamped = targetItem.clamp(0, maxIndex);
      if (ctrl.selectedItem == clamped) return;
      _isSyncing = true;
      try {
        ctrl.jumpToItem(clamped);
      } finally {
        _isSyncing = false;
      }
    });
  }

  void _syncControllersWithWidget(ZPicker<T> oldWidget) {
    final nextCount = widget.columns.length;

    // 释放多余的 controller
    while (_controllers.length > nextCount) {
      _controllers.removeLast().dispose();
      _indices.removeLast();
    }
    _focusedColumns.removeWhere((i) => i >= nextCount);

    // 新增缺失的 controller
    while (_controllers.length < nextCount) {
      final i = _controllers.length;
      final resolved = _resolveDesiredIndex(i);
      final initialScroll = resolved >= 0 ? resolved : 0;
      _indices.add(resolved);
      _controllers.add(FixedExtentScrollController(initialItem: initialScroll));
    }

    // 同步既有列的受控索引或选项数量变化
    for (var i = 0; i < nextCount; i++) {
      final options = widget.columns[i].options;
      final hasControlled =
          widget.selectedIndices != null && i < widget.selectedIndices!.length;
      final rawTarget =
          hasControlled ? widget.selectedIndices![i] : _indices[i];
      final resolved = _nearestEnabledIndex(options, rawTarget);
      if (_indices[i] != resolved) {
        _indices[i] = resolved;
      }
      if (resolved >= 0) {
        final ctrl = _controllers[i];
        if (ctrl.hasClients) {
          if (ctrl.selectedItem != resolved) {
            _isSyncing = true;
            try {
              ctrl.jumpToItem(resolved);
            } finally {
              _isSyncing = false;
            }
          }
        } else {
          _scheduleJump(i, resolved);
        }
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _initControllers();
  }

  @override
  void didUpdateWidget(ZPicker<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncControllersWithWidget(oldWidget);
  }

  @override
  void dispose() {
    for (final ctrl in _controllers) {
      ctrl.dispose();
    }
    super.dispose();
  }

  void _commitSelection(
    int colIndex,
    int nextIndex, {
    required bool jumpWheel,
  }) {
    if (colIndex >= widget.columns.length) return;
    final options = widget.columns[colIndex].options;
    if (options.isEmpty) return;

    final current = _indices[colIndex];
    final direction = nextIndex >= current ? 1 : -1;
    final resolved =
        _nearestEnabledIndex(options, nextIndex, direction: direction);
    if (resolved < 0) return;

    final changed = resolved != current;
    if (changed) {
      setState(() => _indices[colIndex] = resolved);
    }

    if (jumpWheel) {
      final ctrl = _controllers[colIndex];
      if (ctrl.hasClients) {
        if (ctrl.selectedItem != resolved) {
          _isSyncing = true;
          try {
            ctrl.jumpToItem(resolved);
          } finally {
            _isSyncing = false;
          }
        }
      } else {
        _scheduleJump(colIndex, resolved);
      }
    } else if (resolved != nextIndex) {
      // 用户滚到了禁用项上，下一帧自动回弹到最近可用项
      _scheduleJump(colIndex, resolved);
    }

    if (changed) {
      widget.onChanged?.call(List<int>.unmodifiable(_indices));
    }
  }

  void _moveByStep(int colIndex, int step) {
    final options = widget.columns[colIndex].options;
    final target = _findAdjacentEnabledIndex(options, _indices[colIndex], step);
    if (target != null) {
      _commitSelection(colIndex, target, jumpWheel: true);
    }
  }

  void _moveToEdge(int colIndex, {required bool toEnd}) {
    final options = widget.columns[colIndex].options;
    if (options.isEmpty) return;
    final target = _nearestEnabledIndex(
      options,
      toEnd ? options.length - 1 : 0,
      direction: toEnd ? -1 : 1,
    );
    if (target >= 0) {
      _commitSelection(colIndex, target, jumpWheel: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.picker;
    final l10n = context.zL10n;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final baseItemExtent = widget.itemExtent ?? t.itemExtent;
    final effectiveItemExtent = math.max(
      baseItemExtent,
      baseItemExtent * textScale,
    );
    final effectiveVisibleCount = widget.visibleItemCount ?? t.visibleItemCount;
    final wheelHeight = effectiveItemExtent * effectiveVisibleCount;
    final isDenseColumns = widget.columns.length >= 4;
    final columnMarginH = isDenseColumns ? ZSpacing.s2 : ZSpacing.s4;
    final itemPaddingH = isDenseColumns ? ZSpacing.s1 : t.horizontalPadding;
    final anyFocused = _focusedColumns.isNotEmpty;

    return ColoredBox(
      color: t.bg,
      child: SizedBox(
        height: wheelHeight,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // 中央选中条
            IgnorePointer(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: t.indicatorHorizontalMargin,
                ),
                child: AnimatedContainer(
                  key: ZPicker.indicatorKey,
                  duration: ZMotion.fast,
                  height: effectiveItemExtent,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: t.indicatorBg,
                    borderRadius: t.indicatorRadius > 0
                        ? BorderRadius.circular(t.indicatorRadius)
                        : null,
                    border: t.borderWidth > 0
                        ? Border.symmetric(
                            horizontal: BorderSide(
                              color: t.indicatorBorderColor,
                              width: t.borderWidth,
                            ),
                          )
                        : null,
                    boxShadow: anyFocused
                        ? [
                            BoxShadow(
                              color: t.focusRingColor,
                              spreadRadius: 2,
                            ),
                          ]
                        : null,
                  ),
                ),
              ),
            ),
            // 多列滚轮本体
            Padding(
              padding: EdgeInsets.symmetric(horizontal: columnMarginH),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < widget.columns.length; i++)
                    Expanded(
                      flex: widget.columns[i].flex,
                      child: _buildColumn(
                        context: context,
                        t: t,
                        l10n: l10n,
                        colIndex: i,
                        itemExtent: effectiveItemExtent,
                        itemPaddingH: itemPaddingH,
                        isDenseColumns: isDenseColumns,
                      ),
                    ),
                ],
              ),
            ),
            // 顶部渐隐遮罩
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: effectiveItemExtent * ((effectiveVisibleCount - 1) / 2),
              child: IgnorePointer(
                child: DecoratedBox(
                  key: ZPicker.topFadeMaskKey,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.0, 0.08, 0.28, 0.65, 1.0],
                      colors: [
                        t.fadeColor,
                        t.fadeColor.withValues(alpha: 0.55),
                        t.fadeColor.withValues(alpha: 0.20),
                        t.fadeColor.withValues(alpha: 0.04),
                        t.fadeColor.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // 底部渐隐遮罩
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              height: effectiveItemExtent * ((effectiveVisibleCount - 1) / 2),
              child: IgnorePointer(
                child: DecoratedBox(
                  key: ZPicker.bottomFadeMaskKey,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      stops: const [0.0, 0.08, 0.28, 0.65, 1.0],
                      colors: [
                        t.fadeColor,
                        t.fadeColor.withValues(alpha: 0.55),
                        t.fadeColor.withValues(alpha: 0.20),
                        t.fadeColor.withValues(alpha: 0.04),
                        t.fadeColor.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildColumn({
    required BuildContext context,
    required ZPickerTokens t,
    required ZLocalizations l10n,
    required int colIndex,
    required double itemExtent,
    required double itemPaddingH,
    required bool isDenseColumns,
  }) {
    final column = widget.columns[colIndex];
    final options = column.options;
    final selectedIndex = _indices[colIndex];
    final hasSelection = selectedIndex >= 0 && selectedIndex < options.length;
    final selectedOption = hasSelection ? options[selectedIndex] : null;
    final nextIndex = hasSelection
        ? _findAdjacentEnabledIndex(options, selectedIndex, 1)
        : null;
    final prevIndex = hasSelection
        ? _findAdjacentEnabledIndex(options, selectedIndex, -1)
        : null;
    final focusNode =
        (widget.focusNodes != null && colIndex < widget.focusNodes!.length)
            ? widget.focusNodes![colIndex]
            : null;

    return Semantics(
      key: ZPicker.columnSemanticsKey(colIndex),
      container: true,
      label: column.semanticLabel ?? l10n.pickerSemanticLabel,
      value: selectedOption?.label,
      increasedValue: nextIndex != null ? options[nextIndex].label : null,
      decreasedValue: prevIndex != null ? options[prevIndex].label : null,
      onIncrease: nextIndex != null ? () => _moveByStep(colIndex, 1) : null,
      onDecrease: prevIndex != null ? () => _moveByStep(colIndex, -1) : null,
      child: CallbackShortcuts(
        bindings: <ShortcutActivator, VoidCallback>{
          const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
              _moveByStep(colIndex, 1),
          const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
              _moveByStep(colIndex, -1),
          const SingleActivator(LogicalKeyboardKey.home): () =>
              _moveToEdge(colIndex, toEnd: false),
          const SingleActivator(LogicalKeyboardKey.end): () =>
              _moveToEdge(colIndex, toEnd: true),
        },
        child: Focus(
          focusNode: focusNode,
          onFocusChange: (focused) {
            if (!mounted) return;
            setState(() {
              if (focused) {
                _focusedColumns.add(colIndex);
              } else {
                _focusedColumns.remove(colIndex);
              }
            });
          },
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(
              dragDevices: const {
                PointerDeviceKind.touch,
                PointerDeviceKind.mouse,
                PointerDeviceKind.trackpad,
                PointerDeviceKind.stylus,
              },
            ),
            child: ListWheelScrollView.useDelegate(
              key: ZPicker.columnWheelKey(colIndex),
              controller: _controllers[colIndex],
              itemExtent: itemExtent,
              diameterRatio: widget.diameterRatio,
              squeeze: widget.squeeze,
              overAndUnderCenterOpacity: 1.0,
              physics: const FixedExtentScrollPhysics(),
              onSelectedItemChanged: (index) {
                if (_isSyncing) return;
                _commitSelection(colIndex, index, jumpWheel: false);
              },
              childDelegate: ListWheelChildBuilderDelegate(
                childCount: options.length,
                builder: (context, index) {
                  final opt = options[index];
                  final isSelected = index == selectedIndex;
                  final Color textColor;
                  if (opt.disabled) {
                    textColor = t.disabledTextColor;
                  } else if (isSelected) {
                    textColor = t.selectedTextColor;
                  } else {
                    textColor = t.unselectedTextColor;
                  }

                  final baseStyle =
                      isDenseColumns ? ZTextStyles.body : ZTextStyles.section;

                  return Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: itemPaddingH),
                      child: Text(
                        opt.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textHeightBehavior:
                            ZTextStyles.defaultTextHeightBehavior,
                        style: baseStyle.copyWith(
                          color: textColor,
                          fontWeight:
                              isSelected ? FontWeight.w500 : FontWeight.w400,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 滚轮选择器弹层门面（基于 [showZBottomSheet]）。
abstract final class ZPickerSheet {
  /// 弹出单列滚轮选择器。
  static Future<T?> showSingle<T>({
    required BuildContext context,
    required List<ZPickerOption<T>> options,
    T? initialValue,
    int? initialIndex,
    String? title,
    String? subtitle,
    String? cancelText,
    String? confirmText,
    bool barrierDismissible = true,
    bool enableDrag = true,
    bool useRootNavigator = false,
  }) {
    final l10n = context.zL10n;
    var startRaw = initialIndex ?? 0;
    if (initialValue != null) {
      final found = options.indexWhere((o) => o.value == initialValue);
      if (found >= 0) {
        startRaw = found;
      }
    }
    var currentIndex = _nearestEnabledIndex(options, startRaw);
    BuildContext? sheetContext;

    return showZBottomSheet<T>(
      context: context,
      title: title ?? l10n.pickerSelectPrompt,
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
        if (currentIndex < 0 || currentIndex >= options.length) {
          Navigator.of(ctx).pop<T>();
          return;
        }
        final selected = options[currentIndex];
        Navigator.of(ctx).pop<T>(selected.disabled ? null : selected.value);
      },
      builder: (ctx) {
        sheetContext = ctx;
        return ZPicker<T>(
          columns: [
            ZPickerColumn<T>(
              options: options,
              initialIndex: currentIndex >= 0 ? currentIndex : 0,
              semanticLabel: title,
            ),
          ],
          onChanged: (indices) {
            if (indices.isNotEmpty) {
              currentIndex = indices.first;
            }
          },
        );
      },
    );
  }

  /// 弹出多列独立滚轮选择器。
  static Future<List<T>?> showMulti<T>({
    required BuildContext context,
    required List<ZPickerColumn<T>> columns,
    List<int>? initialIndices,
    String? title,
    String? subtitle,
    String? cancelText,
    String? confirmText,
    bool barrierDismissible = true,
    bool enableDrag = true,
    bool useRootNavigator = false,
  }) {
    final l10n = context.zL10n;
    final currentIndices = <int>[
      for (var i = 0; i < columns.length; i++)
        _nearestEnabledIndex(
          columns[i].options,
          (initialIndices != null && i < initialIndices.length)
              ? initialIndices[i]
              : columns[i].initialIndex,
        ),
    ];
    BuildContext? sheetContext;

    return showZBottomSheet<List<T>>(
      context: context,
      title: title ?? l10n.pickerSelectPrompt,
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
        final result = <T>[];
        for (var i = 0; i < columns.length; i++) {
          final idx = currentIndices[i];
          if (idx >= 0 && idx < columns[i].options.length) {
            final opt = columns[i].options[idx];
            if (!opt.disabled) {
              result.add(opt.value);
            }
          }
        }
        Navigator.of(ctx).pop<List<T>>(result);
      },
      builder: (ctx) {
        sheetContext = ctx;
        return ZPicker<T>(
          columns: columns,
          selectedIndices: initialIndices,
          onChanged: (next) {
            for (var i = 0; i < currentIndices.length && i < next.length; i++) {
              currentIndices[i] = next[i];
            }
          },
        );
      },
    );
  }

  /// 弹出级联联动滚轮选择器（通过 [ZPickerOption.children] 自动展开列）。
  static Future<List<T>?> showCascade<T>({
    required BuildContext context,
    required List<ZPickerOption<T>> options,
    List<T>? initialValues,
    String? title,
    String? subtitle,
    String? cancelText,
    String? confirmText,
    bool barrierDismissible = true,
    bool enableDrag = true,
    bool useRootNavigator = false,
  }) {
    final l10n = context.zL10n;
    var currentPath = <T>[];
    BuildContext? sheetContext;

    return showZBottomSheet<List<T>>(
      context: context,
      title: title ?? l10n.pickerSelectPrompt,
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
        Navigator.of(ctx).pop<List<T>>(List<T>.from(currentPath));
      },
      builder: (ctx) {
        sheetContext = ctx;
        return _ZCascadePickerBody<T>(
          options: options,
          initialValues: initialValues,
          onPathChanged: (path) => currentPath = path,
        );
      },
    );
  }
}

class _ZCascadePickerBody<T> extends StatefulWidget {
  const _ZCascadePickerBody({
    required this.options,
    required this.onPathChanged,
    this.initialValues,
  });

  final List<ZPickerOption<T>> options;
  final List<T>? initialValues;
  final ValueChanged<List<T>> onPathChanged;

  @override
  State<_ZCascadePickerBody<T>> createState() => _ZCascadePickerBodyState<T>();
}

class _ZCascadePickerBodyState<T> extends State<_ZCascadePickerBody<T>> {
  late List<int> _indices;
  late List<ZPickerColumn<T>> _columns;

  @override
  void initState() {
    super.initState();
    _indices = <int>[];
    _columns = <ZPickerColumn<T>>[];
    _rebuildFromOptions(initialValues: widget.initialValues);
    widget.onPathChanged(_currentPath());
  }

  void _rebuildFromOptions({
    List<T>? initialValues,
    List<int>? keepIndices,
  }) {
    final nextColumns = <ZPickerColumn<T>>[];
    final nextIndices = <int>[];
    var levelOptions = widget.options;
    var depth = 0;

    while (levelOptions.isNotEmpty) {
      var rawIndex = 0;
      if (initialValues != null && depth < initialValues.length) {
        final found =
            levelOptions.indexWhere((o) => o.value == initialValues[depth]);
        if (found >= 0) {
          rawIndex = found;
        }
      } else if (keepIndices != null && depth < keepIndices.length) {
        rawIndex = keepIndices[depth];
      }

      final resolved = _nearestEnabledIndex(levelOptions, rawIndex);
      nextColumns.add(
        ZPickerColumn<T>(
          options: levelOptions,
          initialIndex: resolved >= 0 ? resolved : 0,
        ),
      );
      nextIndices.add(resolved);

      if (resolved < 0 || resolved >= levelOptions.length) {
        break;
      }
      levelOptions = levelOptions[resolved].children;
      depth++;
    }

    _columns = nextColumns;
    _indices = nextIndices;
  }

  List<T> _currentPath() {
    final path = <T>[];
    for (var i = 0; i < _columns.length && i < _indices.length; i++) {
      final idx = _indices[i];
      if (idx >= 0 && idx < _columns[i].options.length) {
        final opt = _columns[i].options[idx];
        if (!opt.disabled) {
          path.add(opt.value);
        }
      }
    }
    return path;
  }

  void _handleChanged(List<int> next) {
    var changedDepth = -1;
    for (var i = 0; i < _indices.length && i < next.length; i++) {
      if (_indices[i] != next[i]) {
        changedDepth = i;
        break;
      }
    }
    if (changedDepth < 0) return;

    final updatedKeep = <int>[
      for (var i = 0; i <= changedDepth; i++) next[i],
    ];
    setState(() {
      _rebuildFromOptions(keepIndices: updatedKeep);
    });
    widget.onPathChanged(_currentPath());
  }

  @override
  Widget build(BuildContext context) {
    return ZPicker<T>(
      columns: _columns,
      selectedIndices: _indices,
      onChanged: _handleChanged,
    );
  }
}
