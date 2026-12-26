part of '../z_component_tokens.dart';

class ZFilterChipTokens {
  ZFilterChipTokens(this._t);
  final ZTokens _t;

  Color get selectedBg => _t.primary;
  Color get selectedText => _t.onPrimary;
  Color get badgeBg => _t.primaryBadgeSoft;
  late final Color badgeCheck =
      _ensureNonTextContrast(_t.primary, [badgeBg], _t);
  late final Color unselectedBg = Color.lerp(_t.bgPage, _t.textPrimary, 0.05)!;
  Color get unselectedText => _t.textSecondary;
  Color get disabledBg => _t.disabledBg;
  Color get disabledText => _t.disabledText;
  Color get iconColor => _t.onPrimary;
  double get iconSize => 12;
  double get iconGap => ZSpacing.s1;
  double get height => 24;
  double get radius => ZRadius.sm;
}

class ZFormTokens {
  const ZFormTokens(this._t);
  final ZTokens _t;

  Color get groupBg => _t.surface;
  Color get groupBorderColor => _t.border;
  Color get headerColor => _t.textSecondary;
  Color get footerColor => _t.textTertiary;

  double get groupRadius => ZRadius.lg;
  double get groupBorderWidth => 1;
  double get headerPaddingH => ZSpacing.s4;
  double get headerPaddingTop => ZSpacing.s3;
  double get headerPaddingBottom => ZSpacing.s2;
  double get footerPaddingH => ZSpacing.s4;
  double get footerPaddingTop => ZSpacing.s2;
  double get footerPaddingBottom => ZSpacing.s2;
  double get insetPaddingH => ZSpacing.s4;
}

class ZFormRowTokens {
  ZFormRowTokens(this._t);
  final ZTokens _t;

  Color get bg => _t.surface;
  late final Color pressedBg = Color.lerp(_t.surface, _t.textPrimary, 0.04)!;
  Color get disabledBg => _t.disabledBg;
  Color get labelColor => _t.textPrimary;
  Color get valueColor => _t.textPrimary;
  Color get placeholderColor => _t.textPlaceholder;
  Color get helperColor => _t.textTertiary;
  Color get disabledText => _t.disabledText;
  Color get requiredColor => _t.danger;
  Color get errorColor => _t.danger;
  Color get dividerColor => _t.border;
  Color get arrowColor => _t.textTertiary;
  Color get iconColor => _t.textSecondary;
  late final Color clearIconColor =
      _ensureNonTextContrast(_t.textSecondary, [_t.surface], _t);
  Color get loadingIndicatorColor => _t.primary;
  Color get counterColor => _t.textTertiary;
  Color get counterLimitColor => _t.danger;

  // Geometry
  double get minHeight => 48;
  double get minTouchTarget => 44;
  double get paddingH => ZSpacing.s4;
  double get paddingV => ZSpacing.s3;
  double get gap => ZSpacing.s3;
  double get verticalGap => ZSpacing.s2;
  double get labelMinWidth => 76;
  double get labelMaxWidth => 120;
  double get iconSize => 18;
  double get arrowSize => 20;
  double get dividerHeight => 1;
  double get dividerIndent => ZSpacing.s4;
  double get radius => ZRadius.md;
}

class ZCalendarSheetTokens {
  ZCalendarSheetTokens(this._t);
  final ZTokens _t;

  Color get bg => _t.surface;
  Color get weekdayTextColor => _t.textTertiary;
  Color get monthTitleColor => _t.textPrimary;
  Color get dayTextColor => _t.textPrimary;
  Color get disabledDayColor => _t.disabledText;
  Color get todayTextColor => _t.primary;
  Color get selectedBg => _t.primary;
  Color get selectedText => _t.onPrimary;
  Color get rangeBg => _t.primarySoft;
  Color get rangeText => _t.textPrimary;
  Color get subLabelColor => _t.textTertiary;
  Color get selectedSubLabelColor => _t.onPrimary;
  late final Color pressedBg = Color.lerp(_t.surface, _t.textPrimary, 0.05)!;
  Color get dividerColor => _t.border;

