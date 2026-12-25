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
  static const double _marqueeGap = ZSpacing.s6;
  static const double _marqueeVelocityPxPerSecond = 48.0;

  AnimationController? _marqueeController;
  final ScrollController _scrollController = ScrollController();
  bool _marqueeSyncScheduled = false;
  bool _shouldScroll = false;
  double _loopDistance = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.mode != ZNoticeBannerMode.marquee ||
        ZMotion.isReduced(context)) {
      _disposeMarqueeController();
      _shouldScroll = false;
      _loopDistance = 0;
    }
  }

  @override
  void didUpdateWidget(ZNoticeBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.mode != ZNoticeBannerMode.marquee) {
      _disposeMarqueeController();
      _shouldScroll = false;
      _loopDistance = 0;
    }
  }

  void _updateMarqueeMetrics({
    required bool shouldScroll,
    required double loopDistance,
  }) {
    final changed = shouldScroll != _shouldScroll ||
        (loopDistance - _loopDistance).abs() > 0.5 ||
        (shouldScroll && _marqueeController == null) ||
        (!shouldScroll && _marqueeController != null);
    _shouldScroll = shouldScroll;
    _loopDistance = shouldScroll ? loopDistance : 0;
    if (changed) {
      _scheduleMarqueeSync();
    }
  }

  void _scheduleMarqueeSync() {
    if (_marqueeSyncScheduled) return;
    _marqueeSyncScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _marqueeSyncScheduled = false;
      if (!mounted) return;
      _syncMarqueeController();
    });
  }

  void _syncMarqueeController() {
    if (!mounted ||
        widget.mode != ZNoticeBannerMode.marquee ||
        !_shouldScroll ||
        _loopDistance <= 0 ||
        ZMotion.isReduced(context)) {
      _disposeMarqueeController();
      return;
    }

    final durationMs = ((_loopDistance / _marqueeVelocityPxPerSecond) * 1000)
        .round()
        .clamp(1, 1 << 30);
    final duration = Duration(milliseconds: durationMs);

    final controller = _marqueeController;
    if (controller == null) {
      _marqueeController = AnimationController(
        vsync: this,
        duration: duration,
      )
        ..addListener(_onMarqueeTick)
        ..repeat();
      return;
    }

    if (controller.duration != duration) {
      final currentOffset = _scrollController.hasClients
          ? (_scrollController.offset % _loopDistance)
          : 0.0;
      final progress = (currentOffset / _loopDistance).clamp(0.0, 1.0);
      controller
        ..duration = duration
        ..value = progress
        ..repeat();
    } else if (!controller.isAnimating) {
      controller.repeat();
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
    if (!_scrollController.hasClients || !_shouldScroll || _loopDistance <= 0) {
      return;
    }
    final maxExtent = _scrollController.position.maxScrollExtent;
    if (maxExtent <= 0) {
      _disposeMarqueeController();
      return;
    }
    final value = _marqueeController?.value ?? 0;
    final targetOffset = (_loopDistance * value).clamp(0.0, maxExtent);
    _scrollController.jumpTo(targetOffset);
  }

  @override
  void dispose() {
    _marqueeController
      ?..removeListener(_onMarqueeTick)
      ..dispose();
    _marqueeController = null;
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
    final reducedMotion = ZMotion.isReduced(context);
    final captionStyle = ZTextStyles.caption.copyWith(color: fg);

    final textWidget = switch (widget.mode) {
      ZNoticeBannerMode.wrapped => Text(
          widget.text,
          textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
          style: captionStyle,
        ),
      ZNoticeBannerMode.singleLine => Text(
          widget.text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
          style: captionStyle,
        ),
      ZNoticeBannerMode.marquee when reducedMotion => Text(
          widget.text,
          textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
          style: captionStyle,
        ),
      ZNoticeBannerMode.marquee => RepaintBoundary(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final effectiveStyle =
                  DefaultTextStyle.of(context).style.merge(captionStyle);
              final textPainter = TextPainter(
                text: TextSpan(text: widget.text, style: effectiveStyle),
                maxLines: 1,
                textDirection: Directionality.of(context),
                textScaler: MediaQuery.textScalerOf(context),
                textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
              )..layout();
              final textWidth = textPainter.width;
              textPainter.dispose();

              final viewportWidth = constraints.maxWidth;
              final shouldScroll = viewportWidth.isFinite &&
                  viewportWidth > 0 &&
                  textWidth > viewportWidth;
              final loopDistance = shouldScroll ? textWidth + _marqueeGap : 0.0;
              _updateMarqueeMetrics(
                shouldScroll: shouldScroll,
                loopDistance: loopDistance,
              );

              return SingleChildScrollView(
                controller: _scrollController,
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                child: shouldScroll
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.text,
                            maxLines: 1,
                            textHeightBehavior:
                                ZTextStyles.defaultTextHeightBehavior,
                            style: captionStyle,
                          ),
                          const SizedBox(width: _marqueeGap),
                          ExcludeSemantics(
                            child: Text(
                              widget.text,
                              maxLines: 1,
                              textHeightBehavior:
                                  ZTextStyles.defaultTextHeightBehavior,
                              style: captionStyle,
                            ),
                          ),
                        ],
                      )
                    : Text(
                        widget.text,
                        maxLines: 1,
                        textHeightBehavior:
                            ZTextStyles.defaultTextHeightBehavior,
                        style: captionStyle,
                      ),
              );
            },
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
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: t.paddingV),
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
                  ],
                ),
              ),
            ),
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
                  heightFactor: 1,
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
                Icons.chevron_right_rounded,
                size: t.arrowSize,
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
                  widthFactor: 1,
                  heightFactor: 1,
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
