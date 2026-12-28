import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import '../../internal/z_focus_surface.dart';
import '../../internal/z_motion_primitives.dart';

/// 按钮快捷类型（Ant Design `type` 语法糖）。
/// 传入显式 [ZBaseButton.color] 或 [ZBaseButton.variant] 时优先使用显式参数。
enum ZBaseButtonType { primary, secondary, defaultType, dashed, text, link }

/// 按钮语义颜色（Ant Design `color`）。
enum ZBaseButtonColor { defaultColor, primary, danger, warning, success }

/// 按钮形态变体（Ant Design `variant` + 渐变按钮 `gradient`）。
enum ZBaseButtonVariant {
  solid,
  outlined,
  dashed,
  filled,
  gradient,
  text,
  link,
}

/// 按钮尺寸（Ant Design `size`）。
enum ZBaseButtonSize { sm, md, lg }

/// 按钮形状（Ant Design `shape`）。
/// 默认 [defaultShape]（圆角矩形）；[round] 为胶囊/全圆角形态。
enum ZBaseButtonShape { defaultShape, round, circle }

/// 图标相对文字的位置（Ant Design `iconPosition`）。
enum ZBaseButtonIconPosition { start, end }

/// 基础按钮：基于三层 tokens、sm/md/lg 高度
/// 与 Ant Design Button 完整能力。只引用组件层 tokens（`context.zTokens.button`）。
class ZBaseButton extends StatefulWidget {
  const ZBaseButton({
    super.key,
    this.label,
    this.child,
    required this.onPressed,
    this.onLongPress,
    this.type,
    this.color,
    this.variant,
    this.size = ZBaseButtonSize.md,
    this.shape = ZBaseButtonShape.defaultShape,
    this.icon,
    this.iconPosition = ZBaseButtonIconPosition.start,
    this.loading = false,
    this.loadingDelay,
    this.loadingIcon,
    this.disabled = false,
    this.danger = false,
    this.ghost = false,
    this.block = false,
    this.gradient,
    this.autoInsertSpace = true,
    this.href,
    this.onHrefTap,
    this.tooltip,
    this.focusNode,
    this.autofocus = false,
  }) : assert(
          label != null || child != null || icon != null,
          'ZBaseButton requires at least one of label, child, or icon.',
        );

  final String? label;
  final Widget? child;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final ZBaseButtonType? type;
  final ZBaseButtonColor? color;
  final ZBaseButtonVariant? variant;
  final ZBaseButtonSize size;
  final ZBaseButtonShape shape;
  final Widget? icon;
  final ZBaseButtonIconPosition iconPosition;
  final bool loading;
  final Duration? loadingDelay;
  final Widget? loadingIcon;
  final bool disabled;
  final bool danger;
  final bool ghost;
  final bool block;
  final Gradient? gradient;
  final bool autoInsertSpace;
  final String? href;
  final ValueChanged<String>? onHrefTap;
  final String? tooltip;
  final FocusNode? focusNode;
  final bool autofocus;

  /// 测试辅助：返回指定 [ZBaseButton] 状态的按压缩放懒加载 [AnimationController]。
  @visibleForTesting
  static AnimationController? debugPressControllerOf(
    State<ZBaseButton> state,
  ) {
    return (state as _ZBaseButtonState)._pressScaleController;
  }

  @override
  State<ZBaseButton> createState() => _ZBaseButtonState();
}

