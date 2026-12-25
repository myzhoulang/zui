import 'package:flutter/material.dart';

/// 语义层 Token（Semantic）：全 App 共用；不绑定具体业务品牌。
/// 外部只需传入一个主题色，通过 [ZTokens.fromPrimary] 动态派生整套语义色，
/// 也可按需覆写任意字段；组件层只依赖语义层，无需随新主题改动。
@immutable
class ZTokens extends ThemeExtension<ZTokens> {
  const ZTokens({
    required this.primary,
    required this.primaryHover,
    required this.primarySoft,
    required this.danger,
    required this.dangerSoft,
    required this.warning,
    required this.success,
    required this.price,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textPlaceholder,
    required this.bgPage,
    required this.surface,
    required this.border,
    required this.headerGradientStart,
    required this.headerGradientMid,
    required this.headerGradientEnd,
    this.brightness = Brightness.light,
    this.onPrimaryOverride,
    Color? primaryBadgeSoft,
    Color? warningSoft,
    Color? successSoft,
    Color? disabledBg,
  })  : _primaryBadgeSoft = primaryBadgeSoft,
        _warningSoft = warningSoft,
        _successSoft = successSoft,
        _disabledBg = disabledBg;

  /// 根据单个主色动态派生整套语义 Token，并严格锁定 [primary] 原值不变
  /// （避免 `ColorScheme.fromSeed` 的 HCT 算法篡改品牌主色）。
  factory ZTokens.fromPrimary(
    Color primary, {
    Brightness brightness = Brightness.light,
    Color? primaryHover,
    Color? primarySoft,
    Color? danger,
    Color? dangerSoft,
    Color? warning,
    Color? success,
    Color? price,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? textPlaceholder,
    Color? bgPage,
    Color? surface,
    Color? border,
    Color? headerGradientStart,
    Color? headerGradientMid,
    Color? headerGradientEnd,
    Color? onPrimaryOverride,
    Color? primaryBadgeSoft,
    Color? warningSoft,
    Color? successSoft,
    Color? disabledBg,
  }) {
    final isDark = brightness == Brightness.dark;
    final resolvedSurface =
        surface ?? (isDark ? const Color(0xFF1A1D24) : const Color(0xFFFFFFFF));
    final resolvedBgPage =
        bgPage ?? (isDark ? const Color(0xFF101216) : const Color(0xFFF5F6F8));
    final resolvedBorder =
        border ?? (isDark ? const Color(0xFF2C313A) : const Color(0xFFEAECF0));
    final resolvedTextPrimary = textPrimary ??
        (isDark ? const Color(0xFFF2F4F7) : const Color(0xFF1F2329));
    final resolvedTextSecondary = textSecondary ??
        (isDark ? const Color(0xFFA0A8B4) : const Color(0xFF646A73));
    final resolvedTextTertiary = textTertiary ??
        (isDark ? const Color(0xFF6B7280) : const Color(0xFF8F959E));
    final resolvedTextPlaceholder = textPlaceholder ??
        (isDark ? const Color(0xFF4E5563) : const Color(0xFFBBBFC4));

    final hsl = HSLColor.fromColor(primary);
    final resolvedPrimaryHover = primaryHover ??
        hsl
            .withLightness(
              (isDark ? hsl.lightness + 0.08 : hsl.lightness - 0.10)
                  .clamp(0.0, 1.0),
            )
            .toColor();
    final resolvedPrimarySoft = primarySoft ??
        Color.lerp(resolvedSurface, primary, isDark ? 0.22 : 0.10)!;
    final resolvedOnPrimary = onPrimaryOverride ?? contrastOn(primary);

    final resolvedDanger =
        danger ?? (isDark ? const Color(0xFFFF5A52) : const Color(0xFFEB3B3B));
    final resolvedDangerSoft = dangerSoft ??
        Color.lerp(resolvedSurface, resolvedDanger, isDark ? 0.22 : 0.10)!;
    final resolvedWarning =
        warning ?? (isDark ? const Color(0xFFFFA940) : const Color(0xFFFF8F1F));
    final resolvedSuccess =
        success ?? (isDark ? const Color(0xFF34D369) : const Color(0xFF22C655));
    final resolvedPrice = price ?? const Color(0xFFFF5533);

    final resolvedHeaderGradientStart =
        headerGradientStart ?? resolvedPrimaryHover;
    final resolvedHeaderGradientMid = headerGradientMid ?? primary;
    final resolvedHeaderGradientEnd = headerGradientEnd ??
        Color.lerp(
          primary,
          isDark ? resolvedSurface : const Color(0xFFFFFFFF),
          0.45,
        )!;

    final resolvedPrimaryBadgeSoft =
        primaryBadgeSoft ?? Color.lerp(resolvedSurface, primary, 0.28)!;
    final resolvedWarningSoft =
        warningSoft ?? Color.lerp(resolvedSurface, resolvedWarning, 0.10)!;
    final resolvedSuccessSoft =
        successSoft ?? Color.lerp(resolvedSurface, resolvedSuccess, 0.10)!;
    final resolvedDisabledBg =
        disabledBg ?? Color.lerp(resolvedBgPage, resolvedTextPrimary, 0.04)!;

    return ZTokens(
      primary: primary,
      primaryHover: resolvedPrimaryHover,
      primarySoft: resolvedPrimarySoft,
      danger: resolvedDanger,
      dangerSoft: resolvedDangerSoft,
      warning: resolvedWarning,
      success: resolvedSuccess,
      price: resolvedPrice,
      textPrimary: resolvedTextPrimary,
      textSecondary: resolvedTextSecondary,
      textTertiary: resolvedTextTertiary,
      textPlaceholder: resolvedTextPlaceholder,
      bgPage: resolvedBgPage,
      surface: resolvedSurface,
      border: resolvedBorder,
      headerGradientStart: resolvedHeaderGradientStart,
      headerGradientMid: resolvedHeaderGradientMid,
      headerGradientEnd: resolvedHeaderGradientEnd,
      brightness: brightness,
      onPrimaryOverride: resolvedOnPrimary,
      primaryBadgeSoft: resolvedPrimaryBadgeSoft,
      warningSoft: resolvedWarningSoft,
      successSoft: resolvedSuccessSoft,
      disabledBg: resolvedDisabledBg,
    );
  }

