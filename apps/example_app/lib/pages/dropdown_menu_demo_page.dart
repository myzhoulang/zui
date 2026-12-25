import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// DropdownMenu 下拉筛选菜单演示页（7 组示例：通栏锚点、卡片内嵌对齐、副标题/禁用项、复杂组合筛选、受控控制器、禁用与高亮列、向上展开）。
class DropdownMenuDemoPage extends StatefulWidget {
  const DropdownMenuDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  State<DropdownMenuDemoPage> createState() => _DropdownMenuDemoPageState();
}

class _DropdownMenuDemoPageState extends State<DropdownMenuDemoPage> {
  String _sort = 'default';
  String _cabin = 'all';
  String _cardSort = 'default';
  String _cardCabin = 'all';
  String _policy = 'all';
  Set<String> _filters = {'direct'};
  RangeValues _price = const RangeValues(300, 1200);
  String _ctrlSort = 'smart';
  String _upValue = 'morning';

  final ZDropdownMenuController _menuController = ZDropdownMenuController();

  @override
  void dispose() {
    _menuController.dispose();
    super.dispose();
  }

  String _sortTitle(String key) => switch (key) {
        'price' => '价格最低',
        'time' => '出发最早',
        _ => '综合排序',
      };

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    const sectionHPadding = EdgeInsets.symmetric(horizontal: ZSpacing.s4);