class _ZBaseButtonState extends State<ZBaseButton>
    with SingleTickerProviderStateMixin {
  static final RegExp _twoChineseChars = RegExp(r'^[\u4e00-\u9fa5]{2}$');

  final GlobalKey _surfaceKey = GlobalKey();
  AnimationController? _pressScaleController;
  bool _watchingFirstPressRelease = false;
  late bool _innerLoading;
  bool _hasAnimatedLoading = false;
  Timer? _delayTimer;
  bool _hovered = false;
  bool _pressed = false;
  bool _groupDisabled = false;

  bool get _hasEffectiveAction =>
      widget.onPressed != null ||
      (widget.href != null && widget.onHrefTap != null);

  bool get _isInteractive {
    final isDisabled = widget.disabled ||
        _groupDisabled ||
        (!_hasEffectiveAction && !widget.loading);
    return !isDisabled && !_innerLoading;
  }

  void _syncPressWithInteractivity() {
    if (_isInteractive) return;
    _clearFirstPressReleaseWatch();
    _pressed = false;
    _resetPressScale(immediate: false);
  }

  @override
  void initState() {
    super.initState();
    _innerLoading = widget.loading &&
        (widget.loadingDelay == null || widget.loadingDelay == Duration.zero);
    if (_innerLoading) {
      _hasAnimatedLoading = true;
    }
    if (widget.loading && !_innerLoading) {
      _startDelayTimer();
    }
  }

  void _watchFirstPressRelease() {
    if (_watchingFirstPressRelease) return;
    _watchingFirstPressRelease = true;
    GestureBinding.instance.pointerRouter
        .addGlobalRoute(_handleFirstPressGlobalPointer);
  }

  void _clearFirstPressReleaseWatch() {
    if (!_watchingFirstPressRelease) return;
    _watchingFirstPressRelease = false;
    GestureBinding.instance.pointerRouter
        .removeGlobalRoute(_handleFirstPressGlobalPointer);
  }

  void _handleFirstPressGlobalPointer(PointerEvent event) {
    if (event is PointerUpEvent || event is PointerCancelEvent) {
      _clearFirstPressReleaseWatch();
      if (!mounted) return;
      _resetPressScale(immediate: ZMotion.isReduced(context));
      if (_pressed) {
        setState(() => _pressed = false);
      }
    }
  }

  void _resetPressScale({required bool immediate}) {
    final controller = _pressScaleController;
    if (controller == null) return;
    if (immediate) {
      if (controller.isAnimating) {
        controller.stop();
      }
      controller.value = 0.0;
    } else if (controller.value > 0.0 || controller.isAnimating) {
      controller
        ..reverseDuration = ZMotion.duration(context, (m) => m.micro)
        ..reverse();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _groupDisabled =
        _ZBaseButtonGroupItemScope.maybeOf(context)?.disabled ?? false;
    if (ZMotion.isReduced(context)) {
      _clearFirstPressReleaseWatch();
      _resetPressScale(immediate: true);
    } else {
      _syncPressWithInteractivity();
    }
  }

  @override
  void didUpdateWidget(ZBaseButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.loading != oldWidget.loading ||
        widget.loadingDelay != oldWidget.loadingDelay) {
      _cancelDelayTimer();
      if (widget.loading) {
        final delay = widget.loadingDelay;
        if (delay == null || delay <= Duration.zero) {
          _innerLoading = true;
          _hasAnimatedLoading = true;
        } else {
          _innerLoading = false;
          _startDelayTimer();
        }
      } else {
        _innerLoading = false;
      }
    }
    _syncPressWithInteractivity();
  }

  @override
  void dispose() {
    _clearFirstPressReleaseWatch();
    _cancelDelayTimer();
    _pressScaleController?.dispose();
    super.dispose();
  }

  void _startDelayTimer() {
    _delayTimer = Timer(widget.loadingDelay!, () {
      if (mounted) {
        setState(() {
          _innerLoading = true;
          _hasAnimatedLoading = true;
          _syncPressWithInteractivity();
        });
      }
    });
  }

  void _cancelDelayTimer() {
    _delayTimer?.cancel();
    _delayTimer = null;
  }

  (ZBaseButtonColor, ZBaseButtonVariant) _resolveColorAndVariant() {
    final typeDefaults = switch (widget.type) {
      ZBaseButtonType.primary => (
          ZBaseButtonColor.primary,
          ZBaseButtonVariant.solid,
        ),
      ZBaseButtonType.secondary => (
          ZBaseButtonColor.primary,
          ZBaseButtonVariant.outlined,
        ),
      ZBaseButtonType.defaultType => (
          ZBaseButtonColor.defaultColor,
          ZBaseButtonVariant.outlined,
        ),
      ZBaseButtonType.dashed => (
          ZBaseButtonColor.defaultColor,
          ZBaseButtonVariant.dashed,
        ),
      ZBaseButtonType.text => (
          ZBaseButtonColor.defaultColor,
          ZBaseButtonVariant.text,
        ),
      ZBaseButtonType.link => (
          ZBaseButtonColor.primary,
          ZBaseButtonVariant.link,
        ),
      null => null,
    };

    if (widget.variant == null &&
        widget.color == null &&
        widget.gradient == null) {
      final (baseColor, baseVariant) =
          typeDefaults ?? (ZBaseButtonColor.primary, ZBaseButtonVariant.solid);
      return (
        widget.danger ? ZBaseButtonColor.danger : baseColor,
        baseVariant,
      );
    }

    final resolvedVariant = widget.variant ??
        (widget.gradient != null
            ? ZBaseButtonVariant.gradient
            : typeDefaults?.$2 ??
                switch (widget.color!) {
                  ZBaseButtonColor.defaultColor => ZBaseButtonVariant.outlined,
                  _ => ZBaseButtonVariant.solid,
                });

    final resolvedColor = widget.color ??
        (widget.danger
            ? ZBaseButtonColor.danger
            : typeDefaults?.$1 ??
                switch (resolvedVariant) {
                  ZBaseButtonVariant.solid ||
                  ZBaseButtonVariant.gradient ||
                  ZBaseButtonVariant.link =>
                    ZBaseButtonColor.primary,
                  ZBaseButtonVariant.outlined ||
                  ZBaseButtonVariant.dashed ||
                  ZBaseButtonVariant.filled ||
                  ZBaseButtonVariant.text =>
                    ZBaseButtonColor.defaultColor,
                });

    return (resolvedColor, resolvedVariant);
  }

  String? _formatLabel(String? raw) {
    if (raw == null) return null;
    if (widget.autoInsertSpace && _twoChineseChars.hasMatch(raw)) {
      return '${raw[0]} ${raw[1]}';
    }
    return raw;
  }

  Color _resolveSolidBg(ZButtonTokens t, ZBaseButtonColor color) =>
      switch (color) {
        ZBaseButtonColor.primary => t.primaryBg,
        ZBaseButtonColor.danger => t.dangerBg,
        ZBaseButtonColor.warning => t.warningBg,
        ZBaseButtonColor.success => t.successBg,
        ZBaseButtonColor.defaultColor => t.defaultSolidBg,
      };

  Color _resolveSolidHoverBg(ZButtonTokens t, ZBaseButtonColor color) =>
      switch (color) {
        ZBaseButtonColor.primary => t.primaryBgHover,
        ZBaseButtonColor.danger => t.dangerBgHover,
        ZBaseButtonColor.warning => t.warningBgHover,
        ZBaseButtonColor.success => t.successBgHover,
        ZBaseButtonColor.defaultColor => t.defaultSolidHoverBg,
      };

  Color _resolveSolidPressedBg(ZButtonTokens t, ZBaseButtonColor color) =>
      switch (color) {
        ZBaseButtonColor.primary => t.primaryBgPressed,
        ZBaseButtonColor.danger => t.dangerBgPressed,
        ZBaseButtonColor.warning => t.warningBgPressed,
        ZBaseButtonColor.success => t.successBgPressed,
        ZBaseButtonColor.defaultColor => t.defaultSolidPressedBg,
      };

  Color _resolveSolidFg(ZButtonTokens t, ZBaseButtonColor color) =>
      switch (color) {
        ZBaseButtonColor.primary => t.primaryText,
        ZBaseButtonColor.danger => t.dangerText,
        ZBaseButtonColor.warning => t.warningText,
        ZBaseButtonColor.success => t.successText,
        ZBaseButtonColor.defaultColor => t.defaultSolidText,
      };

  Color _resolveSoftBg(ZButtonTokens t, ZBaseButtonColor color) =>
      switch (color) {
        ZBaseButtonColor.primary => t.primarySoftBg,
        ZBaseButtonColor.danger => t.dangerSoftBg,
        ZBaseButtonColor.warning => t.warningSoftBg,
        ZBaseButtonColor.success => t.successSoftBg,
        ZBaseButtonColor.defaultColor => t.defaultFilledBg,
      };

  Color _resolveSoftHoverBg(ZButtonTokens t, ZBaseButtonColor color) =>
      switch (color) {
        ZBaseButtonColor.primary => t.primarySoftHoverBg,
        ZBaseButtonColor.danger => t.dangerSoftHoverBg,
        ZBaseButtonColor.warning => t.warningSoftHoverBg,
        ZBaseButtonColor.success => t.successSoftHoverBg,
        ZBaseButtonColor.defaultColor => t.defaultFilledHoverBg,
      };

  Color _resolveSoftPressedBg(ZButtonTokens t, ZBaseButtonColor color) =>
      switch (color) {
        ZBaseButtonColor.primary => t.primarySoftPressedBg,
        ZBaseButtonColor.danger => t.dangerSoftPressedBg,
        ZBaseButtonColor.warning => t.warningSoftPressedBg,
        ZBaseButtonColor.success => t.successSoftPressedBg,
        ZBaseButtonColor.defaultColor => t.defaultFilledPressedBg,
      };

  Color _resolveAccent(ZButtonTokens t, ZBaseButtonColor color) =>
      switch (color) {
        ZBaseButtonColor.primary => t.primaryBg,
        ZBaseButtonColor.danger => t.dangerBg,
        ZBaseButtonColor.warning => t.warningBg,
        ZBaseButtonColor.success => t.successBg,
        ZBaseButtonColor.defaultColor => t.defaultText,
      };

  Color _resolveAccentHover(ZButtonTokens t, ZBaseButtonColor color) =>
      switch (color) {
        ZBaseButtonColor.primary => t.primaryBgHover,
        ZBaseButtonColor.danger => t.dangerBgHover,
        ZBaseButtonColor.warning => t.warningBgHover,
        ZBaseButtonColor.success => t.successBgHover,
        ZBaseButtonColor.defaultColor => t.primaryBg,
      };

  Color _resolveAccentPressed(ZButtonTokens t, ZBaseButtonColor color) =>
      switch (color) {
        ZBaseButtonColor.primary => t.primaryBgPressed,
        ZBaseButtonColor.danger => t.dangerBgPressed,
        ZBaseButtonColor.warning => t.warningBgPressed,
        ZBaseButtonColor.success => t.successBgPressed,
        ZBaseButtonColor.defaultColor => t.primaryBgPressed,
      };

  Color _resolveAccentBorder(ZButtonTokens t, ZBaseButtonColor color) =>
      switch (color) {
        ZBaseButtonColor.primary => t.secondaryBorder,
        ZBaseButtonColor.danger => t.dangerBg,
        ZBaseButtonColor.warning => t.warningBg,
        ZBaseButtonColor.success => t.successBg,
        ZBaseButtonColor.defaultColor => t.defaultBorder,
      };

  Color _resolveInteractiveAccent(ZButtonTokens t, ZBaseButtonColor color) =>
      _pressed
          ? _resolveAccentPressed(t, color)
          : _hovered
              ? _resolveAccentHover(t, color)
              : _resolveAccent(t, color);

  _ZButtonStyleColors _resolveColors({
    required ZButtonTokens t,
    required ZBaseButtonColor color,
    required ZBaseButtonVariant variant,
    required bool isDisabled,
    required bool isGhost,
  }) {
    if (isGhost) {
      final hasBorder = variant == ZBaseButtonVariant.solid ||
          variant == ZBaseButtonVariant.gradient ||
          variant == ZBaseButtonVariant.outlined ||
          variant == ZBaseButtonVariant.dashed;
      if (isDisabled) {
        return _ZButtonStyleColors(
          bg: Colors.transparent,
          fg: t.ghostDisabledColor,
          border: hasBorder ? t.ghostDisabledColor : null,
        );
      }
      final fg = _pressed
          ? (color == ZBaseButtonColor.defaultColor
              ? t.primaryBgPressed
              : _resolveAccentPressed(t, color))
          : _hovered
              ? (color == ZBaseButtonColor.defaultColor
                  ? t.primaryBgHover
                  : _resolveAccentHover(t, color))
              : (color == ZBaseButtonColor.defaultColor
                  ? t.ghostDefaultColor
                  : _resolveAccent(t, color));
      return _ZButtonStyleColors(
        bg: Colors.transparent,
        fg: fg,
        border: hasBorder ? fg : null,
      );
    }

    if (isDisabled) {
      return switch (variant) {
        ZBaseButtonVariant.solid ||
        ZBaseButtonVariant.gradient ||
        ZBaseButtonVariant.filled ||
        ZBaseButtonVariant.outlined ||
        ZBaseButtonVariant.dashed =>
          _ZButtonStyleColors(
            bg: t.disabledBg,
            fg: t.disabledText,
            border: t.disabledBorder,
          ),
        ZBaseButtonVariant.text ||
        ZBaseButtonVariant.link =>
          _ZButtonStyleColors(
            bg: Colors.transparent,
            fg: t.disabledText,
            border: null,
          ),
      };
    }

    switch (variant) {
      case ZBaseButtonVariant.gradient:
        final baseGradient = widget.gradient ??
            switch (color) {
              ZBaseButtonColor.primary => t.primaryGradient,
              ZBaseButtonColor.danger => t.dangerGradient,
              ZBaseButtonColor.warning => t.warningGradient,
              ZBaseButtonColor.success => t.successGradient,
              ZBaseButtonColor.defaultColor => t.defaultGradient,
            };
        final activeGradient = baseGradient is LinearGradient
            ? (_pressed
                ? t.gradientForPressed(baseGradient)
                : _hovered
                    ? t.gradientForHover(baseGradient)
                    : baseGradient)
            : baseGradient;
        return _ZButtonStyleColors(
          bg: Colors.transparent,
          fg: _resolveSolidFg(t, color),
          border: null,
          gradient: activeGradient,
        );
      case ZBaseButtonVariant.solid:
        return _ZButtonStyleColors(
          bg: _pressed
              ? _resolveSolidPressedBg(t, color)
              : _hovered
                  ? _resolveSolidHoverBg(t, color)
                  : _resolveSolidBg(t, color),
          fg: _resolveSolidFg(t, color),
          border: null,
        );
      case ZBaseButtonVariant.outlined:
      case ZBaseButtonVariant.dashed:
        if (_pressed) {
          final active = _resolveAccentPressed(t, color);
          return _ZButtonStyleColors(
            bg: t.defaultBg,
            fg: active,
            border: active,
          );
        }
        if (_hovered) {
          final active = _resolveAccentHover(t, color);
          return _ZButtonStyleColors(
            bg: t.defaultBg,
            fg: active,
            border: active,
          );
        }
        return _ZButtonStyleColors(
          bg: t.defaultBg,
          fg: _resolveAccent(t, color),
          border: _resolveAccentBorder(t, color),
        );
      case ZBaseButtonVariant.filled:
        return _ZButtonStyleColors(
          bg: _pressed
              ? _resolveSoftPressedBg(t, color)
              : _hovered
                  ? _resolveSoftHoverBg(t, color)
                  : _resolveSoftBg(t, color),
          fg: _resolveInteractiveAccent(t, color),
          border: null,
        );
      case ZBaseButtonVariant.text:
        return _ZButtonStyleColors(
          bg: _pressed
              ? _resolveSoftPressedBg(t, color)
              : _hovered
                  ? _resolveSoftHoverBg(t, color)
                  : Colors.transparent,
          fg: _resolveInteractiveAccent(t, color),
          border: null,
        );
      case ZBaseButtonVariant.link:
        return _ZButtonStyleColors(
          bg: Colors.transparent,
          fg: _resolveInteractiveAccent(t, color),
          border: null,
        );
    }
  }

  BorderRadius _resolveBorderRadius({
    required ZButtonTokens t,
    required ZBaseButtonSize size,
    required ZBaseButtonShape shape,
    required double height,
    required _ZBaseButtonGroupItemScope? groupScope,
  }) {
    final baseRadius = switch (shape) {
      ZBaseButtonShape.circle => height / 2,
      ZBaseButtonShape.round => math.min(t.radius, height / 2),
      ZBaseButtonShape.defaultShape => switch (size) {
          ZBaseButtonSize.sm => t.radiusDefaultSm,
          ZBaseButtonSize.md => t.radiusDefaultMd,
          ZBaseButtonSize.lg => t.radiusDefaultLg,
        },
    };
    final r = Radius.circular(baseRadius);
    if (groupScope == null || !groupScope.compact) {
      return BorderRadius.all(r);
    }
    return BorderRadius.only(
      topLeft: groupScope.isFirst ? r : Radius.zero,
      bottomLeft: groupScope.isFirst ? r : Radius.zero,
      topRight: groupScope.isLast ? r : Radius.zero,
      bottomRight: groupScope.isLast ? r : Radius.zero,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.button;
    final groupScope = _ZBaseButtonGroupItemScope.maybeOf(context);
    final effectiveSize = groupScope?.size ?? widget.size;
    final effectiveShape = groupScope?.shape ?? widget.shape;
    final (resolvedColor, resolvedVariant) = _resolveColorAndVariant();

    final VoidCallback? effectiveAction = widget.onPressed ??
        (widget.href != null && widget.onHrefTap != null
            ? () => widget.onHrefTap!(widget.href!)
            : null);
    final isDisabled = widget.disabled ||
        (groupScope?.disabled ?? false) ||
        (effectiveAction == null && !widget.loading);
    final enabled = !isDisabled && !_innerLoading;
    final isLink =
        resolvedVariant == ZBaseButtonVariant.link || widget.href != null;

    final height = switch (effectiveSize) {
      ZBaseButtonSize.sm => t.heightSm,
      ZBaseButtonSize.md => t.heightMd,
      ZBaseButtonSize.lg => t.heightLg,
    };
    final iconSize = switch (effectiveSize) {
      ZBaseButtonSize.sm => t.iconSizeSm,
      ZBaseButtonSize.md => t.iconSizeMd,
      ZBaseButtonSize.lg => t.iconSizeLg,
    };
    final iconGap = switch (effectiveSize) {
      ZBaseButtonSize.sm => t.iconGapSm,
      ZBaseButtonSize.md => t.iconGapMd,
      ZBaseButtonSize.lg => t.iconGapLg,
    };
    final isTextOrLink = resolvedVariant == ZBaseButtonVariant.text ||
        resolvedVariant == ZBaseButtonVariant.link;
    final horizontalPadding = switch (effectiveSize) {
      ZBaseButtonSize.sm => isTextOrLink ? t.paddingTextHSm : t.paddingHSm,
      ZBaseButtonSize.md => isTextOrLink ? t.paddingTextHMd : t.paddingHMd,
      ZBaseButtonSize.lg => isTextOrLink ? t.paddingTextHLg : t.paddingHLg,
    };
    final baseTextStyle = switch (effectiveSize) {
      ZBaseButtonSize.sm => ZTextStyles.caption,
      ZBaseButtonSize.md => ZTextStyles.body,
      ZBaseButtonSize.lg => ZTextStyles.section.copyWith(
          fontWeight: FontWeight.w500,
        ),
    };

    final colors = _resolveColors(
      t: t,
      color: resolvedColor,
      variant: resolvedVariant,
      isDisabled: isDisabled,
      isGhost: widget.ghost,
    );
    final borderRadius = _resolveBorderRadius(
      t: t,
      size: effectiveSize,
      shape: effectiveShape,
      height: height,
      groupScope: groupScope,
    );
    final collapseLeft =
        groupScope != null && groupScope.compact && !groupScope.isFirst;
    final shapeBorder = _ZButtonBorder(
      borderRadius: borderRadius,
      side: colors.border == null
          ? BorderSide.none
          : BorderSide(color: colors.border!, width: t.borderWidth),
      dashed: resolvedVariant == ZBaseButtonVariant.dashed,
      collapseLeft: collapseLeft,
    );

    final isIconOnly = widget.label == null && widget.child == null;
    final isCircle = effectiveShape == ZBaseButtonShape.circle;
    final isSquare = isCircle || (isIconOnly && !widget.block);
    final formattedLabel = _formatLabel(widget.label);

    final textStyle = baseTextStyle.copyWith(
      color: colors.fg,
      decoration:
          resolvedVariant == ZBaseButtonVariant.link && enabled && _hovered
              ? TextDecoration.underline
              : TextDecoration.none,
      decorationColor: colors.fg,
    );

    final Widget? leadingOrTrailingIcon = _innerLoading
        ? (widget.loadingIcon ??
            SizedBox(
              width: iconSize,
              height: iconSize,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: colors.fg,
              ),
            ))
        : widget.icon;

    final Widget? rawStyledIcon = leadingOrTrailingIcon == null
        ? null
        : IconTheme(
            data: IconThemeData(size: iconSize, color: colors.fg),
            child: leadingOrTrailingIcon,
          );

    final Widget? styledIcon = _hasAnimatedLoading
        ? AnimatedSwitcher(
            duration: ZMotion.duration(context, (m) => m.fast),
            switchInCurve: ZMotion.curve(context, (m) => m.enter),
            switchOutCurve: ZMotion.curve(context, (m) => m.exit),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: ZMotion.shouldAnimateSpatial(context)
                  ? ScaleTransition(
                      scale:
                          animation.drive(Tween<double>(begin: 0.7, end: 1.0)),
                      child: child,
                    )
                  : child,
            ),
            child: rawStyledIcon == null
                ? const SizedBox.shrink(key: ValueKey<String>('empty'))
                : KeyedSubtree(
                    key: ValueKey<String>(_innerLoading ? 'loading' : 'icon'),
                    child: rawStyledIcon,
                  ),
          )
        : rawStyledIcon;

    final Widget? textOrChild = widget.child != null
        ? DefaultTextStyle.merge(style: textStyle, child: widget.child!)
        : formattedLabel != null
            ? Text(
                formattedLabel,
                textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                style: textStyle,
              )
            : null;

    Widget content;
    if (textOrChild == null) {
      content = styledIcon ?? const SizedBox.shrink();
    } else if (rawStyledIcon == null && !_hasAnimatedLoading) {
      content = textOrChild;
    } else {
      final hasIconSlot = rawStyledIcon != null;
      final children = widget.iconPosition == ZBaseButtonIconPosition.start
          ? [
              if (styledIcon != null) styledIcon,
              if (hasIconSlot) SizedBox(width: iconGap),
              Flexible(child: textOrChild),
            ]
          : [
              Flexible(child: textOrChild),
              if (hasIconSlot) SizedBox(width: iconGap),
              if (styledIcon != null) styledIcon,
            ];
      content = Row(
        mainAxisSize: widget.block ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: children,
      );
    }

    if (_hasAnimatedLoading) {
      content = AnimatedSize(
        duration: ZMotion.duration(context, (m) => m.fast),
        curve: ZMotion.curve(context, (m) => m.standardCurve),
        child: content,
      );
    }

    Widget buttonBody = Padding(
      padding: isSquare
          ? EdgeInsets.zero
          : EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Center(
        widthFactor: widget.block || isSquare ? null : 1,
        child: content,
      ),
    );

    if (_hasAnimatedLoading) {
      buttonBody = AnimatedOpacity(
        opacity: _innerLoading ? 0.65 : 1.0,
        duration: ZMotion.duration(context, (m) => m.fast),
        curve: ZMotion.curve(context, (m) => m.effects),
        child: buttonBody,
      );
    } else if (_innerLoading) {
      buttonBody = Opacity(opacity: 0.65, child: buttonBody);
    }

    final cursor = enabled
        ? SystemMouseCursors.click
        : isDisabled
            ? SystemMouseCursors.forbidden
            : SystemMouseCursors.basic;
    final canScale = enabled && !isTextOrLink;

    Widget result = ZFocusSurface(
      key: _surfaceKey,
      disabled: isDisabled || _innerLoading,
      onTap: enabled && effectiveAction != null
          ? () {
              ZHaptics.selectionClick(context);
              effectiveAction();
            }
          : null,
      onLongPress: enabled ? widget.onLongPress : null,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      mouseCursor: cursor,
      shapeBorder: shapeBorder,
      focusRingShape: RoundedRectangleBorder(borderRadius: borderRadius),
      materialColor: colors.gradient != null ? Colors.transparent : colors.bg,
      gradient: colors.gradient,
      clipBehavior: Clip.antiAlias,
      width: isCircle
          ? height
          : widget.block
              ? double.infinity
              : isSquare
                  ? height
                  : null,
      height: height,
      onHover: (v) {
        if (_hovered != v) setState(() => _hovered = v);
      },
      onHighlightChanged: (v) {
        final shouldScale = canScale && ZMotion.shouldAnimateSpatial(context);
        if (v && shouldScale) {
          final micro = ZMotion.duration(context, (m) => m.micro);
          if (micro > Duration.zero) {
            final created = _pressScaleController == null;
            final controller = _pressScaleController ??= AnimationController(
              vsync: this,
              duration: micro,
              reverseDuration: micro,
            );
            controller
              ..duration = micro
              ..reverseDuration = micro
              ..forward();
            if (created) {
              _watchFirstPressRelease();
            }
          }
        } else if (!v) {
          _clearFirstPressReleaseWatch();
          _resetPressScale(immediate: ZMotion.isReduced(context));
        }
        if (_pressed != v) setState(() => _pressed = v);
      },
      child: buttonBody,
    );

    final pressScaleController = _pressScaleController;
    if (pressScaleController != null && canScale) {
      result = AnimatedBuilder(
        animation: pressScaleController,
        child: result,
        builder: (context, child) {
          if (!ZMotion.shouldAnimateSpatial(context)) {
            return child!;
          }
          final t = ZMotion.curve(context, (m) => m.effects)
              .transform(pressScaleController.value);
          return Transform.scale(
            scale: 1.0 - 0.03 * t,
            alignment: Alignment.center,
            child: child,
          );
        },
      );
    }

    result = Semantics(
      button: !isLink,
      link: isLink,
      enabled: enabled,
      label: formattedLabel,
      child: result,
    );

    if (widget.tooltip != null) {
      result = Tooltip(message: widget.tooltip!, child: result);
    }

    return result;
  }
}