  /// 默认中性主题主色（仅用于未挂载 ThemeExtension 时的安全兜底）。
  static const Color defaultPrimary = Color(0xFF1677FF);

  /// 根据背景色相对亮度返回高对比度前景色（纯白或深炭色）。
  /// 阈值设为 0.45，保证常见饱和品牌色（如绿/橙）使用纯白前景，极亮黄/浅色自动切换深色前景。
  static Color contrastOn(Color background) =>
      background.computeLuminance() > 0.45
          ? const Color(0xFF1F2329)
          : const Color(0xFFFFFFFF);

  /// 未挂载 [ZTokens] 时的默认回退主题。
  static final ZTokens fallback = ZTokens.fromPrimary(defaultPrimary);

  final Color primary;
  final Color primaryHover; // 按压 / 悬停态
  final Color primarySoft; // 浅底 / 标签背景
  final Color danger; // 危险 / 错误
  final Color dangerSoft;
  final Color warning; // 提醒 / 预警
  final Color success; // 成功 / 通过
  final Color price; // 价格强调色
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color textPlaceholder;
  final Color bgPage;
  final Color surface; // 卡片 / 弹窗底
  final Color border;

  // 头部渐变三色标（0% / 38% / 77%）
  final Color headerGradientStart;
  final Color headerGradientMid;
  final Color headerGradientEnd;

  /// 明暗模式标记。
  final Brightness brightness;

  /// 可选主色前景色覆写，用于在浅色主色或暗黑模式下提供高对比度前景。
  final Color? onPrimaryOverride;

