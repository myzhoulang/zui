import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// SwipeCell 滑动操作单元格演示页（6 组示例：左滑与互斥收起、双向滑动、四色调与二次确认、受控控制器、禁用态、组合行程卡）。
class SwipeCellDemoPage extends StatefulWidget {
  const SwipeCellDemoPage({
    super.key,
    required this.themeController,
  });

  final ZThemeController themeController;

  @override
  State<SwipeCellDemoPage> createState() => _SwipeCellDemoPageState();
}

class _SwipeCellDemoPageState extends State<SwipeCellDemoPage> {
  final ZSwipeCellGroupController _group = ZSwipeCellGroupController();
  final ZSwipeCellController _ctrl = ZSwipeCellController();
  static const _seedItems = [
    '杭州东 → 上海虹桥 G7502',
    '上海 → 北京南 G12',
    '北京首都 → 深圳宝安 CA1307',
  ];
  List<String> _items = List<String>.from(_seedItems);
  String _ctrlStatus = 'closed';

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(_onCtrlChanged);
  }

  void _onCtrlChanged() {
    if (!mounted) return;
    setState(() {
      _ctrlStatus = _ctrl.openSide?.name ?? 'closed';
    });
  }

  @override
  void dispose() {
    _ctrl
      ..removeListener(_onCtrlChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final isZh = Localizations.localeOf(context).languageCode == 'zh';

    return DemoPageScaffold(
      title: isZh ? 'SwipeCell 滑动操作' : 'SwipeCell',
      themeController: widget.themeController,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            title: isZh ? '左滑操作与组级互斥收起' : 'Swipe Actions & Group Close',
            description: isZh
                ? '向左滑动列表项呼出置顶/删除按钮，打开另一项时自动收起前一项'
                : 'Swipe left to reveal actions; opening another row closes the previous one',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.all(
                    Radius.circular(ZRadius.lg),
                  ),
                  child: Column(
                    children: [
                      for (var i = 0; i < _items.length; i++)
                        ZSwipeCell(
                          key: ValueKey(_items[i]),
                          groupController: _group,
                          rightActions: [
                            ZSwipeAction(
                              label: isZh ? '置顶' : 'Pin',
                              tone: ZSwipeActionTone.primary,
                              onPressed: () => showZToast(context, '已置顶'),
                            ),
                            ZSwipeAction(
                              label: isZh ? '删除' : 'Delete',
                              tone: ZSwipeActionTone.danger,
                              onPressed: () {
                                setState(() => _items.removeAt(i));
                                showZToast(context, '已删除');
                              },
                            ),
                          ],
                          child: ZListTile(
                            title: _items[i],
                            subtitle: isZh
                                ? '向左滑动查看更多操作'
                                : 'Swipe left for actions',
                            showDivider: i < _items.length - 1,
                          ),
                        ),
                    ],
                  ),
                ),
                if (_items.length < _seedItems.length)
                  Padding(
                    padding: const EdgeInsets.only(top: ZSpacing.s2),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: ZBaseButton(
                        label: isZh ? '恢复已删除列表' : 'Restore Items',
                        size: ZBaseButtonSize.sm,
                        type: ZBaseButtonType.secondary,
                        onPressed: () => setState(
                          () => _items = List<String>.from(_seedItems),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '双向滑动（左右操作栏）' : 'Bidirectional Swipe',
            description: isZh
                ? '右滑快速“标为已读”，左滑“收藏”或“删除”'
                : 'Swipe right for mark-read, left for star/delete',
            child: ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(ZRadius.lg)),
              child: ZSwipeCell(
                leftActions: [
                  ZSwipeAction(
                    label: isZh ? '已读' : 'Read',
                    icon: Icons.done_all_rounded,
                    tone: ZSwipeActionTone.primary,
                    onPressed: () => showZToast(context, '已标为已读'),
                  ),
                ],
                rightActions: [
                  ZSwipeAction(
                    label: isZh ? '收藏' : 'Star',
                    icon: Icons.star_outline_rounded,
                    tone: ZSwipeActionTone.warning,
                    onPressed: () => showZToast(context, '已收藏'),
                  ),
                  ZSwipeAction(
                    label: isZh ? '归档' : 'Archive',
                    icon: Icons.archive_outlined,
                    tone: ZSwipeActionTone.neutral,
                    onPressed: () => showZToast(context, '已归档'),
                  ),
                ],
                child: const ZListTile(
                  title: '差旅审批通知：往返机票待复核',
                  subtitle: '左右滑动体验双向操作栏',
                  showDivider: false,
                ),
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '二次确认（autoClose: false）' : 'Async Confirm Delete',
            description: isZh
                ? '点击删除保持展开状态，弹窗确认后再收起'
                : 'Keeps cell open until dialog confirms deletion',
            child: ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(ZRadius.lg)),
              child: ZSwipeCell(
                rightActions: [
                  ZSwipeAction(
                    label: isZh ? '删除' : 'Delete',
                    icon: Icons.delete_outline_rounded,
                    tone: ZSwipeActionTone.danger,
                    autoClose: false,
                    onPressed: () async {
                      final ok = await ZDialog.confirm(
                        context: context,
                        title: isZh ? '确认删除' : 'Confirm Delete',
                        message: isZh ? '删除后不可恢复，是否继续？' : 'Proceed?',
                        danger: true,
                      );
                      if (ok == true && context.mounted) {
                        showZToast(context, '已确认删除');
                      }
                    },
                  ),
                ],
                child: const ZListTile(
                  title: '酒店预订草稿 · 西湖商务酒店',
                  subtitle: '左滑点击删除弹出确认框',
                  showDivider: false,
                ),
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '受控控制器（外部展开/收起）' : 'Programmatic Controller',
            description: isZh
                ? '通过 ZSwipeCellController 精确控制展开方向并监听状态'
                : 'Drive left/right/close programmatically',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.all(
                    Radius.circular(ZRadius.lg),
                  ),
                  child: ZSwipeCell(
                    controller: _ctrl,
                    leftActions: [
                      ZSwipeAction(
                        label: isZh ? '赞同' : 'OK',
                        tone: ZSwipeActionTone.primary,
                        onPressed: () {},
                      ),
                    ],
                    rightActions: [
                      ZSwipeAction(
                        label: isZh ? '驳回' : 'Reject',
                        tone: ZSwipeActionTone.danger,
                        onPressed: () {},
                      ),
                    ],
                    child: ZListTile(
                      title: '受控行 · 当前状态：$_ctrlStatus',
                      subtitle: '使用下方按钮触发展开或收起',
                      showDivider: false,
                    ),
                  ),
                ),
                const SizedBox(height: ZSpacing.s2),
                Row(
                  children: [
                    Expanded(
                      child: ZBaseButton(
                        label: isZh ? '展开左侧' : 'Open Left',
                        size: ZBaseButtonSize.sm,
                        type: ZBaseButtonType.secondary,
                        onPressed: _ctrl.openLeft,
                      ),
                    ),
                    const SizedBox(width: ZSpacing.s2),
                    Expanded(
                      child: ZBaseButton(
                        label: isZh ? '展开右侧' : 'Open Right',
                        size: ZBaseButtonSize.sm,
                        type: ZBaseButtonType.secondary,
                        onPressed: _ctrl.openRight,
                      ),
                    ),
                    const SizedBox(width: ZSpacing.s2),
                    Expanded(
                      child: ZBaseButton(
                        label: isZh ? '收起' : 'Close',
                        size: ZBaseButtonSize.sm,
                        type: ZBaseButtonType.secondary,
                        onPressed: _ctrl.close,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          DemoSection(
            title: isZh ? '禁用滑动锁定态' : 'Disabled Swipe',
            description: isZh
                ? '已出票或不可变更订单可设置 disabled: true 禁止滑出'
                : 'Lock immutable orders with disabled: true',
            child: const ClipRRect(
              borderRadius: BorderRadius.all(Radius.circular(ZRadius.lg)),
              child: ZSwipeCell(
                disabled: true,
                rightActions: [
                  ZSwipeAction(label: '删除', tone: ZSwipeActionTone.danger),
                ],
                child: ZListTile(
                  title: '已核销订单 #90218（禁止滑动）',
                  subtitle: '财务已归档',
                  showDivider: false,
                ),
              ),
            ),
          ),
          DemoSection(
            title: isZh ? '组合 ZJourneyCard 订单滑出' : 'With ZJourneyCard',
            description: isZh
                ? '商旅订单列表左滑快捷“改签”或“退票”'
                : 'Swipe an itinerary card to rebook or refund',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(ZRadius.lg),
              child: ColoredBox(
                color: t.surface,
                child: ZSwipeCell(
                  rightActions: [
                    ZSwipeAction(
                      label: isZh ? '改签' : 'Change',
                      tone: ZSwipeActionTone.primary,
                      onPressed: () => showZToast(context, '进入改签流程'),
                    ),
                    ZSwipeAction(
                      label: isZh ? '退票' : 'Refund',
                      tone: ZSwipeActionTone.danger,
                      onPressed: () => showZToast(context, '进入退票流程'),
                    ),
                  ],
                  child: const ZJourneyCard(
                    departureTime: '08:30',
                    departureStation: '杭州东',
                    arrivalTime: '13:05',
                    arrivalStation: '北京南',
                    durationText: '4h35m',
                    carrierText: 'G12 复兴号',
                    priceText: '¥538',
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
