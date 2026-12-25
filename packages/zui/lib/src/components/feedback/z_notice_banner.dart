import 'package:flutter/material.dart';

import '../../core/l10n/z_locale_controller.dart';
import '../../core/theme/theme.dart';
import '../../internal/z_pressable.dart';

/// 通知横幅语义色调。
enum ZNoticeBannerTone { warning, info, danger, success, neutral }

/// 通知横幅文案展示模式。
enum ZNoticeBannerMode { wrapped, singleLine, marquee }

/// 跨端通用通知横幅（1A 轻盈密度 + 2B 三端统一按压反馈）。
/// 默认 [ZNoticeBannerMode.wrapped] 自适应换行避免溢出，支持单行截断与跑马灯模式；
/// 可选左侧图标、右侧操作文案、箭头与关闭按钮（均保证 ≥ 44×44 触控热区）。
/// 仅引用组件层 tokens（`context.zTokens.noticeBanner`）。
class ZNoticeBanner extends StatefulWidget {
  const ZNoticeBanner({
    super.key,
    required this.text,
    this.tone = ZNoticeBannerTone.warning,
    this.mode = ZNoticeBannerMode.wrapped,
    this.icon,
    this.showIcon = true,
    this.closable = false,
    this.isLink = false,
    this.rounded = false,
    this.actionText,
    this.onActionTap,
    this.onTap,
    this.onClose,
    this.closeSemanticLabel,
  });

  final String text;
  final ZNoticeBannerTone tone;
  final ZNoticeBannerMode mode;
  final Widget? icon;
  final bool showIcon;
  final bool closable;
  final bool isLink;
  final bool rounded;
  final String? actionText;
  final VoidCallback? onActionTap;
  final VoidCallback? onTap;
  final VoidCallback? onClose;
  final String? closeSemanticLabel;

  static const Key closeButtonKey =
      ValueKey<String>('z_notice_banner_close_button');
  static const Key actionButtonKey =
      ValueKey<String>('z_notice_banner_action_button');

  @override
  State<ZNoticeBanner> createState() => _ZNoticeBannerState();
}