  final Color? _primaryBadgeSoft;
  final Color? _warningSoft;
  final Color? _successSoft;
  final Color? _disabledBg;

  static final Expando<_ZTokensDerivedCache> _derivedCache =
      Expando<_ZTokensDerivedCache>('ZTokens._derivedCache');

  _ZTokensDerivedCache get _cache =>
      _derivedCache[this] ??= _ZTokensDerivedCache(this);

  // --- 派生色：由 fromPrimary 预计算，直接 const 构造时按原公式回退并缓存 ---
  /// 选中态角标底：primary 28% 混表面色。
  Color get primaryBadgeSoft => _primaryBadgeSoft ?? _cache.primaryBadgeSoft;

  /// 警示条浅底：warning 10% 混表面色。
  Color get warningSoft => _warningSoft ?? _cache.warningSoft;

  /// 成功浅底：success 10% 混表面色。
  Color get successSoft => _successSoft ?? _cache.successSoft;

  /// 主色上的文字/图标色。
  Color get onPrimary => onPrimaryOverride ?? surface;

  /// 禁用态背景：与页面底色和卡片底色均保持柔和区分。
  Color get disabledBg => _disabledBg ?? _cache.disabledBg;
  Color get disabledText => textPlaceholder;
  Color get skeleton => border;

  /// 纯白与纯黑混色锚点（供组件层派生悬停/按压与幽灵态，避免组件层出现硬编码色值）。
  static const Color pureLight = Color(0xFFFFFFFF);
  static const Color pureDark = Color(0xFF000000);

  /// 弹窗遮罩（black 45%）。
  static const Color scrim = Color(0x73000000);

  LinearGradient get headerGradient => _cache.headerGradient;

  /// 手工构造 ColorScheme（不用 fromSeed，避免主题色变形），
  /// 并挂载 [ZTokens]。
  ThemeData toMaterialTheme({Brightness? brightness}) {
    final effectiveBrightness = brightness ?? this.brightness;
    final scheme = ColorScheme(
      brightness: effectiveBrightness,
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer: primarySoft,
      onPrimaryContainer: textPrimary,
      secondary: primary,
      onSecondary: onPrimary,
      error: danger,
      onError: contrastOn(danger),
      errorContainer: dangerSoft,
      onErrorContainer: danger,
      surface: surface,
      onSurface: textPrimary,
      onSurfaceVariant: textSecondary,
      outline: border,
      outlineVariant: border,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: effectiveBrightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: bgPage,
      extensions: <ThemeExtension<dynamic>>[this],
    );
  }