  double get dayCellMinHeight => 48;
  double get weekdayHeight => 36;
  double get radius => ZRadius.md;
  double get paddingH => ZSpacing.s2;
  double get monthGap => ZSpacing.s4;
}

class ZPickerTokens {
  ZPickerTokens(this._t);
  final ZTokens _t;

  bool get _isDark => _t.brightness == Brightness.dark;

  Color get bg => _t.surface;
  Color get selectedTextColor => _t.textPrimary;
  late final Color unselectedTextColor =
      Color.lerp(_t.surface, _t.textPrimary, _isDark ? 0.42 : 0.40)!;
  Color get disabledTextColor => _t.disabledText;
  Color get indicatorBg => Colors.transparent;
  Color get indicatorBorderColor => _t.border;
  Color get fadeColor => _t.surface;
  late final Color focusRingColor = _t.primary.withValues(alpha: 0.25);

  double get itemExtent => 44;
  int get visibleItemCount => 5;
  double get horizontalPadding => ZSpacing.s3;
  double get indicatorRadius => 0;
  double get indicatorHorizontalMargin => 0;
  double get borderWidth => 0.5;
}

class ZNumberKeyboardTokens {
  ZNumberKeyboardTokens(this._t);
  final ZTokens _t;

  bool get _isDark => _t.brightness == Brightness.dark;

  Color get bg => _t.bgPage;
  Color get headerBg => _t.surface;
  Color get headerBorderColor => _t.border;
  Color get titleColor => _t.textSecondary;
  Color get closeIconColor => _t.textSecondary;
  Color get keyBg => _t.surface;
  late final Color keyPressedBg = Color.lerp(_t.surface, _t.textPrimary, 0.08)!;
  Color get keyTextColor => _t.textPrimary;
  late final Color actionKeyBg = Color.lerp(_t.bgPage, _t.textPrimary, 0.04)!;
  Color get confirmBg => _t.primary;
  late final Color confirmPressedBg = Color.lerp(
    _t.primary,
    _isDark ? ZTokens.pureLight : ZTokens.pureDark,
    0.12,
  )!;
  Color get confirmTextColor => _t.onPrimary;
  Color get disabledConfirmBg => _t.disabledBg;
  Color get disabledConfirmTextColor => _t.disabledText;

  double get keyMinHeight => 48;
  double get keyGap => ZSpacing.s2;
  double get padding => ZSpacing.s2;
  double get keyRadius => ZRadius.md;
  double get headerMinHeight => 44;
  double get minTouchTarget => 44;
}

class ZPasscodeInputTokens {
  ZPasscodeInputTokens(this._t);
  final ZTokens _t;

  Color get cellBg => _t.surface;
  Color get disabledBg => _t.disabledBg;
  Color get borderColor => _t.border;
  Color get focusedBorderColor => _t.primary;
  Color get errorBorderColor => _t.danger;
  Color get textColor => _t.textPrimary;
  Color get disabledTextColor => _t.disabledText;
  Color get dotColor => _t.textPrimary;
  Color get cursorColor => _t.primary;
  Color get helperColor => _t.textTertiary;
  Color get errorColor => _t.danger;
  late final Color focusRingColor = _t.primary.withValues(alpha: 0.2);

  double get cellMinHeight => 48;
  double get cellGap => ZSpacing.s2;
  double get cellRadius => ZRadius.md;
  double get borderWidth => 1;
  double get focusedBorderWidth => 1.5;
  double get dotSize => 10;
  double get cursorWidth => 1.5;
  double get cursorHeight => 20;
}

class ZStepperTokens {
  const ZStepperTokens(this._t);
  final ZTokens _t;