/// 紧凑按钮组（Ant Design `Space.Compact` / `Button.Group` 形态）。
class ZBaseButtonGroup extends StatelessWidget {
  const ZBaseButtonGroup({
    super.key,
    required this.children,
    this.size,
    this.shape,
    this.disabled = false,
    this.compact = true,
    this.spacing = ZSpacing.s2,
  });

  final List<Widget> children;
  final ZBaseButtonSize? size;
  final ZBaseButtonShape? shape;
  final bool disabled;
  final bool compact;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (!compact && i > 0) {
        items.add(SizedBox(width: spacing));
      }
      items.add(
        _ZBaseButtonGroupItemScope(
          size: size,
          shape: shape,
          disabled: disabled,
          compact: compact,
          isFirst: i == 0,
          isLast: i == children.length - 1,
          child: children[i],
        ),
      );
    }
    return Row(mainAxisSize: MainAxisSize.min, children: items);
  }
}

class _ZBaseButtonGroupItemScope extends InheritedWidget {
  const _ZBaseButtonGroupItemScope({
    required this.size,
    required this.shape,
    required this.disabled,
    required this.compact,
    required this.isFirst,
    required this.isLast,
    required super.child,
  });

  final ZBaseButtonSize? size;
  final ZBaseButtonShape? shape;
  final bool disabled;
  final bool compact;
  final bool isFirst;
  final bool isLast;

  static _ZBaseButtonGroupItemScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ZBaseButtonGroupItemScope>();

  @override
  bool updateShouldNotify(_ZBaseButtonGroupItemScope oldWidget) =>
      size != oldWidget.size ||
      shape != oldWidget.shape ||
      disabled != oldWidget.disabled ||
      compact != oldWidget.compact ||
      isFirst != oldWidget.isFirst ||
      isLast != oldWidget.isLast;
}

class _ZButtonStyleColors {
  const _ZButtonStyleColors({
    required this.bg,
    required this.fg,
    required this.border,
    this.gradient,
  });

  final Color bg;
  final Color fg;
  final Color? border;
  final Gradient? gradient;
}

typedef _DashedPathKey = (Size, BorderRadius, double, bool);

class _ZButtonBorder extends OutlinedBorder {
  const _ZButtonBorder({
    required this.borderRadius,
    super.side = BorderSide.none,
    this.dashed = false,
    this.collapseLeft = false,
  });

  final BorderRadius borderRadius;
  final bool dashed;
  final bool collapseLeft;

  static const double _dashLength = 4.0;
  static const double _gapLength = 3.0;
  static const int _maxDashedPathCacheSize = 32;
  static final Map<_DashedPathKey, Path> _dashedPathCache =
      <_DashedPathKey, Path>{};