  @override
  ZTokens copyWith({
    Color? primary,
    Color? primaryHover,
    Color? primarySoft,
    Color? danger,
    Color? dangerSoft,
    Color? warning,
    Color? success,
    Color? price,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? textPlaceholder,
    Color? bgPage,
    Color? surface,
    Color? border,
    Color? headerGradientStart,
    Color? headerGradientMid,
    Color? headerGradientEnd,
    Brightness? brightness,
    Color? onPrimaryOverride,
    Color? primaryBadgeSoft,
    Color? warningSoft,
    Color? successSoft,
    Color? disabledBg,
  }) {
    final nextPrimary = primary ?? this.primary;
    final nextWarning = warning ?? this.warning;
    final nextSuccess = success ?? this.success;
    final nextTextPrimary = textPrimary ?? this.textPrimary;
    final nextBgPage = bgPage ?? this.bgPage;
    final nextSurface = surface ?? this.surface;

    final primaryBadgeChanged =
        nextSurface != this.surface || nextPrimary != this.primary;
    final warningSoftChanged =
        nextSurface != this.surface || nextWarning != this.warning;
    final successSoftChanged =
        nextSurface != this.surface || nextSuccess != this.success;
    final disabledBgChanged =
        nextBgPage != this.bgPage || nextTextPrimary != this.textPrimary;

    return ZTokens(
      primary: nextPrimary,
      primaryHover: primaryHover ?? this.primaryHover,
      primarySoft: primarySoft ?? this.primarySoft,
      danger: danger ?? this.danger,
      dangerSoft: dangerSoft ?? this.dangerSoft,
      warning: nextWarning,
      success: nextSuccess,
      price: price ?? this.price,
      textPrimary: nextTextPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      textPlaceholder: textPlaceholder ?? this.textPlaceholder,
      bgPage: nextBgPage,
      surface: nextSurface,
      border: border ?? this.border,
      headerGradientStart: headerGradientStart ?? this.headerGradientStart,
      headerGradientMid: headerGradientMid ?? this.headerGradientMid,
      headerGradientEnd: headerGradientEnd ?? this.headerGradientEnd,
      brightness: brightness ?? this.brightness,
      onPrimaryOverride: onPrimaryOverride ?? this.onPrimaryOverride,
      primaryBadgeSoft: primaryBadgeSoft ??
          (primaryBadgeChanged
              ? Color.lerp(nextSurface, nextPrimary, 0.28)!
              : _primaryBadgeSoft),
      warningSoft: warningSoft ??
          (warningSoftChanged
              ? Color.lerp(nextSurface, nextWarning, 0.10)!
              : _warningSoft),
      successSoft: successSoft ??
          (successSoftChanged
              ? Color.lerp(nextSurface, nextSuccess, 0.10)!
              : _successSoft),
      disabledBg: disabledBg ??
          (disabledBgChanged
              ? Color.lerp(nextBgPage, nextTextPrimary, 0.04)!
              : _disabledBg),
    );
  }

  @override
  ZTokens lerp(ThemeExtension<ZTokens>? other, double t) {
    if (other is! ZTokens) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return ZTokens(
      primary: c(primary, other.primary),
      primaryHover: c(primaryHover, other.primaryHover),
      primarySoft: c(primarySoft, other.primarySoft),
      danger: c(danger, other.danger),
      dangerSoft: c(dangerSoft, other.dangerSoft),
      warning: c(warning, other.warning),
      success: c(success, other.success),
      price: c(price, other.price),
      textPrimary: c(textPrimary, other.textPrimary),
      textSecondary: c(textSecondary, other.textSecondary),
      textTertiary: c(textTertiary, other.textTertiary),
      textPlaceholder: c(textPlaceholder, other.textPlaceholder),
      bgPage: c(bgPage, other.bgPage),
      surface: c(surface, other.surface),
      border: c(border, other.border),
      headerGradientStart: c(headerGradientStart, other.headerGradientStart),
      headerGradientMid: c(headerGradientMid, other.headerGradientMid),
      headerGradientEnd: c(headerGradientEnd, other.headerGradientEnd),
      brightness: t < 0.5 ? brightness : other.brightness,
      onPrimaryOverride: Color.lerp(onPrimary, other.onPrimary, t),
      primaryBadgeSoft: c(primaryBadgeSoft, other.primaryBadgeSoft),
      warningSoft: c(warningSoft, other.warningSoft),
      successSoft: c(successSoft, other.successSoft),
      disabledBg: c(disabledBg, other.disabledBg),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ZTokens &&
        other.primary == primary &&
        other.primaryHover == primaryHover &&
        other.primarySoft == primarySoft &&
        other.danger == danger &&
        other.dangerSoft == dangerSoft &&
        other.warning == warning &&
        other.success == success &&
        other.price == price &&
        other.textPrimary == textPrimary &&
        other.textSecondary == textSecondary &&
        other.textTertiary == textTertiary &&
        other.textPlaceholder == textPlaceholder &&
        other.bgPage == bgPage &&
        other.surface == surface &&
        other.border == border &&
        other.headerGradientStart == headerGradientStart &&
        other.headerGradientMid == headerGradientMid &&
        other.headerGradientEnd == headerGradientEnd &&
        other.brightness == brightness &&
        other.onPrimaryOverride == onPrimaryOverride &&
        other.primaryBadgeSoft == primaryBadgeSoft &&
        other.warningSoft == warningSoft &&
        other.successSoft == successSoft &&
        other.disabledBg == disabledBg;
  }

  @override
  int get hashCode => Object.hashAll([
        primary,
        primaryHover,
        primarySoft,
        danger,
        dangerSoft,
        warning,
        success,
        price,
        textPrimary,
        textSecondary,
        textTertiary,
        textPlaceholder,
        bgPage,
        surface,
        border,
        headerGradientStart,
        headerGradientMid,
        headerGradientEnd,
        brightness,
        onPrimaryOverride,
        primaryBadgeSoft,
        warningSoft,
        successSoft,
        disabledBg,
      ]);
}

class _ZTokensDerivedCache {
  _ZTokensDerivedCache(this._t);

