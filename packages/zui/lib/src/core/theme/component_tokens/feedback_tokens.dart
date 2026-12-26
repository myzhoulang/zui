part of '../z_component_tokens.dart';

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
