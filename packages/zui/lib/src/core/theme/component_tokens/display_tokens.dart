part of '../z_component_tokens.dart';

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
