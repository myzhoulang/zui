import 'package:flutter/material.dart';

import 'z_tokens.dart';

const double _kMinNonTextContrast = 3.2;
const int _kContrastBlendSteps = 20;

double _contrastRatio(Color a, Color b) {
  final l1 = a.computeLuminance();
  final l2 = b.computeLuminance();
  final lighter = l1 > l2 ? l1 : l2;
  final darker = l1 > l2 ? l2 : l1;
  return (lighter + 0.05) / (darker + 0.05);
}

double _minContrastAgainst(Color candidate, List<Color> backgrounds) {
  var minRatio = double.infinity;
  for (final bg in backgrounds) {
    final ratio = _contrastRatio(candidate, bg);
    if (ratio < minRatio) {
      minRatio = ratio;
    }
  }
  return minRatio;
}

/// Ensures [candidate] meets [minRatio] WCAG contrast against every color in
/// [backgrounds] by blending toward [tokens.textPrimary] (or [tokens.surface]
/// as a fallback) in bounded steps.
Color _ensureNonTextContrast(
  Color candidate,
  List<Color> backgrounds,
  ZTokens tokens, {
  double minRatio = _kMinNonTextContrast,
}) {
  var bestColor = candidate;
  var bestRatio = _minContrastAgainst(candidate, backgrounds);
  if (bestRatio >= minRatio) {
    return candidate;
  }

  for (final target in [tokens.textPrimary, tokens.surface]) {
    for (var step = 1; step <= _kContrastBlendSteps; step++) {
      final t = step / _kContrastBlendSteps;
      final blended = Color.lerp(candidate, target, t)!;
      final ratio = _minContrastAgainst(blended, backgrounds);
      if (ratio >= minRatio) {
        return blended;
      }
      if (ratio > bestRatio) {
        bestRatio = ratio;
        bestColor = blended;
      }
    }
  }

  return bestColor;
}

final Expando<_ZComponentTokensCache> _componentTokensCache =
    Expando<_ZComponentTokensCache>('ZComponentTokens');

class _ZComponentTokensCache {
  _ZComponentTokensCache(this._t);

  final ZTokens _t;

  late final ZButtonTokens button = ZButtonTokens(_t);
  late final ZFilterChipTokens filterChip = ZFilterChipTokens(_t);
  late final ZStepperTokens stepper = ZStepperTokens(_t);
  late final ZUploaderTokens uploader = ZUploaderTokens(_t);
  late final ZCascaderTokens cascader = ZCascaderTokens(_t);
  late final ZSliderTokens slider = ZSliderTokens(_t);
  late final ZRateTokens rate = ZRateTokens(_t);
  late final ZBadgeTokens badge = ZBadgeTokens(_t);
  late final ZTabBarTokens tabBar = ZTabBarTokens(_t);
  late final ZDropdownMenuTokens dropdownMenu = ZDropdownMenuTokens(_t);
  late final ZCollapseTokens collapse = ZCollapseTokens(_t);
  late final ZSwipeCellTokens swipeCell = ZSwipeCellTokens(_t);
  late final ZPullRefreshTokens pullRefresh = ZPullRefreshTokens(_t);
  late final ZCityPickerTokens cityPicker = ZCityPickerTokens(_t);
  late final ZTravelSearchCardTokens travelSearchCard =
      ZTravelSearchCardTokens(_t);
  late final ZJourneyCardTokens journeyCard = ZJourneyCardTokens(_t);
  late final ZApprovalCardTokens approvalCard = ZApprovalCardTokens(_t);
  late final ZPriceBreakdownTokens priceBreakdown = ZPriceBreakdownTokens(_t);
  late final ZPrivacyConsentTokens privacyConsent = ZPrivacyConsentTokens(_t);
  late final ZTabsTokens tabs = ZTabsTokens(_t);
  late final ZToastTokens toast = ZToastTokens(_t);
  late final ZTagTokens tag = ZTagTokens(_t);
  late final ZFormTokens form = ZFormTokens(_t);
  late final ZFormRowTokens formRow = ZFormRowTokens(_t);
  late final ZNumberKeyboardTokens numberKeyboard = ZNumberKeyboardTokens(_t);
  late final ZPasscodeInputTokens passcodeInput = ZPasscodeInputTokens(_t);
  late final ZPickerTokens picker = ZPickerTokens(_t);
  late final ZBottomSheetTokens bottomSheet = ZBottomSheetTokens(_t);
  late final ZAppBarTokens appBar = ZAppBarTokens(_t);
  late final ZBottomBarTokens bottomBar = ZBottomBarTokens(_t);
  late final ZSearchBarTokens searchBar = ZSearchBarTokens(_t);
  late final ZNoticeBannerTokens noticeBanner = ZNoticeBannerTokens(_t);
  late final ZEmptyStateTokens emptyState = ZEmptyStateTokens(_t);
  late final ZSkeletonTokens skeletonTokens = ZSkeletonTokens(_t);
  late final ZListTileTokens listTile = ZListTileTokens(_t);
  late final ZStepTimelineTokens stepTimeline = ZStepTimelineTokens(_t);
  late final ZCalendarSheetTokens calendarSheet = ZCalendarSheetTokens(_t);
  late final ZDialogTokens dialog = ZDialogTokens(_t);
  late final ZSwitchTokens switchControl = ZSwitchTokens(_t);
  late final ZCheckboxTokens checkbox = ZCheckboxTokens(_t);
  late final ZRadioTokens radio = ZRadioTokens(_t);
  late final ZLoadMoreTokens loadMore = ZLoadMoreTokens(_t);
}