  Color get buttonBg => _t.bgPage;
  Color get buttonPressedBg => _t.border;
  Color get buttonDisabledBg => _t.disabledBg;
  Color get iconColor => _t.textPrimary;
  Color get disabledIconColor => _t.disabledText;
  Color get valueBg => _t.bgPage;
  Color get valueTextColor => _t.textPrimary;
  Color get disabledTextColor => _t.disabledText;
  Color get borderColor => _t.border;
  Color get roundPlusBg => _t.primary;
  Color get roundPlusIconColor => _t.onPrimary;
  Color get roundMinusBorderColor => _t.primary;
  Color get roundMinusIconColor => _t.primary;

  double get radius => ZRadius.sm;
  double get visualButtonSize => 28;
  double get minTouchTarget => 44;
  double get minValueWidth => 40;
  double get gap => 2;
}

class ZUploaderTokens {
  ZUploaderTokens(this._t);
  final ZTokens _t;

  Color get tileBg => _t.bgPage;
  Color get tileBorderColor => _t.border;
  Color get uploadIconColor => _t.textTertiary;
  Color get uploadTextColor => _t.textSecondary;
  late final Color deleteBg = ZTokens.pureDark.withValues(alpha: 0.65);
  Color get deleteIconColor => ZTokens.pureLight;
  Color get statusScrim => ZTokens.scrim;
  Color get statusTextColor => ZTokens.pureLight;
  Color get errorBg => _t.dangerSoft;
  Color get errorColor => _t.danger;
  Color get progressColor => _t.primary;

  double get tileRadius => ZRadius.md;
  double get gridGap => ZSpacing.s2;
  double get minTouchTarget => 44;
}

class ZCascaderTokens {
  const ZCascaderTokens(this._t);
  final ZTokens _t;

  Color get bg => _t.surface;
  Color get selectedTextColor => _t.primary;
  Color get selectedIconColor => _t.primary;
  Color get unselectedTextColor => _t.textPrimary;
  Color get disabledTextColor => _t.disabledText;
  Color get placeholderColor => _t.textTertiary;
  Color get dividerColor => _t.border;

  double get listHeight => 320;
}

class ZSliderTokens {
  const ZSliderTokens(this._t);
  final ZTokens _t;

  Color get activeTrackColor => _t.primary;
  Color get inactiveTrackColor => _t.border;
  Color get disabledActiveTrackColor => _t.disabledText;
  Color get disabledInactiveTrackColor => _t.disabledBg;
  Color get thumbColor => _t.surface;
  Color get thumbBorderColor => _t.primary;
  Color get disabledThumbBorderColor => _t.disabledText;
  Color get valueLabelBg => _t.textPrimary;
  Color get valueLabelText => _t.surface;
  Color get markTextColor => _t.textTertiary;

  double get trackHeight => 4;
  double get thumbSize => 22;
  double get minTouchTarget => 44;
}

class ZRateTokens {
  const ZRateTokens(this._t);
  final ZTokens _t;

  Color get activeColor => _t.warning;
  Color get voidColor => _t.border;
  Color get disabledActiveColor => _t.disabledText;
  Color get disabledVoidColor => _t.disabledBg;

  double get iconSize => 24;
  double get gutter => ZSpacing.s1;
  double get minTouchTarget => 44;
}

class ZSwitchTokens {
  ZSwitchTokens(this._t);
  final ZTokens _t;

  Color get activeTrackColor => _t.primary;
  late final Color inactiveTrackColor = _ensureNonTextContrast(
    Color.lerp(_t.border, _t.textPlaceholder, 0.40)!,
    [_t.surface, thumbColor],
    _t,
  );
  late final Color disabledActiveTrackColor =
      Color.lerp(_t.surface, _t.primary, 0.35)!;
  Color get disabledInactiveTrackColor => _t.disabledBg;
  Color get thumbColor => ZTokens.pureLight;
  late final Color disabledThumbColor =
      ZTokens.pureLight.withValues(alpha: 0.78);
  Color get loadingIndicatorColor => _t.primary;
  late final Color shadowColor = ZTokens.pureDark.withValues(alpha: 0.14);

