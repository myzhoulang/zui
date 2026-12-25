import 'package:flutter/material.dart';

import '../../components/display/z_list_tile.dart';
import '../../components/feedback/z_bottom_sheet.dart';
import '../../components/form/z_search_bar.dart';
import '../../components/navigation/z_index_bar.dart';
import '../../components/navigation/z_tabs.dart';
import '../../core/l10n/z_locale_controller.dart';
import '../../core/theme/theme.dart';
import '../../internal/z_pressable.dart';

/// 城市选择项数据模型（不内置任何省市 JSON，由宿主数据驱动）。
class ZCityOption {
  const ZCityOption({
    required this.code,
    required this.name,
    required this.groupKey,
    this.subLabel,
  });

  final String code;
  final String name;
  final String groupKey;
  final String? subLabel;
}

/// 可内嵌白牌城市选择器（支持国内/海外 Tab、实时检索、GPS 定位槽位、历史/热门与 A–Z 分组索引）。
/// 定位与反向地理编码由宿主通过 [onLocate] 注入，详见根目录 `TODOS.md`。
class ZCityPicker extends StatefulWidget {
  const ZCityPicker({
    super.key,
    required this.domesticCities,
    this.internationalCities = const [],
    this.recentCities = const [],
    this.hotCities = const [],
    this.selectedCode,
    this.locatedCity,
    this.onLocate,
    this.onSelected,
    this.height,
  });

  final List<ZCityOption> domesticCities;
  final List<ZCityOption> internationalCities;
  final List<ZCityOption> recentCities;
  final List<ZCityOption> hotCities;
  final String? selectedCode;
  final ZCityOption? locatedCity;
  final Future<ZCityOption?> Function()? onLocate;
  final ValueChanged<ZCityOption>? onSelected;
  final double? height;

  static const Key locateButtonKey = ValueKey<String>('z_city_locate_btn');

  @override
  State<ZCityPicker> createState() => _ZCityPickerState();
}

