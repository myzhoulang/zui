import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

/// 轻提示：SnackBar 形态，统一时长与样式。
void showZToast(
  BuildContext context,
  String message, {
  Duration duration = const Duration(seconds: 2),
}) {
  final t = context.zTokens.toast;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          message,
          textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
          style: ZTextStyles.body.copyWith(color: t.text),
        ),
        backgroundColor: t.bg,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(t.radius),
        ),
        duration: duration,
      ),
    );
}

/// 轻提示静态门面，便于通过 `ZToast.show(context, message)` 调用。
abstract final class ZToast {
  static void show(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 2),
  }) =>
      showZToast(context, message, duration: duration);
}
