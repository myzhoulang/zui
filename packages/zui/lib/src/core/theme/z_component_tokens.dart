import 'package:flutter/material.dart';

import 'z_tokens.dart';

part 'component_tokens/basic_tokens.dart';
part 'component_tokens/form_tokens.dart';
part 'component_tokens/navigation_tokens.dart';
part 'component_tokens/display_tokens.dart';
part 'component_tokens/feedback_tokens.dart';
part 'component_tokens/feature_tokens.dart';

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
