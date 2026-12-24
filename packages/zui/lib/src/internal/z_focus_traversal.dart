import 'package:flutter/material.dart';

/// 复合控件（如 `ZTabs`、`ZRadioGroup`、`ZCheckboxGroup`）的统一键盘焦点组。
///
/// 提供：
/// - 单一 Tab 停靠点（Roving Tab）：Tab 进入复合控件一次，再次 Tab 离开复合控件；
/// - 方向键循环遍历：在组内可聚焦子项间移动焦点，自动跳过禁用项并支持首尾循环。
class ZCompositeFocusGroup extends StatefulWidget {
  const ZCompositeFocusGroup({
    super.key,
    required this.child,
    required this.axis,
    this.allowCrossAxisArrows = false,
    this.preferredEnabledIndex = 0,
    this.rovingTab = true,
  });

  final Widget child;
  final Axis axis;
  final bool allowCrossAxisArrows;
  final int preferredEnabledIndex;
  final bool rovingTab;

  @override
  State<ZCompositeFocusGroup> createState() => _ZCompositeFocusGroupState();
}

class _ZCompositeFocusGroupState extends State<ZCompositeFocusGroup> {
  final FocusNode _groupNode = FocusNode(
    debugLabel: 'ZCompositeFocusGroup',
    canRequestFocus: false,
    skipTraversal: true,
  );

  @override
  void dispose() {
    _groupNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FocusTraversalGroup(
      policy: ZCompositeFocusTraversalPolicy(
        groupNode: _groupNode,
        axis: widget.axis,
        allowCrossAxisArrows: widget.allowCrossAxisArrows,
        preferredEnabledIndex: widget.preferredEnabledIndex,
        rovingTab: widget.rovingTab,
      ),
      child: Focus(
        focusNode: _groupNode,
        canRequestFocus: false,
        skipTraversal: true,
        child: widget.child,
      ),
    );
  }
}

/// 复合控件方向键遍历与 Roving Tab 策略。
class ZCompositeFocusTraversalPolicy extends ReadingOrderTraversalPolicy {
  ZCompositeFocusTraversalPolicy({
    required this.groupNode,
    required this.axis,
    this.allowCrossAxisArrows = false,
    this.preferredEnabledIndex = 0,
    this.rovingTab = true,
  });

  final FocusNode groupNode;
  final Axis axis;
  final bool allowCrossAxisArrows;
  final int preferredEnabledIndex;
  final bool rovingTab;

  List<FocusNode> _collectMembers() {
    return groupNode.traversalDescendants
        .where((node) => node.canRequestFocus && !node.skipTraversal)
        .toList(growable: false);
  }

  @override
  Iterable<FocusNode> sortDescendants(
    Iterable<FocusNode> descendants,
    FocusNode currentNode,
  ) {
    final ordered = descendants.toList(growable: false);
    if (!rovingTab || ordered.isEmpty) {
      return ordered;
    }
    if (ordered.contains(currentNode)) {
      return <FocusNode>[currentNode];
    }
    final targetIndex = preferredEnabledIndex.clamp(0, ordered.length - 1);
    return <FocusNode>[ordered[targetIndex]];
  }

  int _stepForDirection(TraversalDirection direction) {
    switch (axis) {
      case Axis.horizontal:
        switch (direction) {
          case TraversalDirection.right:
            return 1;
          case TraversalDirection.left:
            return -1;
          case TraversalDirection.down:
            return allowCrossAxisArrows ? 1 : 0;
          case TraversalDirection.up:
            return allowCrossAxisArrows ? -1 : 0;
        }
      case Axis.vertical:
        switch (direction) {
          case TraversalDirection.down:
            return 1;
          case TraversalDirection.up:
            return -1;
          case TraversalDirection.right:
            return allowCrossAxisArrows ? 1 : 0;
          case TraversalDirection.left:
            return allowCrossAxisArrows ? -1 : 0;
        }
    }
  }

  @override
  bool inDirection(FocusNode currentNode, TraversalDirection direction) {
    final step = _stepForDirection(direction);
    if (step == 0) {
      return super.inDirection(currentNode, direction);
    }

    final members = _collectMembers();
    if (members.isEmpty) {
      return false;
    }

    final currentIndex = members.indexOf(currentNode);
    if (currentIndex == -1) {
      return super.inDirection(currentNode, direction);
    }

    final nextIndex = (currentIndex + step + members.length) % members.length;
    final target = members[nextIndex];
    target.requestFocus();
    final targetContext = target.context;
    if (targetContext != null) {
      Scrollable.ensureVisible(
        targetContext,
        alignmentPolicy: step > 0
            ? ScrollPositionAlignmentPolicy.keepVisibleAtEnd
            : ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      );
    }
    return true;
  }
}