  double get trackWidth => 48;
  double get trackHeight => 28;
  double get thumbSize => 22;
  double get thumbPadding => 3;
  double get minTouchTarget => 44;
}

class ZCheckboxTokens {
  ZCheckboxTokens(this._t);
  final ZTokens _t;

  Color get checkedBg => _t.primary;
  Color get checkedBorder => _t.primary;
  Color get checkedIconColor => _t.onPrimary;
  Color get uncheckedBg => _t.surface;
  late final Color uncheckedBorder =
      _ensureNonTextContrast(_t.textPlaceholder, [_t.surface], _t);
  Color get disabledBg => _t.disabledBg;
  Color get disabledBorder => _t.border;
  Color get disabledIconColor => _t.disabledText;
  Color get labelColor => _t.textPrimary;
  Color get descriptionColor => _t.textSecondary;
  Color get disabledLabelColor => _t.disabledText;

  double get boxSize => 20;
  double get iconSize => 14;
  double get radius => ZRadius.sm;
  double get borderWidth => 1.5;
  double get labelGap => ZSpacing.s2;
  double get minTouchTarget => 44;
}

class ZRadioTokens {
  ZRadioTokens(this._t);
  final ZTokens _t;

  Color get selectedBorder => _t.primary;
  Color get selectedDot => _t.primary;
  Color get unselectedBg => _t.surface;
  late final Color unselectedBorder =
      _ensureNonTextContrast(_t.textPlaceholder, [_t.surface], _t);
  Color get disabledBg => _t.disabledBg;
  Color get disabledBorder => _t.border;
  Color get disabledDot => _t.disabledText;
  Color get labelColor => _t.textPrimary;
  Color get descriptionColor => _t.textSecondary;
  Color get disabledLabelColor => _t.disabledText;

  double get outerSize => 20;
  double get innerDotSize => 10;
  double get borderWidth => 1.5;
  double get labelGap => ZSpacing.s2;
  double get minTouchTarget => 44;
}

class ZSearchBarTokens {
  ZSearchBarTokens(this._t);
  final ZTokens _t;

  Color get bg => _t.surface;
  Color get fieldBg => _t.bgPage;
  Color get elevatedFieldBg => _t.surface;
  Color get textColor => _t.textPrimary;
  Color get placeholderColor => _t.textPlaceholder;
  late final Color iconColor =
      _ensureNonTextContrast(_t.textSecondary, [fieldBg, elevatedFieldBg], _t);
  late final Color clearIconColor =
      _ensureNonTextContrast(_t.textSecondary, [fieldBg, elevatedFieldBg], _t);
  Color get actionTextColor => _t.primary;
  Color get cancelTextColor => _t.textSecondary;
  Color get disabledBg => _t.disabledBg;
  Color get disabledText => _t.disabledText;
  Color get focusedBorderColor => _t.primary;
  late final Color borderColor =
      _ensureNonTextContrast(_t.border, [_t.surface], _t);
  late final Color pressedBg = Color.lerp(_t.surface, _t.textPrimary, 0.05)!;
  Color get loadingIndicatorColor => _t.primary;

  // Geometry (1A airy density)
  double get barPaddingH => ZSpacing.s4;
  double get barPaddingV => ZSpacing.s2;
  double get fieldMinHeight => 40;
  double get minTouchTarget => 44;
  double get fieldPaddingH => ZSpacing.s3;
  double get fieldPaddingV => ZSpacing.s2;
  double get iconSize => 18;
  double get gap => ZSpacing.s2;
  double get radiusRounded => ZRadius.md;
  double get radiusPill => ZRadius.pill;
  double get borderWidth => 1;
}
