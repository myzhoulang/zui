import 'package:flutter/material.dart';

import '../../../l10n/generated/z_localizations.dart';

/// 语言控制器（纯 Flutter `ValueNotifier`，无第三方状态库依赖）。
/// 支持语言：zh_CN + en_US。通过可选的 [onPersist] 回调接入上层持久化存储。
class ZLocaleController extends ValueNotifier<Locale> {
  ZLocaleController({
    Locale initialLocale = zhCN,
    this.onPersist,
  }) : super(initialLocale);

  factory ZLocaleController.fromLanguageCode(
    String? code, {
    Future<void> Function(Locale locale)? onPersist,
  }) {
    final locale = code == 'en' ? enUS : zhCN;
    return ZLocaleController(initialLocale: locale, onPersist: onPersist);
  }

  static const Locale zhCN = Locale('zh', 'CN');
  static const Locale enUS = Locale('en', 'US');
  static const List<Locale> supported = <Locale>[zhCN, enUS];

  final Future<void> Function(Locale locale)? onPersist;

  Future<void> setLocale(Locale locale) async {
    value = locale;
    await onPersist?.call(locale);
  }

  Future<void> toggle() => setLocale(
        value.languageCode == 'zh' ? enUS : zhCN,
      );
}

extension ZLocalizationsX on BuildContext {
  /// 读取当前上下文的 [ZLocalizations]；未挂载 delegate 时安全回退到中文。
  ZLocalizations get zL10n =>
      ZLocalizations.of(this) ?? lookupZLocalizations(ZLocaleController.zhCN);
}
