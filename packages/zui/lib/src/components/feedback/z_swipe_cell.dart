import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../core/theme/theme.dart';
import '../../internal/z_pressable.dart';

/// 滑动操作按钮色调。
enum ZSwipeActionTone { neutral, primary, warning, danger }

/// 滑动展开方向。
enum ZSwipeSide { left, right }

/// 滑动操作项定义。
class ZSwipeAction {
  const ZSwipeAction({
    required this.label,
    this.icon,
    this.tone = ZSwipeActionTone.neutral,
    this.width,
    this.onPressed,
    this.autoClose = true,
  });

  final String label;
  final IconData? icon;
  final ZSwipeActionTone tone;
  final double? width;
  final VoidCallback? onPressed;
  final bool autoClose;
}

/// 单个 [ZSwipeCell] 控制器。
class ZSwipeCellController extends ChangeNotifier {
  VoidCallback? _openLeft;
  VoidCallback? _openRight;
  VoidCallback? _close;
  ZSwipeSide? _openSide;

  ZSwipeSide? get openSide => _openSide;
  bool get isOpen => _openSide != null;

  void _attach({
    required VoidCallback openLeft,
    required VoidCallback openRight,
    required VoidCallback close,
  }) {
    _openLeft = openLeft;
    _openRight = openRight;
    _close = close;
  }

  void _detach() {
    _openLeft = null;
    _openRight = null;
    _close = null;
  }

  void _setSide(ZSwipeSide? side) {
    if (_openSide == side) return;
    _openSide = side;
    notifyListeners();
  }

  void openLeft() => _openLeft?.call();
  void openRight() => _openRight?.call();
  void close() => _close?.call();
}

/// 组控制器：同一时间仅保持一个 [ZSwipeCell] 处于展开状态。
class ZSwipeCellGroupController {
  ZSwipeCellController? _currentOpen;

  void _notifyOpened(ZSwipeCellController cell) {
    if (_currentOpen != null && !identical(_currentOpen, cell)) {
      _currentOpen!.close();
    }
    _currentOpen = cell;
  }

  void _notifyClosed(ZSwipeCellController cell) {
    if (identical(_currentOpen, cell)) {
      _currentOpen = null;
    }
  }

  void closeAll() {
    _currentOpen?.close();
    _currentOpen = null;
  }
}

/// 跨端通用滑动操作单元格（兼容竖向 ListView 手势竞技、组级互斥关闭、点击收起与自定义 Semantics）。
/// 仅引用组件层 tokens（`context.zTokens.swipeCell`）。
class ZSwipeCell extends StatefulWidget {
  const ZSwipeCell({
    super.key,
    required this.child,
    this.leftActions = const [],
    this.rightActions = const [],
    this.controller,
    this.groupController,
    this.disabled = false,
    this.onOpen,
    this.onClose,
  });

  final Widget child;
  final List<ZSwipeAction> leftActions;
  final List<ZSwipeAction> rightActions;
  final ZSwipeCellController? controller;
  final ZSwipeCellGroupController? groupController;
  final bool disabled;
  final ValueChanged<ZSwipeSide>? onOpen;
  final VoidCallback? onClose;

  static Key actionKey(ZSwipeSide side, int index) =>
      ValueKey<String>('z_swipe_${side.name}_$index');

  @override
  State<ZSwipeCell> createState() => _ZSwipeCellState();
}

