part of '../z_component_tokens.dart';

class ZButtonTokens {
  ZButtonTokens(this._t);
  final ZTokens _t;

  bool get _isDark => _t.brightness == Brightness.dark;
  Color _hoverShade(Color c) =>
      Color.lerp(c, ZTokens.pureLight, _isDark ? 0.12 : 0.14)!;
  Color _pressedShade(Color c) =>
      Color.lerp(c, ZTokens.pureDark, _isDark ? 0.16 : 0.14)!;

  Color get primaryBg => _t.primary;
  late final Color primaryBgHover = _hoverShade(_t.primary);
  late final Color primaryBgPressed =
      _isDark ? _pressedShade(_t.primary) : _t.primaryHover;
  Color get primaryText => _t.onPrimary;
  Color get primarySoftBg => _t.primarySoft;
  late final Color primarySoftHoverBg =
      Color.lerp(_t.surface, _t.primary, 0.16)!;
  late final Color primarySoftPressedBg =
      Color.lerp(_t.surface, _t.primary, 0.24)!;

  Color get secondaryBg => _t.surface;
  Color get secondaryText => _t.primary;
  Color get secondaryBorder => _t.primary;
  Color get textButtonText => _t.primary;

  // Neutral (defaultColor)
  Color get defaultBg => _t.surface;
  Color get defaultText => _t.textPrimary;
  late final Color defaultBorder =
      _ensureNonTextContrast(_t.textPlaceholder, [_t.surface], _t);
  Color get defaultSolidBg => _t.textPrimary;
  Color get defaultSolidHoverBg => _t.textSecondary;
  late final Color defaultSolidPressedBg =
      Color.lerp(_t.textPrimary, _t.textSecondary, 0.15)!;
  late final Color defaultSolidText = ZTokens.contrastOn(_t.textPrimary);
  Color get defaultFilledBg => _t.bgPage;
  Color get defaultFilledHoverBg => _t.border;
  late final Color defaultFilledPressedBg =
      Color.lerp(_t.border, _t.textPlaceholder, 0.45)!;

  // Danger palette
  Color get dangerBg => _t.danger;
  late final Color dangerBgHover = _hoverShade(_t.danger);
  late final Color dangerBgPressed = _pressedShade(_t.danger);
  late final Color dangerText = ZTokens.contrastOn(_t.danger);
  Color get dangerSoftBg => _t.dangerSoft;
  late final Color dangerSoftHoverBg = Color.lerp(_t.surface, _t.danger, 0.16)!;
  late final Color dangerSoftPressedBg =
      Color.lerp(_t.surface, _t.danger, 0.24)!;

  // Warning palette
  Color get warningBg => _t.warning;
  late final Color warningBgHover = _hoverShade(_t.warning);
  late final Color warningBgPressed = _pressedShade(_t.warning);
  late final Color warningText = ZTokens.contrastOn(_t.warning);
  late final Color warningSoftBg = _t.warningSoft;
  late final Color warningSoftHoverBg =
      Color.lerp(_t.surface, _t.warning, 0.16)!;
  late final Color warningSoftPressedBg =
      Color.lerp(_t.surface, _t.warning, 0.24)!;

  // Success palette
  Color get successBg => _t.success;
  late final Color successBgHover = _hoverShade(_t.success);
  late final Color successBgPressed = _pressedShade(_t.success);
  late final Color successText = ZTokens.contrastOn(_t.success);
  late final Color successSoftBg = _t.successSoft;
  late final Color successSoftHoverBg =
      Color.lerp(_t.surface, _t.success, 0.16)!;
  late final Color successSoftPressedBg =
      Color.lerp(_t.surface, _t.success, 0.24)!;

  // Disabled / Ghost / Focus
  late final Color disabledBg = _t.disabledBg;
  Color get disabledText => _t.disabledText;
  late final Color disabledBorder =
      Color.lerp(_t.border, _t.textPlaceholder, 0.45)!;
  Color get ghostDefaultColor => ZTokens.pureLight;
  late final Color ghostDisabledColor =
      ZTokens.pureLight.withValues(alpha: 0.40);
  late final Color focusRingColor =
      _ensureNonTextContrast(_t.primary, [_t.surface, _t.bgPage], _t);

  // Gradients (derived strictly from semantic tokens)
  late final LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      _t.primaryHover,
      _t.primary,
      Color.lerp(_t.primary, _t.headerGradientEnd, 0.45)!,
    ],
  );
  late final LinearGradient dangerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [_t.danger, _t.price],
  );
  late final LinearGradient warningGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [_t.price, _t.warning],
  );
  late final LinearGradient successGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [_t.primaryHover, _t.success],
  );
  late final LinearGradient defaultGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [_t.textPrimary, _t.textSecondary],
  );
  LinearGradient gradientForHover(LinearGradient g) => LinearGradient(
        begin: g.begin,
        end: g.end,
        stops: g.stops,
        tileMode: g.tileMode,
        transform: g.transform,
        colors: [
          for (final c in g.colors) Color.lerp(c, ZTokens.pureLight, 0.12)!,
        ],
      );
  LinearGradient gradientForPressed(LinearGradient g) => LinearGradient(
        begin: g.begin,
        end: g.end,
        stops: g.stops,
        tileMode: g.tileMode,
        transform: g.transform,
        colors: [
          for (final c in g.colors) Color.lerp(c, ZTokens.pureDark, 0.16)!,
        ],
      );

  // Geometry
  double get heightSm => 32;
  double get heightMd => 40;
  double get heightLg => 48;
  double get radius => ZRadius.pill;
  double get radiusDefaultSm => ZRadius.sm;
  double get radiusDefaultMd => ZRadius.md;
  double get radiusDefaultLg => ZRadius.md;
  double get borderWidth => 1;
  double get paddingHSm => ZSpacing.s3;
  double get paddingHMd => ZSpacing.s4;
  double get paddingHLg => ZSpacing.s6;
  double get paddingTextHSm => ZSpacing.s2;
  double get paddingTextHMd => ZSpacing.s3;
  double get paddingTextHLg => ZSpacing.s4;
  double get iconSizeSm => 14;
  double get iconSizeMd => 16;
  double get iconSizeLg => 18;
  double get iconGapSm => ZSpacing.s1;
  double get iconGapMd => 6;
  double get iconGapLg => ZSpacing.s2;
}

