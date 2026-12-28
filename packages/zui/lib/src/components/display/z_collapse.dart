import 'package:flutter/material.dart';

import '../../core/l10n/z_locale_controller.dart';
import '../../core/theme/theme.dart';
import '../../internal/z_pressable.dart';

/// 折叠面板单个项定义。
class ZCollapseItem {
  const ZCollapseItem({
    required this.id,
    required this.title,
    this.titleWidget,
    this.value,
    this.leading,
    this.disabled = false,
    required this.child,
  });

  final String id;
  final String title;
  final Widget? titleWidget;
  final String? value;
  final Widget? leading;
  final bool disabled;
  final Widget child;
}

/// 跨端通用折叠面板组件（支持受控/非受控、手风琴模式、卡片样式与无障碍展开态 Semantics）。
/// 仅引用组件层 tokens（`context.zTokens.collapse`）。
class ZCollapse extends StatefulWidget {
  const ZCollapse({
    super.key,
    required this.items,
    this.expandedIds,
    this.initialExpandedIds = const {},
    this.onChanged,
    this.accordion = false,
    this.bordered = true,
    this.card = false,
  });

  final List<ZCollapseItem> items;
  final Set<String>? expandedIds;
  final Set<String> initialExpandedIds;
  final ValueChanged<Set<String>>? onChanged;
  final bool accordion;
  final bool bordered;
  final bool card;

  static Key headerKey(String id) => ValueKey<String>('z_collapse_header_$id');

  @override
  State<ZCollapse> createState() => _ZCollapseState();
}

class _ZCollapseState extends State<ZCollapse> {
  late Set<String> _internalExpanded;

  @override
  void initState() {
    super.initState();
    _internalExpanded = Set<String>.from(widget.initialExpandedIds);
  }

  Set<String> get _currentExpanded => widget.expandedIds ?? _internalExpanded;

  void _toggle(ZCollapseItem item) {
    if (item.disabled) return;
    final current = _currentExpanded;
    final next = Set<String>.from(current);
    if (next.contains(item.id)) {
      next.remove(item.id);
    } else {
      if (widget.accordion) {
        next.clear();
      }
      next.add(item.id);
    }
    if (widget.expandedIds == null) {
      setState(() => _internalExpanded = next);
    }
    widget.onChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.collapse;
    final l10n = context.zL10n;
    final expanded = _currentExpanded;

    final list = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < widget.items.length; i++) ...[
          if (i > 0 && widget.bordered)
            Divider(height: 1, thickness: 1, color: t.dividerColor),
          Builder(
            builder: (_) {
              final item = widget.items[i];
              final isExpanded = expanded.contains(item.id);
              final titleColor = item.disabled ? t.disabledColor : t.titleColor;
              final valueColor = item.disabled ? t.disabledColor : t.valueColor;
              final arrowColor = item.disabled ? t.disabledColor : t.arrowColor;

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    key: ZCollapse.headerKey(item.id),
                    button: true,
                    enabled: !item.disabled,
                    expanded: isExpanded,
                    label: item.title,
                    value: isExpanded
                        ? l10n.collapseExpanded
                        : l10n.collapseCollapsed,
                    child: ZPressable(
                      disabled: item.disabled,
                      minHeight: t.headerMinHeight,
                      pressedOpacity: 0.78,
                      semanticButton: false,
                      onTap: item.disabled ? null : () => _toggle(item),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: ZSpacing.s4,
                          vertical: ZSpacing.s3,
                        ),
                        child: Row(
                          children: [
                            if (item.leading != null) ...[
                              item.leading!,
                              const SizedBox(width: ZSpacing.s2),
                            ],
                            Expanded(
                              child: item.titleWidget ??
                                  Text(
                                    item.title,
                                    textHeightBehavior:
                                        ZTextStyles.defaultTextHeightBehavior,
                                    style: ZTextStyles.body.copyWith(
                                      color: titleColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                            ),
                            if (item.value != null &&
                                item.value!.isNotEmpty) ...[
                              const SizedBox(width: ZSpacing.s2),
                              Flexible(
                                child: Text(
                                  item.value!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.end,
                                  textHeightBehavior:
                                      ZTextStyles.defaultTextHeightBehavior,
                                  style: ZTextStyles.caption.copyWith(
                                    color: valueColor,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(width: ZSpacing.s1),
                            AnimatedRotation(
                              turns: isExpanded ? 0.5 : 0.0,
                              duration:
                                  ZMotion.duration(context, (m) => m.fast),
                              child: Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 20,
                                color: arrowColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  AnimatedSize(
                    duration: ZMotion.duration(context, (m) => m.normal),
                    curve: ZMotion.curve(context, (m) => m.effects),
                    alignment: Alignment.topCenter,
                    child: isExpanded
                        ? Padding(
                            padding: const EdgeInsets.fromLTRB(
                              ZSpacing.s4,
                              0,
                              ZSpacing.s4,
                              ZSpacing.s3,
                            ),
                            child: DefaultTextStyle.merge(
                              style: ZTextStyles.body.copyWith(
                                color: t.contentTextColor,
                              ),
                              child: item.child,
                            ),
                          )
                        : const SizedBox(width: double.infinity, height: 0),
                  ),
                ],
              );
            },
          ),
        ],
      ],
    );

    final radius = widget.card ? BorderRadius.circular(t.radius) : null;

    return ClipRRect(
      borderRadius: radius ?? BorderRadius.zero,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.bg,
          borderRadius: radius,
          border: widget.card && widget.bordered
              ? Border.all(color: t.dividerColor, width: 1)
              : null,
        ),
        child: list,
      ),
    );
  }
}