  static Path _buildBorderPath(
    Rect rect,
    BorderRadius resolvedBorderRadius,
    double inset, {
    required bool collapseLeft,
  }) {
    if (collapseLeft) {
      final strokedRect = rect.deflate(inset);
      final maxRadius = math.min(strokedRect.width, strokedRect.height / 2);
      final trX = resolvedBorderRadius.topRight.x.clamp(0.0, maxRadius);
      final trY = resolvedBorderRadius.topRight.y.clamp(0.0, maxRadius);
      final brX = resolvedBorderRadius.bottomRight.x.clamp(0.0, maxRadius);
      final brY = resolvedBorderRadius.bottomRight.y.clamp(0.0, maxRadius);
      final path = Path()
        ..moveTo(rect.left, strokedRect.top)
        ..lineTo(strokedRect.right - trX, strokedRect.top);
      if (trX > 0 && trY > 0) {
        path.arcToPoint(
          Offset(strokedRect.right, strokedRect.top + trY),
          radius: Radius.elliptical(
            (trX - inset).clamp(0.0, double.infinity),
            (trY - inset).clamp(0.0, double.infinity),
          ),
        );
      }
      path.lineTo(strokedRect.right, strokedRect.bottom - brY);
      if (brX > 0 && brY > 0) {
        path.arcToPoint(
          Offset(strokedRect.right - brX, strokedRect.bottom),
          radius: Radius.elliptical(
            (brX - inset).clamp(0.0, double.infinity),
            (brY - inset).clamp(0.0, double.infinity),
          ),
        );
      }
      path.lineTo(rect.left, strokedRect.bottom);
      return path;
    }

    final rrect = resolvedBorderRadius.toRRect(rect).deflate(inset);
    return Path()..addRRect(rrect);
  }