class ZTagTokens {
  ZTagTokens(this._t);
  final ZTokens _t;

  bool get _isDark => _t.brightness == Brightness.dark;

  Color _softBg(Color accent) =>
      Color.lerp(_t.surface, accent, _isDark ? 0.22 : 0.10)!;

  Color _readableOnSurface(Color accent) {
    final luminance = accent.computeLuminance();
    if (!_isDark && luminance > 0.45) {
      return Color.lerp(accent, _t.textPrimary, 0.55)!;
    }
    if (_isDark && luminance < 0.12) {
      return Color.lerp(accent, _t.textPrimary, 0.55)!;
    }
    return accent;
  }

  late final Color _primaryReadable = _readableOnSurface(_t.primary);
  late final Color _successReadable = _readableOnSurface(_t.success);
  late final Color _warningReadable = _readableOnSurface(_t.warning);
  late final Color _dangerReadable = _readableOnSurface(_t.danger);
  late final Color _priceReadable = _readableOnSurface(_t.price);

  // Default (neutral)
  Color get defaultSolidBg => _t.textPrimary;
  late final Color defaultSolidText = ZTokens.contrastOn(_t.textPrimary);
  late final Color defaultSoftBg = _softBg(_t.textSecondary);
  Color get defaultSoftText => _t.textSecondary;
  Color get defaultOutlinedBorder => _t.border;
  Color get defaultOutlinedText => _t.textSecondary;

  // Primary
  Color get primarySolidBg => _t.primary;
  Color get primarySolidText => _t.onPrimary;
  Color get primarySoftBg => _t.primarySoft;
  Color get primarySoftText => _primaryReadable;
  Color get primaryOutlinedBorder => _primaryReadable;
  Color get primaryOutlinedText => _primaryReadable;

  // Success
  Color get successSolidBg => _t.success;
  late final Color successSolidText = ZTokens.contrastOn(_t.success);
  late final Color successSoftBg = _t.successSoft;
  Color get successSoftText => _successReadable;
  Color get successOutlinedBorder => _successReadable;
  Color get successOutlinedText => _successReadable;

  // Warning
  Color get warningSolidBg => _t.warning;
  late final Color warningSolidText = ZTokens.contrastOn(_t.warning);
  late final Color warningSoftBg = _t.warningSoft;
  Color get warningSoftText => _warningReadable;
  Color get warningOutlinedBorder => _warningReadable;
  Color get warningOutlinedText => _warningReadable;

  // Danger
  Color get dangerSolidBg => _t.danger;
  late final Color dangerSolidText = ZTokens.contrastOn(_t.danger);
  Color get dangerSoftBg => _t.dangerSoft;
  Color get dangerSoftText => _dangerReadable;
  Color get dangerOutlinedBorder => _dangerReadable;
  Color get dangerOutlinedText => _dangerReadable;

  // Price
  Color get priceSolidBg => _t.price;
  late final Color priceSolidText = ZTokens.contrastOn(_t.price);
  late final Color priceSoftBg = _softBg(_t.price);
  Color get priceSoftText => _priceReadable;
  Color get priceOutlinedBorder => _priceReadable;
  Color get priceOutlinedText => _priceReadable;

  // Disabled
  late final Color disabledBg = _t.disabledBg;
  Color get disabledText => _t.disabledText;
  Color get disabledBorder => _t.border;

  // Geometry
  double get minHeightSm => 18;
  double get minHeightMd => 22;
  double get minHeightLg => 26;
  double get paddingHSm => ZSpacing.s1;
  double get paddingHMd => ZSpacing.s2;
  double get paddingHLg => ZSpacing.s3;
  double get paddingVSm => 2;
  double get paddingVMd => ZSpacing.s1 / 2;
  double get paddingVLg => ZSpacing.s1;
  double get iconSizeSm => 10;
  double get iconSizeMd => 12;
  double get iconSizeLg => 14;
  double get iconGap => ZSpacing.s1;
  double get radius => ZRadius.sm;
  double get radiusPill => ZRadius.pill;
  double get borderWidth => 1;
  double get minTouchTarget => 44;
}

class ZBadgeTokens {
  ZBadgeTokens(this._t);
  final ZTokens _t;

  Color get dangerBg => _t.danger;
  late final Color dangerText = ZTokens.contrastOn(_t.danger);
  Color get primaryBg => _t.primary;
  Color get primaryText => _t.onPrimary;
  Color get warningBg => _t.warning;
  late final Color warningText = ZTokens.contrastOn(_t.warning);
  Color get successBg => _t.success;
  late final Color successText = ZTokens.contrastOn(_t.success);
  Color get neutralBg => _t.textSecondary;
  Color get neutralText => _t.surface;
  Color get borderColor => _t.surface;

  double get dotSize => 8;
  double get minHeight => 18;
  double get radius => ZRadius.pill;
}
