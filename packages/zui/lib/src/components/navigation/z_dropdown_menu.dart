import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/l10n/z_locale_controller.dart';
import '../../core/theme/theme.dart';
import '../../internal/z_pressable.dart';

/// 下拉菜单展开方向。
enum ZDropdownDirection { down, up }

/// 下拉菜单单项选项。
class ZDropdownOption<T> {
  const ZDropdownOption({
    required this.value,
    required this.label,
    this.subtitle,
    this.disabled = false,
  });

  final T value;
  final String label;
  final String? subtitle;
  final bool disabled;
}

/// 下拉菜单触发栏配置项（支持声明式 [options] 或自定义 [contentBuilder]）。
class ZDropdownMenuItem<T> {
  const ZDropdownMenuItem({
    required this.title,
    this.options,
    this.value,
    this.onChanged,
    this.contentBuilder,
    this.disabled = false,
    this.isActive = false,
  });

  final String title;
  final List<ZDropdownOption<T>>? options;
  final T? value;
  final ValueChanged<T>? onChanged;
  final Widget Function(BuildContext context, VoidCallback close)?
      contentBuilder;
  final bool disabled;
  final bool isActive;
}

/// 下拉菜单控制器。
class ZDropdownMenuController extends ChangeNotifier {
  int? _activeIndex;

  int? get activeIndex => _activeIndex;

  void open(int index) {
    if (_activeIndex == index) return;
    _activeIndex = index;
    notifyListeners();
  }

  void close() {
    if (_activeIndex == null) return;
    _activeIndex = null;
    notifyListeners();
  }
}

/// 跨端通用下拉筛选菜单（基于原型实测的 [OverlayPortal] 锚点定位 + 安全区高度裁切 + Esc/遮罩关闭）。
/// 仅引用组件层 tokens（`context.zTokens.dropdownMenu`）。
class ZDropdownMenu extends StatefulWidget {
  const ZDropdownMenu({
    super.key,
    required this.items,
    this.direction = ZDropdownDirection.down,
    this.controller,
    this.border = true,
  }) : assert(items.length >= 1, 'ZDropdownMenu requires at least 1 item');

  final List<ZDropdownMenuItem<Object?>> items;
  final ZDropdownDirection direction;
  final ZDropdownMenuController? controller;
  final bool border;

  static Key triggerKey(int index) =>
      ValueKey<String>('z_dropdown_trigger_$index');
  static const Key scrimKey = ValueKey<String>('z_dropdown_scrim');
  static const Key panelKey = ValueKey<String>('z_dropdown_panel');

  @override
  State<ZDropdownMenu> createState() => _ZDropdownMenuState();
}

class _ZDropdownMenuState extends State<ZDropdownMenu> {
  final OverlayPortalController _portalController = OverlayPortalController();
  final GlobalKey _barKey = GlobalKey();
  final FocusNode _overlayFocusNode = FocusNode();
  int? _activeIndex;
  Rect? _anchorRect;
  Size? _lastOverlaySize;
  bool _remeasureScheduled = false;

  @override
  void initState() {
    super.initState();
    widget.controller?.addListener(_handleControllerChange);
  }

