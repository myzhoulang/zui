import 'package:flutter/material.dart';

import '../../core/l10n/z_locale_controller.dart';
import '../../core/theme/theme.dart';
import '../display/z_list_tile.dart';
import '../feedback/z_bottom_sheet.dart';
import '../navigation/z_tabs.dart';

/// 级联选择节点数据模型（不内置省市区 JSON，完全由外部数据驱动或懒加载）。
class ZCascaderOption<T> {
  const ZCascaderOption({
    required this.value,
    required this.label,
    this.children = const [],
    this.isLeaf,
    this.disabled = false,
  });

  final T value;
  final String label;
  final List<ZCascaderOption<T>> children;
  final bool? isLeaf;
  final bool disabled;

  bool get effectiveIsLeaf => isLeaf ?? children.isEmpty;
}

/// 级联选择完成结果。
class ZCascaderResult<T> {
  const ZCascaderResult({
    required this.options,
    required this.values,
    required this.labels,
  });

  final List<ZCascaderOption<T>> options;
  final List<T> values;
  final List<String> labels;
}

/// 级联异步懒加载回调。
typedef ZCascaderLoader<T> = Future<List<ZCascaderOption<T>>> Function(
  List<ZCascaderOption<T>> path,
);

/// 可内嵌级联选择器（复用 [ZTabs] 与 [ZListTile]，不内置省市区 JSON）。
/// 仅引用组件层 tokens（`context.zTokens.cascader`）。
class ZCascader<T> extends StatefulWidget {
  const ZCascader({
    super.key,
    required this.options,
    this.initialValues = const [],
    this.placeholder,
    this.confirmOnLeaf = true,
    this.loadChildren,
    this.height,
    this.onChanged,
    this.onComplete,
  });

  final List<ZCascaderOption<T>> options;
  final List<T> initialValues;
  final String? placeholder;
  final bool confirmOnLeaf;
  final ZCascaderLoader<T>? loadChildren;
  final double? height;
  final ValueChanged<ZCascaderResult<T>>? onChanged;
  final ValueChanged<ZCascaderResult<T>>? onComplete;

  @override
  State<ZCascader<T>> createState() => _ZCascaderState<T>();
}