class _ZSwipeCellState extends State<ZSwipeCell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  ZSwipeCellController? _ownedController;
  double _offset = 0; // >0 shows left actions, <0 shows right actions
  double _dragStartOffset = 0;
  double _snapFrom = 0;
  double _snapTo = 0;

  ZSwipeCellController get _controller {
    if (widget.controller != null) return widget.controller!;
    _ownedController ??= ZSwipeCellController();
    return _ownedController!;
  }

  double _actionsWidth(List<ZSwipeAction> actions, ZSwipeCellTokens t) {
    var total = 0.0;
    for (final a in actions) {
      total += a.width ?? t.actionMinWidth;
    }
    return total;
  }

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: ZMotion.normal)
      ..addListener(_handleTick);
    _attachController();
  }

  void _attachController() {
    _controller._attach(
      openLeft: () => _openSide(ZSwipeSide.left),
      openRight: () => _openSide(ZSwipeSide.right),
      close: _close,
    );
  }

  @override
  void didUpdateWidget(ZSwipeCell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?._detach();
      _attachController();
    }
  }

  @override
  void dispose() {
    widget.groupController?._notifyClosed(_controller);
    _controller._detach();
    _ownedController?.dispose();
    _anim
      ..removeListener(_handleTick)
      ..dispose();
    super.dispose();
  }

  void _handleTick() {
    setState(() {
      _offset = _snapFrom +
          (_snapTo - _snapFrom) * Curves.easeOutCubic.transform(_anim.value);
    });
  }

  void _animateTo(double target, ZSwipeSide? side) {
    _snapFrom = _offset;
    _snapTo = target;
    _controller._setSide(side);
    if (side != null) {
      widget.groupController?._notifyOpened(_controller);
      widget.onOpen?.call(side);
    } else {
      widget.groupController?._notifyClosed(_controller);
      widget.onClose?.call();
    }
    _anim
      ..reset()
      ..forward();
  }

  void _openSide(ZSwipeSide side) {
    if (!mounted) return;
    final t = context.zTokens.swipeCell;
    if (side == ZSwipeSide.left && widget.leftActions.isNotEmpty) {
      _animateTo(_actionsWidth(widget.leftActions, t), ZSwipeSide.left);
    } else if (side == ZSwipeSide.right && widget.rightActions.isNotEmpty) {
      _animateTo(-_actionsWidth(widget.rightActions, t), ZSwipeSide.right);
    }
  }

  void _close() {
    if (_offset == 0 && _controller.openSide == null) return;
    _animateTo(0, null);
  }

  (Color, Color) _colors(ZSwipeActionTone tone, ZSwipeCellTokens t) {
    return switch (tone) {
      ZSwipeActionTone.neutral => (t.neutralBg, t.neutralText),
      ZSwipeActionTone.primary => (t.primaryBg, t.primaryText),
      ZSwipeActionTone.warning => (t.warningBg, t.warningText),
      ZSwipeActionTone.danger => (t.dangerBg, t.dangerText),
    };
  }

  Widget _buildActionStrip(
    List<ZSwipeAction> actions,
    ZSwipeSide side,
    ZSwipeCellTokens t,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < actions.length; i++)
          Builder(
            builder: (_) {
              final action = actions[i];
              final (bg, fg) = _colors(action.tone, t);
              return SizedBox(
                width: action.width ?? t.actionMinWidth,
                child: ZPressable(
                  key: ZSwipeCell.actionKey(side, i),
                  normalColor: bg,
                  pressedOpacity: 0.85,
                  minHeight: 44,
                  semanticLabel: action.label,
                  onTap: () {
                    if (action.autoClose) _close();
                    action.onPressed?.call();
                  },
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: ZSpacing.s2,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (action.icon != null) ...[
                            Icon(action.icon, size: 18, color: fg),
                            const SizedBox(height: 2),
                          ],
                          Text(
                            action.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textHeightBehavior:
                                ZTextStyles.defaultTextHeightBehavior,
                            style: ZTextStyles.caption.copyWith(color: fg),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.swipeCell;
    final leftW = _actionsWidth(widget.leftActions, t);
    final rightW = _actionsWidth(widget.rightActions, t);
    final hasAny = leftW > 0 || rightW > 0;

    final customActions = <CustomSemanticsAction, VoidCallback>{
      for (final a in [...widget.leftActions, ...widget.rightActions])
        if (a.onPressed != null)
          CustomSemanticsAction(label: a.label): a.onPressed!,
    };

    return Semantics(
      customSemanticsActions:
          widget.disabled || customActions.isEmpty ? null : customActions,
      child: ClipRect(
        child: Stack(
          children: [
            if (leftW > 0)
              Positioned(
                top: 0,
                bottom: 0,
                left: 0,
                width: leftW,
                child: _buildActionStrip(
                  widget.leftActions,
                  ZSwipeSide.left,
                  t,
                ),
              ),
            if (rightW > 0)
              Positioned(
                top: 0,
                bottom: 0,
                right: 0,
                width: rightW,
                child: _buildActionStrip(
                  widget.rightActions,
                  ZSwipeSide.right,
                  t,
                ),
              ),
            Transform.translate(
              offset: Offset(_offset, 0),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _controller.isOpen ? _close : null,
                onHorizontalDragStart: widget.disabled || !hasAny
                    ? null
                    : (_) {
                        _anim.stop();
                        _dragStartOffset = _offset;
                      },
                onHorizontalDragUpdate: widget.disabled || !hasAny
                    ? null
                    : (d) {
                        setState(() {
                          _offset =
                              (_offset + d.delta.dx).clamp(-rightW, leftW);
                        });
                      },
                onHorizontalDragEnd: widget.disabled || !hasAny
                    ? null
                    : (d) {
                        final vx = d.velocity.pixelsPerSecond.dx;
                        if (leftW > 0 &&
                            (_offset > leftW * 0.5 ||
                                (vx > 300 && _offset > _dragStartOffset))) {
                          _animateTo(leftW, ZSwipeSide.left);
                        } else if (rightW > 0 &&
                            (_offset < -rightW * 0.5 ||
                                (vx < -300 && _offset < _dragStartOffset))) {
                          _animateTo(-rightW, ZSwipeSide.right);
                        } else {
                          _animateTo(0, null);
                        }
                      },
                child: IgnorePointer(
                  ignoring: _controller.isOpen,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: t.minHeight),
                    child: widget.child,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