/// 组件层 Token 扩展：只引用语义层 [ZTokens]。用法：`context.zTokens.button.primaryBg`。
extension ZComponentTokensX on ZTokens {
  _ZComponentTokensCache get _cache =>
      _componentTokensCache[this] ??= _ZComponentTokensCache(this);

  ZButtonTokens get button => _cache.button;
  ZFilterChipTokens get filterChip => _cache.filterChip;
  ZStepperTokens get stepper => _cache.stepper;
  ZUploaderTokens get uploader => _cache.uploader;
  ZCascaderTokens get cascader => _cache.cascader;
  ZSliderTokens get slider => _cache.slider;
  ZRateTokens get rate => _cache.rate;
  ZBadgeTokens get badge => _cache.badge;
  ZTabBarTokens get tabBar => _cache.tabBar;
  ZDropdownMenuTokens get dropdownMenu => _cache.dropdownMenu;
  ZCollapseTokens get collapse => _cache.collapse;
  ZSwipeCellTokens get swipeCell => _cache.swipeCell;
  ZPullRefreshTokens get pullRefresh => _cache.pullRefresh;
  ZCityPickerTokens get cityPicker => _cache.cityPicker;
  ZTravelSearchCardTokens get travelSearchCard => _cache.travelSearchCard;
  ZJourneyCardTokens get journeyCard => _cache.journeyCard;
  ZApprovalCardTokens get approvalCard => _cache.approvalCard;
  ZPriceBreakdownTokens get priceBreakdown => _cache.priceBreakdown;
  ZPrivacyConsentTokens get privacyConsent => _cache.privacyConsent;
  ZTabsTokens get tabs => _cache.tabs;
  ZToastTokens get toast => _cache.toast;
  ZTagTokens get tag => _cache.tag;
  ZFormTokens get form => _cache.form;
  ZFormRowTokens get formRow => _cache.formRow;
  ZNumberKeyboardTokens get numberKeyboard => _cache.numberKeyboard;
  ZPasscodeInputTokens get passcodeInput => _cache.passcodeInput;
  ZPickerTokens get picker => _cache.picker;
  ZBottomSheetTokens get bottomSheet => _cache.bottomSheet;
  ZAppBarTokens get appBar => _cache.appBar;
  ZBottomBarTokens get bottomBar => _cache.bottomBar;
  ZSearchBarTokens get searchBar => _cache.searchBar;
  ZNoticeBannerTokens get noticeBanner => _cache.noticeBanner;
  ZEmptyStateTokens get emptyState => _cache.emptyState;
  ZSkeletonTokens get skeletonTokens => _cache.skeletonTokens;
  ZListTileTokens get listTile => _cache.listTile;
  ZStepTimelineTokens get stepTimeline => _cache.stepTimeline;
  ZCalendarSheetTokens get calendarSheet => _cache.calendarSheet;
  ZDialogTokens get dialog => _cache.dialog;
  ZSwitchTokens get switchControl => _cache.switchControl;
  ZCheckboxTokens get checkbox => _cache.checkbox;
  ZRadioTokens get radio => _cache.radio;
  ZLoadMoreTokens get loadMore => _cache.loadMore;
}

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