  final ZTokens _t;

  late final Color primaryBadgeSoft = Color.lerp(_t.surface, _t.primary, 0.28)!;
  late final Color warningSoft = Color.lerp(_t.surface, _t.warning, 0.10)!;
  late final Color successSoft = Color.lerp(_t.surface, _t.success, 0.10)!;
  late final Color disabledBg = Color.lerp(_t.bgPage, _t.textPrimary, 0.04)!;
  late final LinearGradient headerGradient = LinearGradient(
    colors: [
      _t.headerGradientStart,
      _t.headerGradientMid,
      _t.headerGradientEnd,
    ],
    stops: const [0, 0.38, 0.77],
  );
}

extension ZTokensX on BuildContext {
  /// 读取当前上下文的 [ZTokens]；若未挂载则回退到 [ZTokens.fallback]。
  ZTokens get zTokens =>
      Theme.of(this).extension<ZTokens>() ?? ZTokens.fallback;
}

// ---------------------------------------------------------------------------
// 通用层：间距 / 圆角 / 字号 / 动效（所有主题共用）
// ---------------------------------------------------------------------------
abstract final class ZSpacing {
  static const double s1 = 4;
  static const double s2 = 8;
  static const double s3 = 12;
  static const double s4 = 16; // 页面边距 / 卡片内边距
  static const double s6 = 24;
}

abstract final class ZRadius {
  static const double sm = 4; // 标签 / 角标
  static const double md = 8; // 输入框 / Banner
  static const double lg = 12; // 业务卡片 / 弹窗
  static const double pill = 999; // 主按钮 / 滑块
}

/// 字号 6 档。金额/时间数字加 `FontFeature.tabularFigures()`
abstract final class ZTextStyles {
  /// 显式收敛行高与基线行为，减少鸿蒙 HarmonyOS Sans / iOS 苹方 / Android 思源黑体的渲染差异
  static const TextHeightBehavior defaultTextHeightBehavior =
      TextHeightBehavior(
    applyHeightToFirstAscent: true,
    applyHeightToLastDescent: true,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle display = TextStyle(
    fontSize: 24,
    height: 32 / 24,
    fontWeight: FontWeight.w600,
  );
  static const TextStyle pageTitle = TextStyle(
    fontSize: 18,
    height: 26 / 18,
    fontWeight: FontWeight.w600,
  );
  static const TextStyle section = TextStyle(
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w600,
  );
  static const TextStyle body = TextStyle(
    fontSize: 14,
    height: 22 / 14,
  );
  static const TextStyle caption = TextStyle(
    fontSize: 12,
    height: 18 / 12,
  );
  static const TextStyle tag = TextStyle(
    fontSize: 10,
    height: 14 / 10,
    fontWeight: FontWeight.w500,
  );
}

/// 动效时长与减弱动效策略
abstract final class ZMotion {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 350);

  /// 返回当前上下文是否启用了系统减弱动效设置。
  static bool isReduced(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  /// 根据系统减弱动效设置解析动效时长；启用减弱动效时返回 [Duration.zero]。
  static Duration resolve(BuildContext context, Duration duration) =>
      isReduced(context) ? Duration.zero : duration;
}