  static Path _buildDashedPath(
    Rect rect,
    BorderRadius resolvedBorderRadius,
    double strokeWidth, {
    required bool collapseLeft,
  }) {
    final basePath = _buildBorderPath(
      rect,
      resolvedBorderRadius,
      strokeWidth / 2,
      collapseLeft: collapseLeft,
    );
    final dashedPath = Path();
    const cycle = _dashLength + _gapLength;
    for (final metric in basePath.computeMetrics()) {
      final totalLen = metric.length;
      if (totalLen <= 0) continue;
      if (!collapseLeft) {
        final count = math.max(1, (totalLen / cycle).round());
        final period = totalLen / count;
        final dash = period * (_dashLength / cycle);
        for (var i = 0; i < count; i++) {
          final start = i * period;
          final end = (start + dash).clamp(0.0, totalLen);
          dashedPath.addPath(metric.extractPath(start, end), Offset.zero);
        }
      } else {
        var distance = 0.0;
        while (distance < totalLen) {
          final next = (distance + _dashLength).clamp(0.0, totalLen);
          dashedPath.addPath(metric.extractPath(distance, next), Offset.zero);
          distance += cycle;
        }
      }
    }
    return dashedPath;
  }

  static Path _getOrBuildDashedPath({
    required Size size,
    required BorderRadius resolvedBorderRadius,
    required double strokeWidth,
    required bool collapseLeft,
  }) {
    final key = (size, resolvedBorderRadius, strokeWidth, collapseLeft);
    final cached = _dashedPathCache.remove(key);
    if (cached != null) {
      _dashedPathCache[key] = cached;
      return cached;
    }

    final dashedPath = _buildDashedPath(
      Offset.zero & size,
      resolvedBorderRadius,
      strokeWidth,
      collapseLeft: collapseLeft,
    );
    if (_dashedPathCache.length >= _maxDashedPathCacheSize) {
      _dashedPathCache.remove(_dashedPathCache.keys.first);
    }
    _dashedPathCache[key] = dashedPath;
    return dashedPath;
  }