class ZToastTokens {
  ZToastTokens(this._t);
  final ZTokens _t;

  bool get _isDark => _t.brightness == Brightness.dark;

  late final Color bg = _isDark
      ? Color.lerp(_t.surface, ZTokens.pureLight, 0.14)!.withValues(alpha: 0.92)
      : ZTokens.pureDark.withValues(alpha: 0.78);
  Color get text => ZTokens.pureLight;
  Color get iconColor => text;
  Color? get borderColor => _isDark ? _t.border : null;
  Color get overlayBg => ZTokens.scrim;

  // Geometry (Vant 4 aligned)
  double get radius => ZRadius.md;
  double get textMinWidth => 96;
  double get textPaddingH => ZSpacing.s3;
  double get textPaddingV => ZSpacing.s2;
  double get iconBoxMinSize => 96;
  double get iconBoxPadding => ZSpacing.s4;
  double get iconSize => 36;
  double get loadingSize => 30;
  double get iconGap => ZSpacing.s2;
  double get maxWidthFactor => 0.72;
  double get edgeOffsetFactor => 0.18;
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

class ZBottomSheetTokens {
  ZBottomSheetTokens(this._t);
  final ZTokens _t;

  Color get bg => _t.surface;
  Color get scrim => ZTokens.scrim;
  late final Color handleColor =
      _ensureNonTextContrast(_t.border, [_t.surface], _t);
  Color get titleColor => _t.textPrimary;
  Color get subtitleColor => _t.textSecondary;
  Color get closeIconColor => _t.textSecondary;
  Color get cancelTextColor => _t.textSecondary;
  Color get confirmTextColor => _t.primary;
  Color get actionTextColor => _t.textPrimary;
  Color get actionDangerColor => _t.danger;
  Color get actionSubtitleColor => _t.textTertiary;
  Color get actionDisabledColor => _t.disabledText;
  late final Color actionPressedBg =
      Color.lerp(_t.surface, _t.textPrimary, 0.04)!;
  Color get dividerColor => _t.border;
  Color get cancelGapBg => _t.bgPage;

  // Geometry
  double get radius => ZRadius.lg;
  double get handleWidth => 36;
  double get handleHeight => 4;
  double get handleRadius => ZRadius.pill;
  double get headerMinHeight => 52;
  double get actionMinHeight => 52;
  double get minTouchTarget => 44;
  double get paddingH => ZSpacing.s4;
  double get paddingV => ZSpacing.s3;
  double get cancelGapHeight => ZSpacing.s2;
  double get maxHeightFactor => 0.85;
  double get dismissVelocityThreshold => 700;
  double get dismissProgressThreshold => 0.35;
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

class ZNoticeBannerTokens {
  ZNoticeBannerTokens(this._t);
  final ZTokens _t;

  bool get _isDark => _t.brightness == Brightness.dark;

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