class _ZCityPickerState extends State<ZCityPicker> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  int _tabIndex = 0;
  String _query = '';
  bool _locating = false;
  bool _locateFailed = false;
  ZCityOption? _locatedCity;

  @override
  void initState() {
    super.initState();
    _locatedCity = widget.locatedCity;
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  List<ZCityOption> get _activeCities =>
      _tabIndex == 1 ? widget.internationalCities : widget.domesticCities;

  List<ZCityOption> get _filteredCities {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _activeCities;
    return _activeCities
        .where(
          (c) =>
              c.name.toLowerCase().contains(q) ||
              c.code.toLowerCase().contains(q) ||
              (c.subLabel?.toLowerCase().contains(q) ?? false),
        )
        .toList(growable: false);
  }

  Future<void> _handleLocate() async {
    if (widget.onLocate == null || _locating) return;
    setState(() {
      _locating = true;
      _locateFailed = false;
    });
    try {
      final result = await widget.onLocate!();
      if (!mounted) return;
      setState(() {
        _locating = false;
        if (result == null) {
          _locateFailed = true;
        } else {
          _locatedCity = result;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _locating = false;
        _locateFailed = true;
      });
    }
  }

  Widget _buildChip(
    BuildContext context, {
    Key? key,
    required String label,
    bool active = false,
    IconData? icon,
    required VoidCallback onTap,
  }) {
    final t = context.zTokens.cityPicker;
    return Semantics(
      button: true,
      selected: active,
      label: label,
      child: ZPressable(
        key: key,
        onTap: onTap,
        minHeight: t.minTouchTarget,
        minWidth: 72,
        normalColor: active ? t.chipActiveBg : t.chipBg,
        borderRadius: BorderRadius.circular(ZRadius.sm),
        semanticButton: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: ZSpacing.s3),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 14,
                  color: active ? t.chipActiveTextColor : t.chipTextColor,
                ),
                const SizedBox(width: ZSpacing.s1),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                  style: ZTextStyles.caption.copyWith(
                    color: active ? t.chipActiveTextColor : t.chipTextColor,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.cityPicker;
    final l10n = context.zL10n;
    final hasIntl = widget.internationalCities.isNotEmpty;
    final filtered = _filteredCities;
    final isSearching = _query.trim().isNotEmpty;

    final grouped = <String, List<ZCityOption>>{};
    for (final c in filtered) {
      final k = c.groupKey.toUpperCase();
      grouped.putIfAbsent(k, () => []).add(c);
    }
    final groupOrder = grouped.keys.toList()..sort();

    final listChildren = <Widget>[];
    if (!isSearching) {
      if (widget.onLocate != null || _locatedCity != null) {
        listChildren.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(
              ZSpacing.s4,
              ZSpacing.s3,
              ZSpacing.s4,
              ZSpacing.s2,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.cityPickerCurrentLocation,
                  textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                  style: ZTextStyles.caption.copyWith(
                    color: t.sectionHeaderColor,
                  ),
                ),
                const SizedBox(height: ZSpacing.s2),
                _buildChip(
                  context,
                  key: ZCityPicker.locateButtonKey,
                  label: _locating
                      ? l10n.cityPickerLocating
                      : (_locateFailed
                          ? l10n.cityPickerLocateFailed
                          : (_locatedCity?.name ??
                              l10n.cityPickerCurrentLocation)),
                  icon: Icons.my_location_rounded,
                  active: _locatedCity != null && !_locateFailed,
                  onTap: () {
                    if (_locatedCity != null && !_locateFailed && !_locating) {
                      widget.onSelected?.call(_locatedCity!);
                    } else {
                      _handleLocate();
                    }
                  },
                ),
              ],
            ),
          ),
        );
      }
      if (widget.recentCities.isNotEmpty && _tabIndex == 0) {
        listChildren.add(
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ZSpacing.s4,
              vertical: ZSpacing.s2,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.cityPickerRecentCities,
                  textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                  style: ZTextStyles.caption.copyWith(
                    color: t.sectionHeaderColor,
                  ),
                ),
                const SizedBox(height: ZSpacing.s2),
                Wrap(
                  spacing: ZSpacing.s2,
                  runSpacing: ZSpacing.s2,
                  children: [
                    for (final c in widget.recentCities)
                      _buildChip(
                        context,
                        label: c.name,
                        active: c.code == widget.selectedCode,
                        onTap: () => widget.onSelected?.call(c),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      }
      if (widget.hotCities.isNotEmpty && _tabIndex == 0) {
        listChildren.add(
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ZSpacing.s4,
              vertical: ZSpacing.s2,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.cityPickerHotCities,
                  textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                  style: ZTextStyles.caption.copyWith(
                    color: t.sectionHeaderColor,
                  ),
                ),
                const SizedBox(height: ZSpacing.s2),
                Wrap(
                  spacing: ZSpacing.s2,
                  runSpacing: ZSpacing.s2,
                  children: [
                    for (final c in widget.hotCities)
                      _buildChip(
                        context,
                        label: c.name,
                        active: c.code == widget.selectedCode,
                        onTap: () => widget.onSelected?.call(c),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      }
    }

    final sections = <ZIndexBarSection>[
      for (final gk in groupOrder)
        ZIndexBarSection(
          index: gk,
          children: [
            for (var i = 0; i < grouped[gk]!.length; i++)
              ZListTile(
                title: grouped[gk]![i].name,
                subtitle: grouped[gk]![i].subLabel,
                selected: grouped[gk]![i].code == widget.selectedCode,
                showDivider: i < grouped[gk]!.length - 1,
                onTap: () => widget.onSelected?.call(grouped[gk]![i]),
              ),
          ],
        ),
    ];

    return ColoredBox(
      color: t.bg,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              ZSpacing.s3,
              ZSpacing.s2,
              ZSpacing.s3,
              ZSpacing.s2,
            ),
            child: ZSearchBar(
              controller: _searchController,
              placeholder: l10n.cityPickerSearchHint,
              onChanged: (v) => setState(() => _query = v),
              onClear: () => setState(() => _query = ''),
            ),
          ),
          if (hasIntl)
            ZTabs(
              activeIndex: _tabIndex,
              border: true,
              tabs: [
                ZTabPane(title: l10n.cityPickerDomestic),
                ZTabPane(title: l10n.cityPickerInternational),
              ],
              onChange: (idx) => setState(() => _tabIndex = idx),
            ),
          Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: widget.height ?? t.listHeight,
              ),
              child: ZIndexBar(
                controller: _scrollController,
                headerSlivers: [
                  if (listChildren.isNotEmpty)
                    SliverToBoxAdapter(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: listChildren,
                      ),
                    ),
                ],
                sections: sections,
                stickyHeaders: true,
                showSidebar: groupOrder.length > 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 底部弹窗城市选择器（零内置城市 JSON，纯外部数据 + [onLocate] 原生定位回调槽位）。
abstract final class ZCityPickerSheet {
  static Future<ZCityOption?> show({
    required BuildContext context,
    required List<ZCityOption> domesticCities,
    List<ZCityOption> internationalCities = const [],
    List<ZCityOption> recentCities = const [],
    List<ZCityOption> hotCities = const [],
    String? title,
    String? selectedCode,
    ZCityOption? locatedCity,
    Future<ZCityOption?> Function()? onLocate,
  }) {
    final l10n = context.zL10n;
    return showZBottomSheet<ZCityOption>(
      context: context,
      title: title ?? l10n.cityPickerTitle,
      showCloseButton: true,
      builder: (sheetContext) => ZCityPicker(
        domesticCities: domesticCities,
        internationalCities: internationalCities,
        recentCities: recentCities,
        hotCities: hotCities,
        selectedCode: selectedCode,
        locatedCity: locatedCity,
        onLocate: onLocate,
        onSelected: (city) {
          if (Navigator.of(sheetContext).canPop()) {
            Navigator.of(sheetContext).pop(city);
          }
        },
      ),
    );
  }
}