  @override
  ShapeBorder scale(double t) => _ZButtonBorder(
        borderRadius: borderRadius * t,
        side: side.scale(t),
        dashed: dashed,
        collapseLeft: collapseLeft,
      );

  @override
  OutlinedBorder copyWith({BorderSide? side}) => _ZButtonBorder(
        borderRadius: borderRadius,
        side: side ?? this.side,
        dashed: dashed,
        collapseLeft: collapseLeft,
      );

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    final rrect = borderRadius.resolve(textDirection).toRRect(rect);
    return Path()..addRRect(rrect.deflate(side.width));
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final rrect = borderRadius.resolve(textDirection).toRRect(rect);
    return Path()..addRRect(rrect);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width <= 0 || rect.isEmpty) {
      return;
    }
    final strokePaint = side.toPaint()
      ..style = PaintingStyle.stroke
      ..isAntiAlias = true;

    final inset = side.width / 2;
    final resolvedBorderRadius = borderRadius.resolve(textDirection);
    if (!collapseLeft && !dashed) {
      final rrect = resolvedBorderRadius.toRRect(rect).deflate(inset);
      canvas.drawRRect(rrect, strokePaint);
      return;
    }

    if (!dashed) {
      final path = _buildBorderPath(
        rect,
        resolvedBorderRadius,
        inset,
        collapseLeft: true,
      );
      canvas.drawPath(path, strokePaint);
      return;
    }

    strokePaint.strokeCap = StrokeCap.butt;
    final dashedPath = _getOrBuildDashedPath(
      size: rect.size,
      resolvedBorderRadius: resolvedBorderRadius,
      strokeWidth: side.width,
      collapseLeft: collapseLeft,
    );
    if (rect.topLeft != Offset.zero) {
      canvas.save();
      canvas.translate(rect.left, rect.top);
      canvas.drawPath(dashedPath, strokePaint);
      canvas.restore();
    } else {
      canvas.drawPath(dashedPath, strokePaint);
    }
  }

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is _ZButtonBorder) {
      return _ZButtonBorder(
        borderRadius: BorderRadius.lerp(a.borderRadius, borderRadius, t)!,
        side: BorderSide.lerp(a.side, side, t),
        dashed: t < 0.5 ? a.dashed : dashed,
        collapseLeft: t < 0.5 ? a.collapseLeft : collapseLeft,
      );
    }
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is _ZButtonBorder) {
      return _ZButtonBorder(
        borderRadius: BorderRadius.lerp(borderRadius, b.borderRadius, t)!,
        side: BorderSide.lerp(side, b.side, t),
        dashed: t < 0.5 ? dashed : b.dashed,
        collapseLeft: t < 0.5 ? collapseLeft : b.collapseLeft,
      );
    }
    return super.lerpTo(b, t);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is _ZButtonBorder &&
        other.borderRadius == borderRadius &&
        other.side == side &&
        other.dashed == dashed &&
        other.collapseLeft == collapseLeft;
  }

  @override
  int get hashCode => Object.hash(borderRadius, side, dashed, collapseLeft);
}