  Color get infoBg => _t.primarySoft;
  late final Color infoFg = _readableOnSurface(_t.primary);
  late final Color warningBg = _t.warningSoft;
  late final Color warningFg = _readableOnSurface(_t.warning);
  Color get dangerBg => _t.dangerSoft;
  late final Color dangerFg = _readableOnSurface(_t.danger);
  late final Color successBg = _t.successSoft;
  late final Color successFg = _readableOnSurface(_t.success);
  late final Color neutralBg = Color.lerp(_t.bgPage, _t.textPrimary, 0.04)!;
  Color get neutralFg => _t.textSecondary;
  late final Color pressedOverlay = _t.textPrimary.withValues(alpha: 0.05);

  double get minHeight => 36;
  double get minTouchTarget => 44;
  double get paddingH => ZSpacing.s4;
  double get paddingV => ZSpacing.s2;
  double get iconSize => 16;
  double get arrowSize => 18;
  double get gap => ZSpacing.s2;
  double get radius => ZRadius.md;
}

class ZEmptyStateTokens {
  ZEmptyStateTokens(this._t);
  final ZTokens _t;

  Color get iconBg => _t.bgPage;
  late final Color iconColor =
      _ensureNonTextContrast(_t.textSecondary, [iconBg], _t);
  Color get primaryIconBg => _t.primarySoft;
  Color get primaryIconColor => _t.primary;
  Color get dangerIconBg => _t.dangerSoft;
  Color get dangerIconColor => _t.danger;
  Color get titleColor => _t.textPrimary;
  Color get descriptionColor => _t.textSecondary;

  double get paddingH => ZSpacing.s6;
  double get paddingV => ZSpacing.s6;
  double get iconContainerSize => 72;
  double get iconSize => 36;
  double get titleGap => ZSpacing.s4;
  double get descriptionGap => ZSpacing.s2;
  double get actionGap => ZSpacing.s4;
  double get maxContentWidth => 280;
}

class ZSkeletonTokens {
  ZSkeletonTokens(this._t);
  final ZTokens _t;

  bool get _isDark => _t.brightness == Brightness.dark;

  Color get baseColor => _t.skeleton;
  late final Color highlightColor = _isDark
      ? Color.lerp(_t.skeleton, ZTokens.pureLight, 0.11)!
      : Color.lerp(_t.skeleton, _t.surface, 0.65)!;
  Color get bg => _t.surface;

  double get lineHeight => 14;
  double get titleHeight => 18;
  double get lineGap => ZSpacing.s2;
  double get sectionGap => ZSpacing.s3;
  double get avatarSize => 44;
  double get radiusSm => ZRadius.sm;
  double get radiusMd => ZRadius.md;
  double get radiusPill => ZRadius.pill;
  Duration get shimmerDuration => const Duration(milliseconds: 1800);
  double get shimmerSweepFraction => 0.70;
  double get shimmerTiltDegrees => 18.0;
}

class ZListTileTokens {
  ZListTileTokens(this._t);
  final ZTokens _t;

  Color get bg => _t.surface;
  late final Color pressedBg = Color.lerp(_t.surface, _t.textPrimary, 0.04)!;
  Color get selectedBg => _t.surface;
  Color get disabledBg => _t.surface;
  Color get titleColor => _t.textPrimary;
  late final Color selectedTitleColor = _ensureNonTextContrast(
    _t.primary,
    [selectedBg],
    _t,
    minRatio: 4.5,
  );
  Color get subtitleColor => _t.textSecondary;
  Color get valueColor => _t.textSecondary;
  Color get disabledText => _t.disabledText;
  Color get iconColor => _t.textSecondary;
  Color get arrowColor => _t.textTertiary;
  Color get dividerColor => _t.border;
  Color get badgeBg => _t.danger;
  late final Color badgeText = ZTokens.contrastOn(_t.danger);
  Color get loadingIndicatorColor => _t.primary;

  double get minHeight => 52;
  double get minHeightLarge => 64;
  double get paddingH => ZSpacing.s4;
  double get paddingV => ZSpacing.s3;
  double get gap => ZSpacing.s3;
  double get subtitleGap => ZSpacing.s1;
  double get iconSize => 20;
  double get arrowSize => 20;
  double get dividerHeight => 0.5;
  double get dividerIndent => ZSpacing.s4;
  double get badgeMinSize => 16;
}

class ZStepTimelineTokens {
  ZStepTimelineTokens(this._t);
  final ZTokens _t;