class _ZNoticeBannerState extends State<ZNoticeBanner>
    with SingleTickerProviderStateMixin {
  static const Curve _marqueeDwellCurve = Interval(
    0.03,
    0.97,
    curve: Curves.easeInOut,
  );

  AnimationController? _marqueeController;
  final ScrollController _scrollController = ScrollController();
  bool _marqueeSyncScheduled = false;
  bool _disableAnimations = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _disableAnimations = MediaQuery.disableAnimationsOf(context);
    _syncMarquee();
  }

  @override
  void didUpdateWidget(ZNoticeBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.mode != oldWidget.mode || widget.text != oldWidget.text) {
      _syncMarquee();
    }
  }

  void _syncMarquee() {
    if (widget.mode == ZNoticeBannerMode.marquee && !_disableAnimations) {
      _scheduleMarqueeSync();
    } else {
      _disposeMarqueeController();
    }
  }

  void _scheduleMarqueeSync() {
    if (_marqueeSyncScheduled) return;
    _marqueeSyncScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _marqueeSyncScheduled = false;
      if (!mounted) return;
      if (widget.mode != ZNoticeBannerMode.marquee || _disableAnimations) {
        _disposeMarqueeController();
        return;
      }
      if (!_scrollController.hasClients) {
        return;
      }
      _updateMarqueePlayback(_scrollController.position.maxScrollExtent);
    });
  }

  void _updateMarqueePlayback(double maxExtent) {
    if (!mounted ||
        widget.mode != ZNoticeBannerMode.marquee ||
        _disableAnimations) {
      _disposeMarqueeController();
      return;
    }
    if (maxExtent > 0) {
      final controller = _marqueeController ??= AnimationController(
        vsync: this,
        duration: const Duration(seconds: 10),
      )..addListener(_onMarqueeTick);
      if (!controller.isAnimating) {
        controller.repeat(reverse: true);
      }
    } else {
      _disposeMarqueeController();
    }
  }

  void _disposeMarqueeController() {
    final controller = _marqueeController;
    if (controller != null) {
      controller
        ..removeListener(_onMarqueeTick)
        ..stop()
        ..dispose();
      _marqueeController = null;
    }
    if (_scrollController.hasClients && _scrollController.offset != 0) {
      _scrollController.jumpTo(0);
    }
  }

  void _onMarqueeTick() {
    if (!_scrollController.hasClients) return;
    final maxExtent = _scrollController.position.maxScrollExtent;
    if (maxExtent <= 0 || _disableAnimations) {
      _marqueeController?.stop();
      if (_scrollController.offset != 0) {
        _scrollController.jumpTo(0);
      }
      _scheduleMarqueeSync();
      return;
    }
    final rawValue = _marqueeController?.value ?? 0;
    final easedValue = _marqueeDwellCurve.transform(rawValue);
    _scrollController.jumpTo(maxExtent * easedValue);
  }

  @override
  void dispose() {
    _marqueeController?.removeListener(_onMarqueeTick);
    _marqueeController?.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.zTokens.noticeBanner;
    final l10n = context.zL10n;
    final (bg, fg, defaultIcon) = _resolveTone(t);
    final radius = widget.rounded ? BorderRadius.circular(t.radius) : null;
    final effectiveCloseLabel = widget.closeSemanticLabel ?? l10n.actionClose;

    final textWidget = switch (widget.mode) {
      ZNoticeBannerMode.wrapped => Text(
          widget.text,
          textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
          style: ZTextStyles.caption.copyWith(color: fg),
        ),
      ZNoticeBannerMode.singleLine => Text(
          widget.text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
          style: ZTextStyles.caption.copyWith(color: fg),
        ),
      ZNoticeBannerMode.marquee => RepaintBoundary(
          child: NotificationListener<ScrollMetricsNotification>(
            onNotification: (notification) {
              _updateMarqueePlayback(notification.metrics.maxScrollExtent);
              return false;
            },
            child: SingleChildScrollView(
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.text,
                    maxLines: 1,
                    textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                    style: ZTextStyles.caption.copyWith(color: fg),
                  ),
                  const SizedBox(width: ZSpacing.s6),
                ],
              ),
            ),
          ),
        ),
    };

    final hasTrailingButton = widget.closable ||
        (widget.actionText != null && widget.actionText!.isNotEmpty);

    final rowContent = ConstrainedBox(
      constraints: BoxConstraints(minHeight: t.minHeight),
      child: Padding(
        padding: EdgeInsets.only(
          left: t.paddingH,
          right: hasTrailingButton ? 0 : t.paddingH,
          top: widget.mode == ZNoticeBannerMode.wrapped ? t.paddingV : 0,
          bottom: widget.mode == ZNoticeBannerMode.wrapped ? t.paddingV : 0,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (widget.showIcon) ...[
              IconTheme(
                data: IconThemeData(size: t.iconSize, color: fg),
                child: widget.icon ?? Icon(defaultIcon),
              ),
              SizedBox(width: t.gap),
            ],
            Expanded(child: textWidget),
            if (widget.actionText != null && widget.actionText!.isNotEmpty)
              ZPressable(
                key: ZNoticeBanner.actionButtonKey,
                onTap: widget.onActionTap ?? widget.onTap,
                minWidth: t.minTouchTarget,
                minHeight: t.minTouchTarget,
                pressedColor: t.pressedOverlay,
                pressedOpacity: 0.72,
                borderRadius: radius,
                child: Center(
                  widthFactor: 1,
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: ZSpacing.s2),
                    child: Text(
                      widget.actionText!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                      style: ZTextStyles.caption.copyWith(
                        color: fg,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            if (widget.isLink && !widget.closable) ...[
              const SizedBox(width: ZSpacing.s1),
              Icon(
                Icons.chevron_right,
                size: t.iconSize,
                color: fg,
              ),
              if (hasTrailingButton) SizedBox(width: t.paddingH),
            ],
            if (widget.closable)
              ZPressable(
                key: ZNoticeBanner.closeButtonKey,
                onTap: widget.onClose,
                minWidth: t.minTouchTarget,
                minHeight: t.minTouchTarget,
                pressedColor: t.pressedOverlay,
                pressedOpacity: 0.72,
                borderRadius: radius,
                semanticLabel: effectiveCloseLabel,
                excludeSemantics: true,
                child: Center(
                  child: Icon(
                    Icons.close,
                    size: t.iconSize,
                    color: fg,
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    if (widget.onTap != null) {
      return Semantics(
        liveRegion: true,
        child: ZPressable(
          onTap: widget.onTap,
          normalColor: bg,
          pressedColor: Color.alphaBlend(t.pressedOverlay, bg),
          borderRadius: radius,
          semanticButton: true,
          child: rowContent,
        ),
      );
    }

    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: radius,
        ),
        child: rowContent,
      ),
    );
  }

  (Color bg, Color fg, IconData icon) _resolveTone(ZNoticeBannerTokens t) {
    return switch (widget.tone) {
      ZNoticeBannerTone.warning => (
          t.warningBg,
          t.warningFg,
          Icons.warning_amber_rounded,
        ),
      ZNoticeBannerTone.info => (
          t.infoBg,
          t.infoFg,
          Icons.info_outline_rounded,
        ),
      ZNoticeBannerTone.danger => (
          t.dangerBg,
          t.dangerFg,
          Icons.error_outline_rounded,
        ),
      ZNoticeBannerTone.success => (
          t.successBg,
          t.successFg,
          Icons.check_circle_outline_rounded,
        ),
      ZNoticeBannerTone.neutral => (
          t.neutralBg,
          t.neutralFg,
          Icons.campaign_outlined,
        ),
    };
  }
}