    return DemoPageScaffold(
      title: isZh ? 'DropdownMenu 下拉菜单' : 'DropdownMenu',
      themeController: widget.themeController,
      padding: const EdgeInsets.only(bottom: ZSpacing.s6 * 2),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '锚点弹出与筛选面板' : 'Anchored Dropdown & Custom Panel',
            description: isZh
                ? '通栏场景自然铺满屏宽，基于 OverlayPortal 精准定位，支持安全区裁切、遮罩与 Esc 关闭'
                : 'Full-width anchoring via OverlayPortal with safe-area clamping and Esc/scrim dismiss',
            titlePadding: const EdgeInsets.fromLTRB(
              ZSpacing.s4,
              ZSpacing.s4,
              ZSpacing.s4,
              ZSpacing.s3,
            ),
            child: ZDropdownMenu(
              items: [
                ZDropdownMenuItem<Object?>(
                  title: _sortTitle(_sort),
                  value: _sort,
                  isActive: _sort != 'default',
                  options: const [
                    ZDropdownOption(value: 'default', label: '综合排序'),
                    ZDropdownOption(value: 'price', label: '价格最低'),
                    ZDropdownOption(value: 'time', label: '出发最早'),
                  ],
                  onChanged: (v) => setState(() => _sort = v as String),
                ),
                ZDropdownMenuItem<Object?>(
                  title: _cabin == 'all' ? '全部舱位' : '公务/头等',
                  value: _cabin,
                  isActive: _cabin != 'all',
                  options: const [
                    ZDropdownOption(value: 'all', label: '全部舱位'),
                    ZDropdownOption(value: 'biz', label: '公务/头等'),
                  ],
                  onChanged: (v) => setState(() => _cabin = v as String),
                ),
                ZDropdownMenuItem<Object?>(
                  title: '更多筛选',
                  contentBuilder: (ctx, close) => Padding(
                    padding: const EdgeInsets.all(ZSpacing.s4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          '可在此嵌入自定义筛选表单',
                          textHeightBehavior:
                              ZTextStyles.defaultTextHeightBehavior,
                          style: ZTextStyles.body.copyWith(
                            color: ctx.zTokens.textSecondary,
                          ),
                        ),
                        const SizedBox(height: ZSpacing.s3),
                        ZBaseButton(
                          label: '确定筛选',
                          onPressed: close,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: sectionHPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DemoSection(
                  title: isZh
                      ? '卡片内嵌（边界严丝合缝）'
                      : 'Card-Inset (Flush Alignment)',
                  description: isZh
                      ? '面板与遮罩自动贴合触发栏左右边界，选中态采用纯净底色与主色勾选'
                      : 'Panel and scrim align flush with the anchor card edges using clean checkmark selection',
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: t.surface,
                      borderRadius: BorderRadius.circular(ZRadius.md),
                      border: Border.all(color: t.border, width: 1),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(ZRadius.md),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ZDropdownMenu(
                            items: [
                              ZDropdownMenuItem<Object?>(
                                title: _sortTitle(_cardSort),
                                value: _cardSort,
                                isActive: _cardSort != 'default',
                                options: const [
                                  ZDropdownOption(
                                    value: 'default',
                                    label: '综合排序',
                                  ),
                                  ZDropdownOption(
                                    value: 'price',
                                    label: '价格最低',
                                  ),
                                  ZDropdownOption(
                                    value: 'time',
                                    label: '出发最早',
                                  ),
                                ],
                                onChanged: (v) =>
                                    setState(() => _cardSort = v as String),
                              ),
                              ZDropdownMenuItem<Object?>(
                                title: _cardCabin == 'all' ? '全部舱位' : '公务/头等',
                                value: _cardCabin,
                                isActive: _cardCabin != 'all',
                                options: const [
                                  ZDropdownOption(value: 'all', label: '全部舱位'),
                                  ZDropdownOption(value: 'biz', label: '公务/头等'),
                                ],
                                onChanged: (v) =>
                                    setState(() => _cardCabin = v as String),
                              ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.all(ZSpacing.s4),
                            child: Text(
                              isZh
                                  ? '卡片内容区域：展开上方菜单可观察下拉面板左右边界与卡片完全对齐。'
                                  : 'Card body: open the menu above to see the panel align flush with the card edges.',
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
                  ),
                ),
                DemoSection(
                  title: isZh ? '副标题与禁用选项' : 'Subtitles & Disabled Options',
                  description: isZh
                      ? '每个下拉选项支持 subtitle 补充差标说明及 disabled 锁定'
                      : 'Options support subtitles and disabled locking',
                  child: ZDropdownMenu(
                    items: [
                      ZDropdownMenuItem<Object?>(
                        title: _policy == 'all'
                            ? '全部房型'
                            : (_policy == 'in' ? '差规内' : '协议价'),
                        value: _policy,
                        isActive: _policy != 'all',
                        options: const [
                          ZDropdownOption(
                            value: 'all',
                            label: '全部房型',
                            subtitle: '不限企业差标与协议价',
                          ),
                          ZDropdownOption(
                            value: 'in',
                            label: '仅看差规内',
                            subtitle: '无需主管审批，自动企业月结',
                          ),
                          ZDropdownOption(
                            value: 'corp',
                            label: '企业协议价',
                            subtitle: '享免费取消与含早权益',
                          ),
                          ZDropdownOption(
                            value: 'vip',
                            label: '行政套房（无权限）',
                            subtitle: '需总监级以上审批开通',
                            disabled: true,
                          ),
                        ],
                        onChanged: (v) => setState(() => _policy = v as String),
                      ),
                    ],
                  ),
                ),
                DemoSection(
                  title: isZh ? '商旅组合筛选面板（内嵌组件）' : 'Composite Filter Panel',
                  description: isZh
                      ? '在 contentBuilder 中组合 ZFilterChipGroup 与 ZRangeSlider'
                      : 'Compose ZFilterChipGroup and ZRangeSlider inside panel',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ZDropdownMenu(
                        items: [
                          ZDropdownMenuItem<Object?>(
                            title: isZh
                                ? '筛选（${_filters.length}）'
                                : 'Filters (${_filters.length})',
                            isActive: _filters.isNotEmpty,
                            contentBuilder: (ctx, close) => StatefulBuilder(
                              builder: (ctx, setPanelState) => Padding(
                                padding: const EdgeInsets.all(ZSpacing.s4),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      isZh ? '出行偏好' : 'Preferences',
                                      style: ZTextStyles.caption.copyWith(
                                        color: t.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: ZSpacing.s2),
                                    ZFilterChipGroup<String>(
                                      values: _filters,
                                      options: const [
                                        ZFilterChipOption(
                                          value: 'direct',
                                          label: '仅看直飞',
                                        ),
                                        ZFilterChipOption(
                                          value: 'refund',
                                          label: '免费退改',
                                        ),
                                        ZFilterChipOption(
                                          value: 'meal',
                                          label: '含餐食',
                                        ),
                                        ZFilterChipOption(
                                          value: 'invoice',
                                          label: '可开专票',
                                        ),
                                      ],
                                      onChanged: (next) {
                                        setPanelState(() => _filters = next);
                                        setState(() => _filters = next);
                                      },
                                    ),
                                    const SizedBox(height: ZSpacing.s3),
                                    Text(
                                      isZh
                                          ? '价格区间：¥${_price.start.round()} - ¥${_price.end.round()}'
                                          : 'Price: ¥${_price.start.round()} - ¥${_price.end.round()}',
                                      style: ZTextStyles.caption.copyWith(
                                        color: t.textSecondary,
                                      ),
                                    ),
                                    ZRangeSlider(
                                      values: _price,
                                      min: 0,
                                      max: 2000,
                                      step: 100,
                                      onChanged: (v) {
                                        setPanelState(() => _price = v);
                                        setState(() => _price = v);
                                      },
                                    ),
                                    const SizedBox(height: ZSpacing.s3),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: ZBaseButton(
                                            label: isZh ? '重置' : 'Reset',
                                            type: ZBaseButtonType.secondary,
                                            onPressed: () {
                                              setPanelState(() {
                                                _filters = {};
                                                _price = const RangeValues(
                                                  0,
                                                  2000,
                                                );
                                              });
                                              setState(() {
                                                _filters = {};
                                                _price = const RangeValues(
                                                  0,
                                                  2000,
                                                );
                                              });
                                            },
                                          ),
                                        ),
                                        const SizedBox(width: ZSpacing.s2),
                                        Expanded(
                                          child: ZBaseButton(
                                            label: isZh ? '应用' : 'Apply',
                                            onPressed: close,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: ZSpacing.s2),
                        child: Text(
                          isZh
                              ? '已选：${_filters.isEmpty ? '无' : _filters.join(' / ')} · ¥${_price.start.round()}-¥${_price.end.round()}'
                              : 'Active: ${_filters.length} · ¥${_price.start.round()}-¥${_price.end.round()}',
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
                DemoSection(
                  title: isZh ? '受控控制器（外部触发）' : 'Programmatic Controller',
                  description: isZh
                      ? '通过 ZDropdownMenuController 外部展开或收起指定列'
                      : 'Open and close menus via ZDropdownMenuController',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ZDropdownMenu(
                        controller: _menuController,
                        items: [
                          ZDropdownMenuItem<Object?>(
                            title: _ctrlSort == 'smart' ? '智能推荐' : '耗时最短',
                            value: _ctrlSort,
                            options: const [
                              ZDropdownOption(value: 'smart', label: '智能推荐'),
                              ZDropdownOption(value: 'fast', label: '耗时最短'),
                            ],
                            onChanged: (v) =>
                                setState(() => _ctrlSort = v as String),
                          ),
                          const ZDropdownMenuItem<Object?>(
                            title: '站点',
                            options: [
                              ZDropdownOption(value: 'all', label: '全部站点'),
                              ZDropdownOption(value: 'east', label: '杭州东站'),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: ZSpacing.s2),
                      Row(
                        children: [
                          Expanded(
                            child: ZBaseButton(
                              label: isZh ? '展开第 1 列' : 'Open Col 1',
                              size: ZBaseButtonSize.sm,
                              type: ZBaseButtonType.secondary,
                              onPressed: () => _menuController.open(0),
                            ),
                          ),
                          const SizedBox(width: ZSpacing.s2),
                          Expanded(
                            child: ZBaseButton(
                              label: isZh ? '全部收起' : 'Close All',
                              size: ZBaseButtonSize.sm,
                              type: ZBaseButtonType.secondary,
                              onPressed: _menuController.close,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                DemoSection(
                  title: isZh ? '禁用列与激活高亮态' : 'Disabled & Highlighted Column',
                  description: isZh
                      ? '单独锁定无权限筛选列，同时高亮已生效列'
                      : 'Mix active highlighted columns with disabled columns',
                  child: ZDropdownMenu(
                    items: const [
                      ZDropdownMenuItem<Object?>(
                        title: '已生效条件',
                        isActive: true,
                      ),
                      ZDropdownMenuItem<Object?>(
                        title: '不可用',
                        disabled: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '向上展开模式（direction: up）' : 'Expand Upward',
            description: isZh
                ? '适合页面底部固定筛选条，面板从触发栏上方弹出'
                : 'Useful for bottom-anchored filter toolbars',
            titlePadding: const EdgeInsets.fromLTRB(
              ZSpacing.s4,
              ZSpacing.s4,
              ZSpacing.s4,
              ZSpacing.s3,
            ),
            child: ZDropdownMenu(
              direction: ZDropdownDirection.up,
              items: [
                ZDropdownMenuItem<Object?>(
                  title: _upValue == 'morning' ? '上午出发' : '下午出发',
                  value: _upValue,
                  options: const [
                    ZDropdownOption(
                      value: 'morning',
                      label: '上午出发 (06-12)',
                    ),
                    ZDropdownOption(
                      value: 'afternoon',
                      label: '下午出发 (12-18)',
                    ),
                    ZDropdownOption(
                      value: 'evening',
                      label: '晚间出发 (18-24)',
                    ),
                  ],
                  onChanged: (v) => setState(() => _upValue = v as String),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