  Color get completedNodeColor => _t.primary;
  Color get completedLineColor => _t.primary;
  Color get completedIconColor => _t.onPrimary;
  Color get activeNodeColor => _t.primary;
  Color get activeNodeRingColor => _t.primarySoft;
  Color get activeTitleColor => _t.textPrimary;
  late final Color pendingNodeColor =
      _ensureNonTextContrast(_t.border, [_t.surface], _t);
  Color get pendingLineColor => _t.border;
  Color get pendingTitleColor => _t.textTertiary;
  Color get errorNodeColor => _t.danger;
  late final Color errorIconColor = ZTokens.contrastOn(_t.danger);
  Color get errorTitleColor => _t.danger;
  Color get titleColor => _t.textPrimary;
  Color get subtitleColor => _t.textSecondary;
  Color get timeColor => _t.textTertiary;

  double get nodeSize => 18;
  double get activeNodeSize => 22;
  double get dotSize => 10;
  double get lineThickness => 2;
  double get itemSpacing => ZSpacing.s4;
  double get contentGap => ZSpacing.s3;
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

class ZDialogTokens {
  ZDialogTokens(this._t);
  final ZTokens _t;

  Color get bg => _t.surface;
  Color get scrim => ZTokens.scrim;
  Color get titleColor => _t.textPrimary;
  Color get messageColor => _t.textSecondary;
  Color get dividerColor => _t.border;
  Color get cancelTextColor => _t.textSecondary;
  Color get confirmTextColor => _t.primary;
  Color get dangerTextColor => _t.danger;
  late final Color pressedBg = Color.lerp(_t.surface, _t.textPrimary, 0.05)!;
  Color get iconBg => _t.primarySoft;
  Color get iconColor => _t.primary;
  Color get dangerIconBg => _t.dangerSoft;
  Color get dangerIconColor => _t.danger;

  double get radius => ZRadius.lg;
  double get maxWidth => 320;
  double get paddingH => ZSpacing.s4;
  double get paddingV => ZSpacing.s6;
  double get buttonMinHeight => 48;
  double get dividerWidth => 1;
  double get iconContainerSize => 44;
  double get iconSize => 24;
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

class ZLoadMoreTokens {
  ZLoadMoreTokens(this._t);
  final ZTokens _t;

  Color get textColor => _t.textTertiary;
  Color get actionTextColor => _t.primary;
  Color get errorTextColor => _t.danger;
  Color get dividerColor => _t.border;
  Color get indicatorColor => _t.primary;
  late final Color pressedBg = Color.lerp(_t.bgPage, _t.textPrimary, 0.04)!;

  double get minHeight => 48;
  double get paddingH => ZSpacing.s4;
  double get paddingV => ZSpacing.s3;
  double get gap => ZSpacing.s2;
  double get indicatorSize => 16;
  double get dividerWidth => 48;
  double get dividerHeight => 1;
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

class ZCollapseTokens {
  const ZCollapseTokens(this._t);
  final ZTokens _t;

  Color get bg => _t.surface;
  Color get dividerColor => _t.border;
  Color get titleColor => _t.textPrimary;
  Color get valueColor => _t.textSecondary;
  Color get contentTextColor => _t.textSecondary;
  Color get disabledColor => _t.disabledText;
  Color get arrowColor => _t.textTertiary;

  double get headerMinHeight => 48;
  double get radius => ZRadius.lg;
}

class ZSwipeCellTokens {
  ZSwipeCellTokens(this._t);
  final ZTokens _t;