class _ZCascaderState<T> extends State<ZCascader<T>> {
  final List<ZCascaderOption<T>> _selectedPath = [];
  final Map<int, List<ZCascaderOption<T>>> _loadedLevels = {};
  int _activeTab = 0;
  bool _loading = false;
  bool _loadFailed = false;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _loadedLevels[0] = widget.options;
    _hydrateInitialValues();
  }

  void _hydrateInitialValues() {
    var currentList = widget.options;
    for (var i = 0; i < widget.initialValues.length; i++) {
      final target = widget.initialValues[i];
      ZCascaderOption<T>? found;
      for (final opt in currentList) {
        if (opt.value == target) {
          found = opt;
          break;
        }
      }
      if (found == null) break;
      _selectedPath.add(found);
      if (found.children.isNotEmpty) {
        _loadedLevels[i + 1] = found.children;
        currentList = found.children;
        _activeTab = i + 1;
      } else {
        _activeTab = i;
        break;
      }
    }
  }

  ZCascaderResult<T> _currentResult() => ZCascaderResult<T>(
        options: List<ZCascaderOption<T>>.unmodifiable(_selectedPath),
        values: _selectedPath.map((e) => e.value).toList(growable: false),
        labels: _selectedPath.map((e) => e.label).toList(growable: false),
      );

  bool get _hasPendingNextLevel {
    if (_selectedPath.isEmpty) return true;
    final last = _selectedPath.last;
    return !last.effectiveIsLeaf ||
        (_loadedLevels[_selectedPath.length]?.isNotEmpty ?? false);
  }

  int get _tabCount => _selectedPath.length + (_hasPendingNextLevel ? 1 : 0);

  List<ZCascaderOption<T>> _optionsForLevel(int level) {
    if (level == 0) return widget.options;
    return _loadedLevels[level] ?? _selectedPath[level - 1].children;
  }

  Future<void> _loadLevel(int level, List<ZCascaderOption<T>> path) async {
    final loader = widget.loadChildren;
    if (loader == null) return;
    final rid = ++_requestId;
    setState(() {
      _loading = true;
      _loadFailed = false;
    });
    try {
      final fetched = await loader(List<ZCascaderOption<T>>.unmodifiable(path));
      if (!mounted || rid != _requestId) return;
      setState(() {
        _loading = false;
        _loadedLevels[level] = fetched;
      });
      if (fetched.isEmpty && widget.confirmOnLeaf) {
        widget.onComplete?.call(_currentResult());
      }
    } catch (_) {
      if (!mounted || rid != _requestId) return;
      setState(() {
        _loading = false;
        _loadFailed = true;
      });
    }
  }

  void _selectOption(int level, ZCascaderOption<T> opt) {
    if (opt.disabled) return;
    setState(() {
      _selectedPath.removeRange(level, _selectedPath.length);
      _selectedPath.add(opt);
      _loadedLevels.removeWhere((k, _) => k > level);
      _loadFailed = false;
      _loading = false;
      if (opt.children.isNotEmpty) {
        _loadedLevels[level + 1] = opt.children;
        _activeTab = level + 1;
      } else if (!opt.effectiveIsLeaf && widget.loadChildren != null) {
        _activeTab = level + 1;
      } else {
        _activeTab = level;
      }
    });

    final result = _currentResult();
    widget.onChanged?.call(result);

    if (opt.children.isEmpty &&
        !opt.effectiveIsLeaf &&
        widget.loadChildren != null) {
      _loadLevel(level + 1, _selectedPath);
    } else if (opt.effectiveIsLeaf && widget.confirmOnLeaf) {
      widget.onComplete?.call(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.cascader;
    final l10n = context.zL10n;
    final placeholder = widget.placeholder ?? l10n.cascaderPlaceholder;

    final tabs = <ZTabPane>[
      for (var i = 0; i < _selectedPath.length; i++)
        ZTabPane(title: _selectedPath[i].label, name: 'lvl_$i'),
      if (_hasPendingNextLevel)
        ZTabPane(title: placeholder, name: 'lvl_${_selectedPath.length}'),
    ];

    final safeActiveTab = _activeTab.clamp(0, _tabCount - 1);
    final levelOptions = _optionsForLevel(safeActiveTab);
    final selectedAtLevel = safeActiveTab < _selectedPath.length
        ? _selectedPath[safeActiveTab]
        : null;

    Widget listBody;
    if (_loading) {
      listBody = const Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    } else if (_loadFailed) {
      listBody = Center(
        child: TextButton.icon(
          onPressed: () => _loadLevel(safeActiveTab, _selectedPath),
          icon: Icon(Icons.refresh_rounded, color: t.selectedIconColor),
          label: Text(
            l10n.cascaderLoadFailed,
            textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
            style: ZTextStyles.body.copyWith(color: t.selectedTextColor),
          ),
        ),
      );
    } else {
      listBody = ListView.builder(
        padding: EdgeInsets.zero,
        itemCount: levelOptions.length,
        itemBuilder: (context, index) {
          final opt = levelOptions[index];
          final isSelected = selectedAtLevel?.value == opt.value;
          return ZListTile(
            title: opt.label,
            selected: isSelected,
            disabled: opt.disabled,
            showDivider: index < levelOptions.length - 1,
            trailing: isSelected
                ? Icon(
                    Icons.check_rounded,
                    size: 18,
                    color: t.selectedIconColor,
                  )
                : null,
            onTap:
                opt.disabled ? null : () => _selectOption(safeActiveTab, opt),
          );
        },
      );
    }

    return ColoredBox(
      color: t.bg,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ZTabs(
            tabs: tabs,
            activeIndex: safeActiveTab,
            type: ZTabsType.line,
            alignment: ZTabsAlignment.shrink,
            border: true,
            onChange: (index) => setState(() {
              _activeTab = index;
              _loadFailed = false;
            }),
          ),
          SizedBox(
            height: widget.height ?? t.listHeight,
            child: listBody,
          ),
        ],
      ),
    );
  }
}

/// 底部弹窗级联选择器（复用 [showZBottomSheet] + [ZTabs] + [ZListTile]）。
abstract final class ZCascaderSheet {
  static Future<ZCascaderResult<T>?> show<T>({
    required BuildContext context,
    required List<ZCascaderOption<T>> options,
    String? title,
    List<T> initialValues = const [],
    String? placeholder,
    bool confirmOnLeaf = true,
    ZCascaderLoader<T>? loadChildren,
    bool showCloseButton = true,
  }) {
    final l10n = context.zL10n;
    ZCascaderResult<T>? latest;

    return showZBottomSheet<ZCascaderResult<T>>(
      context: context,
      title: title ?? l10n.cascaderSelectTitle,
      showCloseButton: showCloseButton,
      confirmText: confirmOnLeaf ? null : l10n.actionConfirm,
      onConfirm: confirmOnLeaf ? null : () => Navigator.of(context).pop(latest),
      builder: (sheetContext) => ZCascader<T>(
        options: options,
        initialValues: initialValues,
        placeholder: placeholder,
        confirmOnLeaf: confirmOnLeaf,
        loadChildren: loadChildren,
        onChanged: (res) => latest = res,
        onComplete: (res) {
          latest = res;
          if (confirmOnLeaf && Navigator.of(sheetContext).canPop()) {
            Navigator.of(sheetContext).pop(res);
          }
        },
      ),
    );
  }
}
