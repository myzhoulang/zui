import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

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

  @override
  State<ZBaseButton> createState() => _ZBaseButtonState();
}

class _ZBaseButtonState extends State<ZBaseButton> {
  static final RegExp _twoChineseChars = RegExp(r'^[\u4e00-\u9fa5]{2}$');

  late bool _innerLoading;
  Timer? _delayTimer;
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _innerLoading = widget.loading &&
        (widget.loadingDelay == null || widget.loadingDelay == Duration.zero);
    if (widget.loading && !_innerLoading) {
      _startDelayTimer();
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
        } else {
          _innerLoading = false;
          _startDelayTimer();
        }
      } else {
        _innerLoading = false;
      }
    }
  }

  @override
  void dispose() {
    _cancelDelayTimer();
    super.dispose();
  }

  void _startDelayTimer() {
    _delayTimer = Timer(widget.loadingDelay!, () {
      if (mounted) {
        setState(() => _innerLoading = true);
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

  _ZButtonStyleColors _resolveColors({
    required ZButtonTokens t,
    required ZBaseButtonColor color,
    required ZBaseButtonVariant variant,
    required bool isDisabled,
    required bool isGhost,
  }) {
    final (
      solidBg,
      solidHoverBg,
      solidPressedBg,
      solidFg,
      softBg,
      softHoverBg,
      softPressedBg,
      accent,
      accentHover,
      accentPressed,
      accentBorder,
    ) = switch (color) {
      ZBaseButtonColor.primary => (
          t.primaryBg,
          t.primaryBgHover,
          t.primaryBgPressed,
          t.primaryText,
          t.primarySoftBg,
          t.primarySoftHoverBg,
          t.primarySoftPressedBg,
          t.primaryBg,
          t.primaryBgHover,
          t.primaryBgPressed,
          t.secondaryBorder,
        ),
      ZBaseButtonColor.danger => (
          t.dangerBg,
          t.dangerBgHover,
          t.dangerBgPressed,
          t.dangerText,
          t.dangerSoftBg,
          t.dangerSoftHoverBg,
          t.dangerSoftPressedBg,
          t.dangerBg,
          t.dangerBgHover,
          t.dangerBgPressed,
          t.dangerBg,
        ),
      ZBaseButtonColor.warning => (
          t.warningBg,
          t.warningBgHover,
          t.warningBgPressed,
          t.warningText,
          t.warningSoftBg,
          t.warningSoftHoverBg,
          t.warningSoftPressedBg,
          t.warningBg,
          t.warningBgHover,
          t.warningBgPressed,
          t.warningBg,
        ),
      ZBaseButtonColor.success => (
          t.successBg,
          t.successBgHover,
          t.successBgPressed,
          t.successText,
          t.successSoftBg,
          t.successSoftHoverBg,
          t.successSoftPressedBg,
          t.successBg,
          t.successBgHover,
          t.successBgPressed,
          t.successBg,
        ),
      ZBaseButtonColor.defaultColor => (
          t.defaultSolidBg,
          t.defaultSolidHoverBg,
          t.defaultSolidPressedBg,
          t.defaultSolidText,
          t.defaultFilledBg,
          t.defaultFilledHoverBg,
          t.defaultFilledPressedBg,
          t.defaultText,
          t.primaryBg,
          t.primaryBgPressed,
          t.defaultBorder,
        ),
    };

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
      final ghostAccent =
          color == ZBaseButtonColor.defaultColor ? t.ghostDefaultColor : accent;
      final ghostHover = color == ZBaseButtonColor.defaultColor
          ? t.primaryBgHover
          : accentHover;
      final ghostPressed = color == ZBaseButtonColor.defaultColor
          ? t.primaryBgPressed
          : accentPressed;
      final fg = _pressed
          ? ghostPressed
          : _hovered
              ? ghostHover
              : ghostAccent;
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
        ZBaseButtonVariant.filled =>
          _ZButtonStyleColors(
            bg: t.disabledBg,
            fg: t.disabledText,
            border: t.disabledBorder,
          ),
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

    if (variant == ZBaseButtonVariant.gradient) {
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
        fg: solidFg,
        border: null,
        gradient: activeGradient,
      );
    }

    return switch (variant) {
      ZBaseButtonVariant.solid => _ZButtonStyleColors(
          bg: _pressed
              ? solidPressedBg
              : _hovered
                  ? solidHoverBg
                  : solidBg,
          fg: solidFg,
          border: null,
        ),
      ZBaseButtonVariant.outlined ||
      ZBaseButtonVariant.dashed =>
        _ZButtonStyleColors(
          bg: t.defaultBg,
          fg: _pressed
              ? accentPressed
              : _hovered
                  ? accentHover
                  : accent,
          border: _pressed
              ? accentPressed
              : _hovered
                  ? accentHover
                  : accentBorder,
        ),
      ZBaseButtonVariant.filled => _ZButtonStyleColors(
          bg: _pressed
              ? softPressedBg
              : _hovered
                  ? softHoverBg
                  : softBg,
          fg: _pressed
              ? accentPressed
              : _hovered
                  ? accentHover
                  : accent,
          border: null,
        ),
      ZBaseButtonVariant.text => _ZButtonStyleColors(
          bg: _pressed
              ? softPressedBg
              : _hovered
                  ? softHoverBg
                  : Colors.transparent,
          fg: _pressed
              ? accentPressed
              : _hovered
                  ? accentHover
                  : accent,
          border: null,
        ),
      ZBaseButtonVariant.gradient => _ZButtonStyleColors(
          bg: Colors.transparent,
          fg: solidFg,
          border: null,
        ),
      ZBaseButtonVariant.link => _ZButtonStyleColors(
          bg: Colors.transparent,
          fg: _pressed
              ? accentPressed
              : _hovered
                  ? accentHover
                  : accent,
          border: null,
        ),
    };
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

    final Widget? styledIcon = leadingOrTrailingIcon == null
        ? null
        : IconTheme(
            data: IconThemeData(size: iconSize, color: colors.fg),
            child: leadingOrTrailingIcon,
          );

    final Widget? textOrChild = widget.child != null
        ? DefaultTextStyle.merge(style: textStyle, child: widget.child!)
        : formattedLabel != null
            ? Text(
                formattedLabel,
                textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                style: textStyle,
              )
            : null;

    final Widget content;
    if (textOrChild == null) {
      content = styledIcon ?? const SizedBox.shrink();
    } else if (styledIcon == null) {
      content = textOrChild;
    } else {
      final children = widget.iconPosition == ZBaseButtonIconPosition.start
          ? [styledIcon, SizedBox(width: iconGap), Flexible(child: textOrChild)]
          : [
              Flexible(child: textOrChild),
              SizedBox(width: iconGap),
              styledIcon,
            ];
      content = Row(
        mainAxisSize: widget.block ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: children,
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

    if (_innerLoading) {
      buttonBody = Opacity(opacity: 0.65, child: buttonBody);
    }

    final cursor = enabled
        ? SystemMouseCursors.click
        : isDisabled
            ? SystemMouseCursors.forbidden
            : SystemMouseCursors.basic;

    final inkWell = InkWell(
      customBorder: shapeBorder,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      mouseCursor: cursor,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      onTap: enabled ? effectiveAction : null,
      onLongPress: enabled ? widget.onLongPress : null,
      onHover: (v) {
        if (_hovered != v) setState(() => _hovered = v);
      },
      onHighlightChanged: (v) {
        if (_pressed != v) setState(() => _pressed = v);
      },
      onFocusChange: (v) {
        if (_focused != v) setState(() => _focused = v);
      },
      child: buttonBody,
    );

    Widget result = AnimatedContainer(
      duration: ZMotion.fast,
      width: isCircle
          ? height
          : widget.block
              ? double.infinity
              : isSquare
                  ? height
                  : null,
      height: height,
      decoration: ShapeDecoration(
        shape: RoundedRectangleBorder(borderRadius: borderRadius),
        shadows: _focused && enabled
            ? [
                BoxShadow(
                  color: t.focusRingColor,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: Material(
        color: colors.gradient != null ? Colors.transparent : colors.bg,
        shape: shapeBorder,
        clipBehavior: Clip.antiAlias,
        child: colors.gradient != null
            ? Ink(
                decoration: BoxDecoration(gradient: colors.gradient),
                child: inkWell,
              )
            : inkWell,
      ),
    );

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
    if (!collapseLeft && !dashed) {
      final rrect = borderRadius.resolve(textDirection).toRRect(rect).deflate(
            inset,
          );
      canvas.drawRRect(rrect, strokePaint);
      return;
    }

    final Path path;
    if (collapseLeft) {
      final strokedRect = rect.deflate(inset);
      final resolved = borderRadius.resolve(textDirection);
      final maxRadius = math.min(strokedRect.width, strokedRect.height / 2);
      final trX = resolved.topRight.x.clamp(0.0, maxRadius);
      final trY = resolved.topRight.y.clamp(0.0, maxRadius);
      final brX = resolved.bottomRight.x.clamp(0.0, maxRadius);
      final brY = resolved.bottomRight.y.clamp(0.0, maxRadius);
      path = Path()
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
    } else {
      final rrect = borderRadius.resolve(textDirection).toRRect(rect).deflate(
            inset,
          );
      path = Path()..addRRect(rrect);
    }

    if (!dashed) {
      canvas.drawPath(path, strokePaint);
      return;
    }

    strokePaint.strokeCap = StrokeCap.butt;
    const cycle = _dashLength + _gapLength;
    for (final metric in path.computeMetrics()) {
      final totalLen = metric.length;
      if (totalLen <= 0) continue;
      if (!collapseLeft) {
        final count = math.max(1, (totalLen / cycle).round());
        final period = totalLen / count;
        final dash = period * (_dashLength / cycle);
        for (var i = 0; i < count; i++) {
          final start = i * period;
          final end = (start + dash).clamp(0.0, totalLen);
          canvas.drawPath(metric.extractPath(start, end), strokePaint);
        }
      } else {
        var distance = 0.0;
        while (distance < totalLen) {
          final next = (distance + _dashLength).clamp(0.0, totalLen);
          canvas.drawPath(metric.extractPath(distance, next), strokePaint);
          distance += cycle;
        }
      }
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