  Color get neutralBg => _t.textSecondary;
  Color get neutralText => _t.surface;
  Color get primaryBg => _t.primary;
  Color get primaryText => _t.onPrimary;
  Color get warningBg => _t.warning;
  late final Color warningText = ZTokens.contrastOn(_t.warning);
  Color get dangerBg => _t.danger;
  late final Color dangerText = ZTokens.contrastOn(_t.danger);

  double get actionMinWidth => 68;
  double get minHeight => 48;
}

class ZPullRefreshTokens {
  const ZPullRefreshTokens(this._t);
  final ZTokens _t;

  Color get indicatorColor => _t.primary;
  Color get textColor => _t.textSecondary;
  Color get successColor => _t.success;
  Color get errorColor => _t.danger;
  Color get bg => _t.bgPage;

  double get headerHeight => 56;
}

class ZCityPickerTokens {
  const ZCityPickerTokens(this._t);
  final ZTokens _t;

  Color get bg => _t.surface;
  Color get sectionHeaderBg => _t.bgPage;
  Color get sectionHeaderColor => _t.textSecondary;
  Color get chipBg => _t.bgPage;
  Color get chipActiveBg => _t.primarySoft;
  Color get chipTextColor => _t.textPrimary;
  Color get chipActiveTextColor => _t.primary;
  Color get indexColor => _t.textTertiary;
  Color get indexActiveColor => _t.primary;

  double get minTouchTarget => 44;
  double get listHeight => 420;
}

class ZTravelSearchCardTokens {
  const ZTravelSearchCardTokens(this._t);
  final ZTokens _t;

  Color get cardBg => _t.surface;
  Color get toggleBg => _t.bgPage;
  Color get toggleActiveBg => _t.surface;
  Color get toggleActiveText => _t.primary;
  Color get toggleInactiveText => _t.textSecondary;
  Color get noticeBg => _t.warningSoft;
  Color get noticeText => _t.warning;
  Color get endpointText => _t.textPrimary;
  Color get swapIconColor => _t.primary;
  Color get swapBg => _t.primarySoft;
  Color get dividerColor => _t.border;

  double get radius => ZRadius.lg;
  double get minTouchTarget => 44;
}

class ZJourneyCardTokens {
  const ZJourneyCardTokens(this._t);
  final ZTokens _t;

  Color get cardBg => _t.surface;
  Color get borderColor => _t.border;
  Color get timeColor => _t.textPrimary;
  Color get stationColor => _t.textSecondary;
  Color get lineColor => _t.border;
  Color get durationColor => _t.textTertiary;
  Color get priceColor => _t.price;

  double get radius => ZRadius.lg;
}

class ZApprovalCardTokens {
  const ZApprovalCardTokens(this._t);
  final ZTokens _t;

  Color get cardBg => _t.surface;
  Color get borderColor => _t.border;
  Color get titleColor => _t.textPrimary;
  Color get metaLabelColor => _t.textTertiary;
  Color get metaValueColor => _t.textPrimary;
  Color get warningBg => _t.warningSoft;
  Color get warningText => _t.warning;
  Color get corporateColor => _t.textPrimary;
  Color get personalColor => _t.price;

  double get radius => ZRadius.lg;
}

class ZPriceBreakdownTokens {
  const ZPriceBreakdownTokens(this._t);
  final ZTokens _t;

  Color get bg => _t.surface;
  Color get groupTitleColor => _t.textSecondary;
  Color get labelColor => _t.textPrimary;
  Color get subtitleColor => _t.textTertiary;
  Color get amountColor => _t.textPrimary;
  Color get highlightColor => _t.price;
  Color get totalColor => _t.price;
  Color get dividerColor => _t.border;
}

class ZPrivacyConsentTokens {
  const ZPrivacyConsentTokens(this._t);
  final ZTokens _t;

  Color get dialogBg => _t.surface;
  Color get titleColor => _t.textPrimary;
  Color get bodyColor => _t.textSecondary;
  Color get linkColor => _t.primary;
  Color get itemBg => _t.bgPage;
  Color get iconColor => _t.primary;

  double get radius => ZRadius.lg;
  double get maxWidth => 320;
}