  @override
  void didUpdateWidget(ZDropdownMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_handleControllerChange);
      widget.controller?.addListener(_handleControllerChange);
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_handleControllerChange);
    if (_portalController.isShowing) {
      _portalController.hide();
    }
    _overlayFocusNode.dispose();
    super.dispose();
  }

  void _handleControllerChange() {
    final target = widget.controller?.activeIndex;
    if (target == null) {
      _close();
    } else if (target >= 0 && target < widget.items.length) {
      _open(target);
    }
  }

  void _measureAnchor() {
    final box = _barKey.currentContext?.findRenderObject() as RenderBox?;
    if (box != null && box.hasSize) {
      final overlayRender =
          Overlay.maybeOf(context)?.context.findRenderObject();
      final origin = box.localToGlobal(
        Offset.zero,
        ancestor: overlayRender,
      );
      _anchorRect = origin & box.size;
    }
  }

  void _scheduleRemeasureAnchor() {
    if (_remeasureScheduled || _activeIndex == null) return;
    _remeasureScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _remeasureScheduled = false;
      if (!mounted || _activeIndex == null) return;
      final prev = _anchorRect;
      _measureAnchor();
      if (_anchorRect != prev) {
        setState(() {});
      }
    });
  }

  void _open(int index) {
    if (widget.items[index].disabled) return;
    _measureAnchor();
    setState(() => _activeIndex = index);
    if (!_portalController.isShowing) {
      _portalController.show();
    }
    widget.controller?.open(index);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _portalController.isShowing) {
        _overlayFocusNode.requestFocus();
      }
    });
  }

  void _close() {
    if (_activeIndex == null && !_portalController.isShowing) return;
    _lastOverlaySize = null;
    setState(() => _activeIndex = null);
    if (_portalController.isShowing) {
      _portalController.hide();
    }
    widget.controller?.close();
  }

  void _toggle(int index) {
    if (_activeIndex == index) {
      _close();
    } else {
      _open(index);
    }
  }

  Widget _buildPanelContent(
    BuildContext context,
    ZDropdownMenuItem<Object?> item,
  ) {
    final t = context.zTokens.dropdownMenu;
    if (item.contentBuilder != null) {
      return SingleChildScrollView(
        child: item.contentBuilder!(context, _close),
      );
    }
    final options = item.options ?? const [];
    return ListView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      itemCount: options.length,
      itemBuilder: (context, idx) {
        final opt = options[idx];
        final selected = opt.value == item.value;
        final labelColor = opt.disabled
            ? t.disabledColor
            : (selected ? t.activeColor : t.optionTextColor);
        final subtitleColor =
            opt.disabled ? t.disabledColor : t.optionSubtitleColor;
        final checkColor = opt.disabled ? t.disabledColor : t.activeColor;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              selected: selected,
              enabled: !opt.disabled,
              child: ZPressable(
                disabled: opt.disabled,
                normalColor: t.panelBg,
                pressedColor: t.optionPressedBg,
                minHeight: t.optionMinHeight,
                onTap: opt.disabled
                    ? null
                    : () {
                        item.onChanged?.call(opt.value);
                        _close();
                      },
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: t.optionPaddingH,
                    vertical: t.optionPaddingV,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              opt.label,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textHeightBehavior:
                                  ZTextStyles.defaultTextHeightBehavior,
                              style: ZTextStyles.body.copyWith(
                                color: labelColor,
                                fontWeight: selected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                            if (opt.subtitle != null &&
                                opt.subtitle!.isNotEmpty) ...[
                              SizedBox(height: t.optionSubtitleGap),
                              Text(
                                opt.subtitle!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                textHeightBehavior:
                                    ZTextStyles.defaultTextHeightBehavior,
                                style: ZTextStyles.caption.copyWith(
                                  color: subtitleColor,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (selected) ...[
                        const SizedBox(width: ZSpacing.s3),
                        Icon(
                          Icons.check_rounded,
                          size: t.optionCheckSize,
                          color: checkColor,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            if (idx < options.length - 1)
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: t.optionDividerIndent,
                ),
                child: SizedBox(
                  height: t.optionDividerHeight,
                  child: ColoredBox(color: t.optionDividerColor),
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.dropdownMenu;
    final l10n = context.zL10n;
    final isDown = widget.direction == ZDropdownDirection.down;

    return OverlayPortal(
      controller: _portalController,
      overlayChildBuilder: (overlayContext) {
        final index = _activeIndex;
        if (index == null || index >= widget.items.length) {
          return const SizedBox.shrink();
        }
        final item = widget.items[index];
        final mq = MediaQuery.of(overlayContext);
        final radius = isDown
            ? BorderRadius.vertical(bottom: Radius.circular(t.panelRadius))
            : BorderRadius.vertical(top: Radius.circular(t.panelRadius));

        return LayoutBuilder(
          builder: (context, constraints) {
            final overlayHeight =
                (constraints.hasBoundedHeight && constraints.maxHeight > 0)
                    ? constraints.maxHeight
                    : mq.size.height;
            final overlayWidth =
                (constraints.hasBoundedWidth && constraints.maxWidth > 0)
                    ? constraints.maxWidth
                    : mq.size.width;
            final overlaySize = Size(overlayWidth, overlayHeight);
            if (_lastOverlaySize != overlaySize) {
              _lastOverlaySize = overlaySize;
              _scheduleRemeasureAnchor();
            }
            final rect = _anchorRect ??
                Rect.fromLTWH(0, mq.padding.top, overlayWidth, t.barHeight);
            final panelLeft = rect.left.clamp(0.0, overlayWidth);
            final panelRight = rect.right.clamp(panelLeft, overlayWidth);
            final panelWidth = panelRight - panelLeft;
            final availDown = (overlayHeight - rect.bottom - mq.padding.bottom)
                .clamp(0.0, overlayHeight);
            final availUp =
                (rect.top - mq.padding.top).clamp(0.0, overlayHeight);
            final maxPanelH = (isDown ? availDown : availUp)
                .clamp(0.0, overlayHeight * t.maxPanelHeightRatio);

            return CallbackShortcuts(
              bindings: <ShortcutActivator, VoidCallback>{
                const SingleActivator(LogicalKeyboardKey.escape): _close,
              },
              child: Focus(
                focusNode: _overlayFocusNode,
                autofocus: true,
                child: Stack(
                  children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      top: isDown ? rect.bottom : 0,
                      bottom: isDown ? 0 : overlayHeight - rect.top,
                      child: Semantics(
                        button: true,
                        label: l10n.dropdownMenuClose,
                        child: GestureDetector(
                          key: ZDropdownMenu.scrimKey,
                          behavior: HitTestBehavior.opaque,
                          onTap: _close,
                          child: ColoredBox(color: t.scrim),
                        ),
                      ),
                    ),
                    Positioned(
                      left: panelLeft,
                      width: panelWidth,
                      top: isDown ? rect.bottom : null,
                      bottom: isDown ? null : overlayHeight - rect.top,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxHeight: maxPanelH),
                        child: DecoratedBox(
                          key: ZDropdownMenu.panelKey,
                          decoration: BoxDecoration(
                            color: t.panelBg,
                            borderRadius: radius,
                          ),
                          child: ClipRRect(
                            borderRadius: radius,
                            child: Material(
                              type: MaterialType.transparency,
                              child: _buildPanelContent(overlayContext, item),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
      child: NotificationListener<SizeChangedLayoutNotification>(
        onNotification: (_) {
          _scheduleRemeasureAnchor();
          return false;
        },
        child: SizeChangedLayoutNotifier(
          child: DecoratedBox(
            key: _barKey,
            decoration: BoxDecoration(
              color: t.barBg,
              border: widget.border
                  ? (isDown
                      ? Border(
                          bottom: BorderSide(
                            color: t.barBorderColor,
                            width: t.barBorderWidth,
                          ),
                        )
                      : Border(
                          top: BorderSide(
                            color: t.barBorderColor,
                            width: t.barBorderWidth,
                          ),
                          bottom: BorderSide(
                            color: t.barBorderColor,
                            width: t.barBorderWidth,
                          ),
                        ))
                  : null,
            ),
            child: Row(
              children: [
                for (var i = 0; i < widget.items.length; i++)
                  Expanded(
                    child: Builder(
                      builder: (_) {
                        final item = widget.items[i];
                        final isOpen = _activeIndex == i;
                        final highlighted = isOpen || item.isActive;
                        final color = item.disabled
                            ? t.disabledColor
                            : (highlighted ? t.activeColor : t.inactiveColor);

                        return Semantics(
                          button: true,
                          enabled: !item.disabled,
                          expanded: isOpen,
                          label: item.title,
                          child: ZPressable(
                            key: ZDropdownMenu.triggerKey(i),
                            disabled: item.disabled,
                            minHeight: t.barHeight,
                            pressedOpacity: 0.72,
                            semanticButton: false,
                            onTap: item.disabled ? null : () => _toggle(i),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: ZSpacing.s2,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Flexible(
                                    child: Text(
                                      item.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textHeightBehavior:
                                          ZTextStyles.defaultTextHeightBehavior,
                                      style: ZTextStyles.body.copyWith(
                                        color: color,
                                        fontWeight: highlighted
                                            ? FontWeight.w500
                                            : FontWeight.w400,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  AnimatedRotation(
                                    turns: isOpen ? 0.5 : 0.0,
                                    duration: ZMotion.fast,
                                    child: Icon(
                                      Icons.arrow_drop_down_rounded,
                                      size: 18,
                                      color: color,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
