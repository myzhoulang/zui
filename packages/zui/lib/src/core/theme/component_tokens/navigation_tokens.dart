part of '../z_component_tokens.dart';

class ZTabsTokens {
  ZTabsTokens(this._t);
  final ZTokens _t;

  Color get bg => _t.surface;
  Color get verticalNavBg => _t.bgPage;
  Color get verticalActiveBg => _t.surface;
  Color get indicator => _t.primary;
  Color get activeText => _t.textPrimary;
  Color get inactiveText => _t.textSecondary;
  Color get disabledText => _t.disabledText;
  Color get border => _t.border;
  Color get cardActiveBg => _t.primary;
  Color get cardActiveText => _t.onPrimary;
  Color get cardInactiveBg => _t.surface;
  Color get cardInactiveText => _t.primary;
  Color get cardBorder => _t.primary;
  Color get badgeBg => _t.danger;
  late final Color badgeText = ZTokens.contrastOn(_t.danger);
  double get height => 44;
  double get cardHeight => 32;
  double get lineWidth => 32;
  double get lineHeight => 3;
  double get verticalIndicatorWidth => 3;
  double get verticalIndicatorHeight => 18;
  double get verticalNavWidth => 92;
  double get verticalItemHeight => 46;
  double get radius => ZRadius.sm;
}

class ZAppBarTokens {
  ZAppBarTokens(this._t);
  final ZTokens _t;

  Color get bg => _t.surface;
  Color get foreground => _t.textPrimary;
  Color get subtitleColor => _t.textSecondary;
  Color get borderColor => _t.border;
  late final Color pressedBg = Color.lerp(_t.surface, _t.textPrimary, 0.06)!;

  Color get primaryBg => _t.primary;
  LinearGradient get primaryGradient => _t.headerGradient;
  Color get primaryForeground => _t.onPrimary;
  late final Color primarySubtitleColor = _t.onPrimary.withValues(alpha: 0.80);
  late final Color primaryPressedBg =
      Color.lerp(_t.primary, _t.onPrimary, 0.14)!;

  Color get transparentForeground => _t.textPrimary;
  Color get badgeBg => _t.danger;
  late final Color badgeText = ZTokens.contrastOn(_t.danger);

  // Geometry (1A airy density)
  double get minHeight => 48;
  double get minHeightWithSubtitle => 60;
  double get minTouchTarget => 44;
  double get paddingH => ZSpacing.s2;
  double get iconSize => 22;
  double get dividerHeight => 1;
}

class ZBottomBarTokens {
  ZBottomBarTokens(this._t);
  final ZTokens _t;

  bool get _isDark => _t.brightness == Brightness.dark;

  Color get bg => _t.surface;
  Color get borderColor => _t.border;
  Color get priceColor => _t.price;
  Color get priceLabelColor => _t.textSecondary;
  Color get subTextColor => _t.textTertiary;
  Color get badgeBg => _t.danger;
  late final Color badgeText = ZTokens.contrastOn(_t.danger);
  Color get iconColor => _t.textSecondary;
  Color get iconActiveColor => _t.primary;
  late final Color pressedBg = Color.lerp(_t.surface, _t.textPrimary, 0.05)!;
  Color get disabledText => _t.disabledText;
  Color get tipBg => _t.warningSoft;
  Color get tipText => _t.warning;
  late final Color shadowColor = _t.textPrimary.withValues(
    alpha: _isDark ? 0.24 : 0.06,
  );

  // Geometry (1A airy density)
  double get minHeight => 56;
  double get minTouchTarget => 44;
  double get paddingH => ZSpacing.s4;
  double get paddingV => ZSpacing.s3;
  double get actionGap => ZSpacing.s2;
  double get sectionGap => ZSpacing.s3;
  double get iconSize => 20;
  double get borderWidth => 1;
  double get badgeMinSize => 16;
}

class ZTabBarTokens {
  const ZTabBarTokens(this._t);
  final ZTokens _t;

  Color get bg => _t.surface;
  Color get borderColor => _t.border;
  Color get activeColor => _t.primary;
  Color get inactiveColor => _t.textSecondary;

  double get minHeight => 52;
  double get iconSize => 22;
  double get itemGap => 2;
}

class ZDropdownMenuTokens {
  ZDropdownMenuTokens(this._t);
  final ZTokens _t;

  bool get _isDark => _t.brightness == Brightness.dark;

  Color get barBg => _t.surface;
  Color get barBorderColor => _t.border;
  Color get activeColor => _t.primary;
  Color get inactiveColor => _t.textPrimary;
  Color get disabledColor => _t.disabledText;
  Color get panelBg => _t.surface;
  Color get scrim => ZTokens.scrim;
  Color get optionTextColor => _t.textPrimary;
  Color get optionSubtitleColor => _t.textSecondary;
  late final Color optionPressedBg =
      Color.lerp(_t.surface, _t.textPrimary, 0.04)!;
  Color get optionDividerColor => _t.border;
  late final Color panelShadowColor =
      _t.textPrimary.withValues(alpha: _isDark ? 0.28 : 0.08);

  double get barHeight => 44;
  double get barBorderWidth => 0.5;
  double get panelRadius => ZRadius.lg;
  double get optionMinHeight => 46;
  double get optionPaddingH => ZSpacing.s4;
  double get optionPaddingV => ZSpacing.s3;
  double get optionSubtitleGap => ZSpacing.s1;
  double get optionCheckSize => 18;
  double get optionDividerHeight => 0.5;
  double get optionDividerIndent => ZSpacing.s4;
  double get maxPanelHeightRatio => 0.6;
}
