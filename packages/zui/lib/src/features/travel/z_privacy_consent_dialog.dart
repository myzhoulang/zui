import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../components/basic/z_base_button.dart';
import '../../core/l10n/z_locale_controller.dart';
import '../../core/theme/theme.dart';

/// 可点击协议链接定义。
class ZConsentLink {
  const ZConsentLink({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;
}

/// 系统权限预告知项（纯 UI 展示，真实系统授权通过宿主回调请求）。
class ZPermissionItem {
  const ZPermissionItem({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;
}

/// 合规冷启动隐私协议与权限预告知弹窗（纯 UI，系统运行时权限请求交由宿主回调）。
/// 对齐 Figma `隐私协议弹窗`（311px 宽度圆角弹窗 + 双操作按钮）。
class ZPrivacyConsentDialog extends StatefulWidget {
  const ZPrivacyConsentDialog({
    super.key,
    this.title,
    required this.message,
    this.links = const [],
    this.permissions = const [],
    this.agreeText,
    this.disagreeText,
    this.onRequestPermissions,
    this.onAgree,
    this.onDisagree,
  });

  final String? title;
  final String message;
  final List<ZConsentLink> links;
  final List<ZPermissionItem> permissions;
  final String? agreeText;
  final String? disagreeText;
  final Future<bool> Function()? onRequestPermissions;
  final VoidCallback? onAgree;
  final VoidCallback? onDisagree;

  static const Key agreeButtonKey = ValueKey<String>('z_privacy_agree');
  static const Key disagreeButtonKey = ValueKey<String>('z_privacy_disagree');

  static Future<bool?> show({
    required BuildContext context,
    String? title,
    required String message,
    List<ZConsentLink> links = const [],
    List<ZPermissionItem> permissions = const [],
    String? agreeText,
    String? disagreeText,
    Future<bool> Function()? onRequestPermissions,
    bool barrierDismissible = false,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierColor: ZTokens.scrim,
      builder: (dialogContext) => ZPrivacyConsentDialog(
        title: title,
        message: message,
        links: links,
        permissions: permissions,
        agreeText: agreeText,
        disagreeText: disagreeText,
        onRequestPermissions: onRequestPermissions,
        onAgree: () => Navigator.of(dialogContext).pop(true),
        onDisagree: () => Navigator.of(dialogContext).pop(false),
      ),
    );
  }

  @override
  State<ZPrivacyConsentDialog> createState() => _ZPrivacyConsentDialogState();
}

class _ZPrivacyConsentDialogState extends State<ZPrivacyConsentDialog> {
  late final List<TapGestureRecognizer> _recognizers;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _recognizers = [
      for (final link in widget.links)
        TapGestureRecognizer()..onTap = link.onTap,
    ];
  }

  @override
  void dispose() {
    for (final r in _recognizers) {
      r.dispose();
    }
    super.dispose();
  }

  Future<void> _handleAgree() async {
    if (_submitting) return;
    if (widget.onRequestPermissions != null) {
      setState(() => _submitting = true);
      try {
        await widget.onRequestPermissions!();
      } finally {
        if (mounted) setState(() => _submitting = false);
      }
    }
    widget.onAgree?.call();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.privacyConsent;
    final l10n = context.zL10n;

    return Dialog(
      backgroundColor: t.dialogBg,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: ZSpacing.s6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(t.radius),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: t.maxWidth,
          maxHeight: MediaQuery.sizeOf(context).height * 0.78,
        ),
        child: Padding(
          padding: const EdgeInsets.all(ZSpacing.s4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.title ?? l10n.privacyTitle,
                textAlign: TextAlign.center,
                textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                style: ZTextStyles.pageTitle.copyWith(color: t.titleColor),
              ),
              const SizedBox(height: ZSpacing.s3),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text.rich(
                        TextSpan(
                          text: widget.message,
                          style: ZTextStyles.body.copyWith(color: t.bodyColor),
                          children: [
                            for (var i = 0; i < widget.links.length; i++) ...[
                              const TextSpan(text: ' '),
                              TextSpan(
                                text: widget.links[i].label,
                                recognizer: _recognizers[i],
                                style: ZTextStyles.body.copyWith(
                                  color: t.linkColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (widget.permissions.isNotEmpty) ...[
                        const SizedBox(height: ZSpacing.s3),
                        for (final p in widget.permissions) ...[
                          Container(
                            margin: const EdgeInsets.only(bottom: ZSpacing.s2),
                            padding: const EdgeInsets.all(ZSpacing.s3),
                            decoration: BoxDecoration(
                              color: t.itemBg,
                              borderRadius: BorderRadius.circular(ZRadius.md),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(p.icon, size: 18, color: t.iconColor),
                                const SizedBox(width: ZSpacing.s2),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        p.title,
                                        textHeightBehavior: ZTextStyles
                                            .defaultTextHeightBehavior,
                                        style: ZTextStyles.body.copyWith(
                                          color: t.titleColor,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      Text(
                                        p.description,
                                        textHeightBehavior: ZTextStyles
                                            .defaultTextHeightBehavior,
                                        style: ZTextStyles.caption.copyWith(
                                          color: t.bodyColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: ZSpacing.s4),
              Row(
                children: [
                  Expanded(
                    child: ZBaseButton(
                      key: ZPrivacyConsentDialog.disagreeButtonKey,
                      label: widget.disagreeText ?? l10n.privacyDisagree,
                      type: ZBaseButtonType.secondary,
                      size: ZBaseButtonSize.lg,
                      disabled: _submitting,
                      onPressed: widget.onDisagree,
                    ),
                  ),
                  const SizedBox(width: ZSpacing.s2),
                  Expanded(
                    child: ZBaseButton(
                      key: ZPrivacyConsentDialog.agreeButtonKey,
                      label: widget.agreeText ?? l10n.privacyAgree,
                      type: ZBaseButtonType.primary,
                      size: ZBaseButtonSize.lg,
                      loading: _submitting,
                      onPressed: _handleAgree,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
