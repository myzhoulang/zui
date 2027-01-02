import 'package:flutter/material.dart';

import 'z_tokens.dart';

/// 动态主题控制器（纯 Flutter `ValueNotifier`，不绑定具体业务品牌）。
/// 根据传入的主题色自动派生整套 [ZTokens]，也支持直接注入自定义 [ZTokens]。
/// 通过可选的 [onPersist] 回调接入上层持久化存储（如 `SharedPreferences`）。
class ZThemeController extends ValueNotifier<ZTokens> {
  ZThemeController({
    Color primaryColor = ZTokens.defaultPrimary,
    Brightness brightness = Brightness.light,
    this.onPersist,
  }) : super(ZTokens.fromPrimary(primaryColor, brightness: brightness));

  ZThemeController.fromTokens(
    super.initialTokens, {
    this.onPersist,
  });

  final Future<void> Function(ZTokens tokens)? onPersist;

  ZTokens? _cachedTokens;
  ThemeData? _cachedTheme;

  ZTokens get tokens => value;
  Color get primaryColor => value.primary;
  Brightness get brightness => value.brightness;

  ThemeData toMaterialTheme() {
    final current = value;
    final cached = _cachedTheme;
    if (cached != null && _cachedTokens == current) {
      return cached;
    }
    final theme = current.toMaterialTheme();
    _cachedTokens = current;
    _cachedTheme = theme;
    return theme;
  }

  Future<void> setPrimaryColor(
    Color color, {
    Brightness? brightness,
  }) =>
      setTokens(
        ZTokens.fromPrimary(
          color,
          brightness: brightness ?? value.brightness,
        ),
      );

  Future<void> setBrightness(Brightness brightness) =>
      setPrimaryColor(value.primary, brightness: brightness);

  Future<void> toggleBrightness() => setBrightness(
        value.brightness == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
      );

  Future<void> setTokens(ZTokens tokens) async {
    value = tokens;
    await onPersist?.call(tokens);
  }
}
