import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/l10n/z_locale_controller.dart';
import '../../core/theme/theme.dart';
import '../../internal/z_pressable.dart';

/// 监听 [ScrollController] 并在超过阈值后浮现的返回顶部按钮。
///
/// 默认以 [Positioned] 形式放置于 [Stack] 右下角并自动叠加底部安全区；
/// 设置 [usePositioned] 为 `false` 时可作为独立控件嵌入任意布局。
class ZBackTop extends StatefulWidget {
  const ZBackTop({
    super.key,
    required this.controller,
    this.visibilityOffset = 200.0,
    this.scrollDuration = ZMotion.slow,
    this.scrollCurve = Curves.easeOutCubic,
    this.right = ZSpacing.s4,
    this.bottom = ZSpacing.s6,
    this.usePositioned = true,
    this.label,
    this.icon,
    this.semanticLabel,
    this.onTap,
  });

  final ScrollController controller;
  final double visibilityOffset;
  final Duration scrollDuration;
  final Curve scrollCurve;
  final double right;
  final double bottom;
  final bool usePositioned;
  final String? label;
  final Widget? icon;
  final String? semanticLabel;
  final VoidCallback? onTap;

  static const Key buttonKey = ValueKey<String>('z_back_top_button');

  @override
  State<ZBackTop> createState() => _ZBackTopState();
}

class _ZBackTopState extends State<ZBackTop> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_handleScroll);
    _visible = _shouldBeVisible(widget.controller);
  }

  @override
  void didUpdateWidget(ZBackTop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_handleScroll);
      widget.controller.addListener(_handleScroll);
      _visible = _shouldBeVisible(widget.controller);
    } else if (oldWidget.visibilityOffset != widget.visibilityOffset) {
      _handleScroll();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleScroll);
    super.dispose();
  }

  bool _shouldBeVisible(ScrollController controller) {
    if (!controller.hasClients || controller.positions.isEmpty) {
      return false;
    }
    return controller.positions.first.pixels >= widget.visibilityOffset;
  }

  void _handleScroll() {
    if (!mounted) return;
    final next = _shouldBeVisible(widget.controller);
    if (next != _visible) {
      setState(() => _visible = next);
    }
  }

  void _handleTap() {
    final controller = widget.controller;
    if (controller.hasClients && controller.positions.isNotEmpty) {
      final duration = ZMotion.resolve(context, widget.scrollDuration);
      if (duration == Duration.zero) {
        controller.jumpTo(0);
      } else {
        unawaited(
          controller.animateTo(
            0,
            duration: duration,
            curve: widget.scrollCurve,
          ),
        );
      }
    }
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens;
    final l10n = context.zL10n;
    final hasLabel = widget.label != null && widget.label!.isNotEmpty;
    final duration = ZMotion.duration(context, (m) => m.fast);
    final effectsCurve = ZMotion.curve(context, (m) => m.effects);
    final pressedColor = Color.lerp(t.surface, t.textPrimary, 0.06)!;
    final shadowColor = ZTokens.pureDark.withValues(
      alpha: t.brightness == Brightness.dark ? 0.40 : 0.12,
    );

    final iconWidget = IconTheme(
      data: IconThemeData(
        size: hasLabel ? 18 : 20,
        color: t.textPrimary,
      ),
      child: widget.icon ?? const Icon(Icons.arrow_upward_rounded),
    );

    final Widget button = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(Radius.circular(ZRadius.pill)),
        border: Border.all(color: t.border, width: 0.5),
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ZPressable(
        key: ZBackTop.buttonKey,
        minWidth: 44,
        minHeight: 44,
        normalColor: t.surface,
        pressedColor: pressedColor,
        borderRadius: const BorderRadius.all(Radius.circular(ZRadius.pill)),
        semanticLabel: widget.semanticLabel ?? l10n.backTopSemanticLabel,
        onTap: _handleTap,
        child: hasLabel
            ? Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: ZSpacing.s3,
                  vertical: ZSpacing.s2,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    iconWidget,
                    const SizedBox(width: ZSpacing.s1),
                    Text(
                      widget.label!,
                      textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                      style: ZTextStyles.caption.copyWith(
                        color: t.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              )
            : SizedBox(
                width: 44,
                height: 44,
                child: Center(child: iconWidget),
              ),
      ),
    );

    final animated = ExcludeSemantics(
      excluding: !_visible,
      child: IgnorePointer(
        ignoring: !_visible,
        child: AnimatedOpacity(
          opacity: _visible ? 1.0 : 0.0,
          duration: duration,
          curve: effectsCurve,
          child: AnimatedScale(
            scale: _visible ? 1.0 : 0.85,
            duration: duration,
            curve: effectsCurve,
            child: button,
          ),
        ),
      ),
    );

    if (!widget.usePositioned) {
      return animated;
    }

    final safeBottom = MediaQuery.paddingOf(context).bottom;
    return Positioned(
      right: widget.right,
      bottom: widget.bottom + safeBottom,
      child: animated,
    );
  }
}
