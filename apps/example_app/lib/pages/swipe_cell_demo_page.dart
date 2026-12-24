import 'package:flutter/material.dart';
import 'package:zui/zui.dart';

import '../widgets/demo_scaffold.dart';

/// SwipeCell 滑动操作单元格演示页。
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
  final List<String> _items = ['杭州东 → 上海虹桥 G7502', '上海 → 北京南 G12', '北京首都 → 深圳宝安 CA1307'];

  @override
  Widget build(BuildContext context) {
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
            child: ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(ZRadius.lg)),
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
                        subtitle: isZh ? '向左滑动查看更多操作' : 'Swipe left for actions',
                        showDivider: i < _items.length - 1,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
