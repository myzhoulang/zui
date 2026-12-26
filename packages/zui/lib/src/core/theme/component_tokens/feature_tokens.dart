part of '../z_component_tokens.dart';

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
