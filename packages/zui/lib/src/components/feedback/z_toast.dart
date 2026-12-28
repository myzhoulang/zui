import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import '../../internal/z_motion_primitives.dart';

/// 轻提示类型（对齐 Vant 4 Toast `type`）。
enum ZToastType { text, loading, success, fail }

/// 轻提示弹出位置（对齐 Vant 4 Toast `position`）。
enum ZToastPosition { top, middle, bottom }

/// 加载提示图标形态（对齐 Vant 4 Toast `loadingType`）。
enum ZToastLoadingType { circular, spinner }

/// 当前活动的轻提示控制器，支持原地动态更新（[update]）与手动关闭（[close]）。
class ZToastController {
  ZToastController._({
    required _ZToastConfig initialConfig,
    required this.onClose,
    required this.tokens,
  }) : _config = ValueNotifier<_ZToastConfig>(initialConfig);

  final ValueNotifier<_ZToastConfig> _config;
  final VoidCallback? onClose;
  final ZTokens tokens;

  OverlayEntry? _entry;
  VoidCallback? _onDismissRequest;
  VoidCallback? _onImmediateDismiss;
  bool _active = true;
  bool _closed = false;
  bool _notifierDisposed = false;

  /// 当前轻提示是否仍处于展示状态。
  bool get isActive => _active && !_closed;

  /// 原地更新当前轻提示文案、类型、图标或交互配置，不会闪烁重建弹层。
  /// 传入 [duration] 时会重置自动关闭定时器；传入 [Duration.zero] 则保持常驻。
  void update({
    String? message,
    ZToastType? type,
    Widget? icon,
    bool clearIcon = false,
    ZToastPosition? position,
    ZToastLoadingType? loadingType,
    bool? forbidClick,
    bool? overlay,
    bool? closeOnClick,
    bool? closeOnClickOverlay,
    Duration? duration,
  }) {
    if (!isActive) return;
    final prev = _config.value;
    _config.value = prev.copyWith(
      message: message,
      type: type,
      icon: clearIcon ? null : (icon ?? prev.icon),
      clearIcon: clearIcon,
      position: position,
      loadingType: loadingType,
      forbidClick: forbidClick,
      overlay: overlay,
      closeOnClick: closeOnClick,
      closeOnClickOverlay: closeOnClickOverlay,
      duration: duration,
      durationRevision:
          duration != null ? prev.durationRevision + 1 : prev.durationRevision,
    );
  }

  /// 关闭当前轻提示。[immediate] 为 `true` 时立即移除不播放退场动画。
  void close({bool immediate = false}) {
    if (_closed) return;
    _closed = true;
    _active = false;

    if (identical(_activeController, this)) {
      _activeController = null;
    }

    if (immediate) {
      _removeEntry();
      final immediateDismiss = _onImmediateDismiss;
      _onImmediateDismiss = null;
      if (immediateDismiss != null) {
        immediateDismiss();
        _disposeNotifier();
      }
      onClose?.call();
      return;
    }

    final dismiss = _onDismissRequest;
    if (dismiss != null) {
      dismiss();
    } else {
      _removeEntry();
      final immediateDismiss = _onImmediateDismiss;
      _onImmediateDismiss = null;
      if (immediateDismiss != null) {
        immediateDismiss();
        _disposeNotifier();
      }
      onClose?.call();
    }
  }

  void _finishAnimatedDismiss() {
    _removeEntry();
    onClose?.call();
  }

  void _removeEntry() {
    final entry = _entry;
    _entry = null;
    if (entry != null && entry.mounted) {
      entry.remove();
    }
  }

  void _disposeNotifier() {
    if (_notifierDisposed) return;
    _notifierDisposed = true;
    _config.dispose();
  }
}

ZToastController? _activeController;

/// 轻提示函数式入口（参考 Vant 4 Toast，基于 `Overlay` 单例实现，不依赖 Material `SnackBar`）。
/// 同步返回 [ZToastController]，便于原地动态更新文案或手动关闭。
ZToastController showZToast(
  BuildContext context,
  String message, {
  ZToastType type = ZToastType.text,
  ZToastPosition position = ZToastPosition.middle,
  ZToastLoadingType loadingType = ZToastLoadingType.circular,
  Widget? icon,
  Duration duration = const Duration(seconds: 2),
  bool forbidClick = false,
  bool overlay = false,
  bool closeOnClick = false,
  bool closeOnClickOverlay = false,
  VoidCallback? onClose,
  bool useRootOverlay = true,
}) {
  final tokens = context.zTokens;

  // 单例覆盖：立即关闭旧的轻提示，避免动画残留或排队堆积。
  _activeController?.close(immediate: true);

  final controller = ZToastController._(
    initialConfig: _ZToastConfig(
      message: message,
      type: type,
      icon: icon,
      position: position,
      loadingType: loadingType,
      forbidClick: forbidClick,
      overlay: overlay,
      closeOnClick: closeOnClick,
      closeOnClickOverlay: closeOnClickOverlay,
      duration: duration,
      durationRevision: 0,
    ),
    onClose: onClose,
    tokens: tokens,
  );

  final overlayState = Overlay.maybeOf(context, rootOverlay: useRootOverlay);
  if (overlayState != null && overlayState.mounted) {
    final entry = OverlayEntry(
      builder: (_) => _ZToastOverlayWidget(controller: controller),
    );
    controller._entry = entry;
    _activeController = controller;
    overlayState.insert(entry);
    return controller;
  }

  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger != null && messenger.mounted) {
    final t = tokens.toast;
    messenger.hideCurrentSnackBar();
    final snackBarController = messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: t.bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(t.radius),
        ),
        duration: duration > Duration.zero ? duration : const Duration(days: 1),
        content: Semantics(
          liveRegion: true,
          label: message,
          child: Text(
            message,
            textAlign: TextAlign.center,
            textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
            style: ZTextStyles.body.copyWith(color: t.text),
          ),
        ),
      ),
    );
    controller._onImmediateDismiss = () {
      if (messenger.mounted) {
        snackBarController.close();
      }
    };
    _activeController = controller;
    unawaited(
      snackBarController.closed.then((_) {
        if (controller._closed) return;
        controller._closed = true;
        controller._active = false;
        controller._onImmediateDismiss = null;
        if (identical(_activeController, controller)) {
          _activeController = null;
        }
        controller._disposeNotifier();
        controller.onClose?.call();
      }),
    );
    return controller;
  }

  // 无可用 Overlay 或 ScaffoldMessenger 时安全降级，避免抛出 FlutterError。
  controller._active = false;
  controller._closed = true;
  controller._disposeNotifier();
  return controller;
}

/// 轻提示静态门面（对齐 Vant 4 `showToast` / `showLoadingToast` / `showSuccessToast` / `showFailToast` / `closeToast`）。
abstract final class ZToast {
  static const Key toastBoxKey = ValueKey<String>('z_toast_box');
  static const Key overlayKey = ValueKey<String>('z_toast_overlay');

  static ZToastController show(
    BuildContext context,
    String message, {
    ZToastType type = ZToastType.text,
    ZToastPosition position = ZToastPosition.middle,
    ZToastLoadingType loadingType = ZToastLoadingType.circular,
    Widget? icon,
    Duration duration = const Duration(seconds: 2),
    bool forbidClick = false,
    bool overlay = false,
    bool closeOnClick = false,
    bool closeOnClickOverlay = false,
    VoidCallback? onClose,
    bool useRootOverlay = true,
  }) =>
      showZToast(
        context,
        message,
        type: type,
        position: position,
        loadingType: loadingType,
        icon: icon,
        duration: duration,
        forbidClick: forbidClick,
        overlay: overlay,
        closeOnClick: closeOnClick,
        closeOnClickOverlay: closeOnClickOverlay,
        onClose: onClose,
        useRootOverlay: useRootOverlay,
      );

  /// 加载提示：默认常驻（`Duration.zero`）且禁止背景点击（`forbidClick: true`）。
  static ZToastController loading(
    BuildContext context, {
    String message = '',
    ZToastPosition position = ZToastPosition.middle,
    ZToastLoadingType loadingType = ZToastLoadingType.circular,
    Duration duration = Duration.zero,
    bool forbidClick = true,
    bool overlay = false,
    bool closeOnClick = false,
    bool closeOnClickOverlay = false,
    VoidCallback? onClose,
    bool useRootOverlay = true,
  }) =>
      showZToast(
        context,
        message,
        type: ZToastType.loading,
        position: position,
        loadingType: loadingType,
        duration: duration,
        forbidClick: forbidClick,
        overlay: overlay,
        closeOnClick: closeOnClick,
        closeOnClickOverlay: closeOnClickOverlay,
        onClose: onClose,
        useRootOverlay: useRootOverlay,
      );

  /// 成功提示：大图标 + 居中文案，默认 2 秒自动关闭。
  static ZToastController success(
    BuildContext context,
    String message, {
    ZToastPosition position = ZToastPosition.middle,
    Duration duration = const Duration(seconds: 2),
    bool forbidClick = false,
    bool overlay = false,
    bool closeOnClick = false,
    bool closeOnClickOverlay = false,
    VoidCallback? onClose,
    bool useRootOverlay = true,
  }) =>
      showZToast(
        context,
        message,
        type: ZToastType.success,
        position: position,
        duration: duration,
        forbidClick: forbidClick,
        overlay: overlay,
        closeOnClick: closeOnClick,
        closeOnClickOverlay: closeOnClickOverlay,
        onClose: onClose,
        useRootOverlay: useRootOverlay,
      );

  /// 失败提示：大图标 + 居中文案，默认 2 秒自动关闭。
  static ZToastController fail(
    BuildContext context,
    String message, {
    ZToastPosition position = ZToastPosition.middle,
    Duration duration = const Duration(seconds: 2),
    bool forbidClick = false,
    bool overlay = false,
    bool closeOnClick = false,
    bool closeOnClickOverlay = false,
    VoidCallback? onClose,
    bool useRootOverlay = true,
  }) =>
      showZToast(
        context,
        message,
        type: ZToastType.fail,
        position: position,
        duration: duration,
        forbidClick: forbidClick,
        overlay: overlay,
        closeOnClick: closeOnClick,
        closeOnClickOverlay: closeOnClickOverlay,
        onClose: onClose,
        useRootOverlay: useRootOverlay,
      );

  /// 立即关闭当前活动的轻提示。
  static void clear() {
    _activeController?.close(immediate: true);
  }
}

@immutable
class _ZToastConfig {
  const _ZToastConfig({
    required this.message,
    required this.type,
    required this.icon,
    required this.position,
    required this.loadingType,
    required this.forbidClick,
    required this.overlay,
    required this.closeOnClick,
    required this.closeOnClickOverlay,
    required this.duration,
    required this.durationRevision,
  });

  final String message;
  final ZToastType type;
  final Widget? icon;
  final ZToastPosition position;
  final ZToastLoadingType loadingType;
  final bool forbidClick;
  final bool overlay;
  final bool closeOnClick;
  final bool closeOnClickOverlay;
  final Duration duration;
  final int durationRevision;

  _ZToastConfig copyWith({
    String? message,
    ZToastType? type,
    Widget? icon,
    bool clearIcon = false,
    ZToastPosition? position,
    ZToastLoadingType? loadingType,
    bool? forbidClick,
    bool? overlay,
    bool? closeOnClick,
    bool? closeOnClickOverlay,
    Duration? duration,
    int? durationRevision,
  }) {
    return _ZToastConfig(
      message: message ?? this.message,
      type: type ?? this.type,
      icon: clearIcon ? null : (icon ?? this.icon),
      position: position ?? this.position,
      loadingType: loadingType ?? this.loadingType,
      forbidClick: forbidClick ?? this.forbidClick,
      overlay: overlay ?? this.overlay,
      closeOnClick: closeOnClick ?? this.closeOnClick,
      closeOnClickOverlay: closeOnClickOverlay ?? this.closeOnClickOverlay,
      duration: duration ?? this.duration,
      durationRevision: durationRevision ?? this.durationRevision,
    );
  }
}

class _ZToastOverlayWidget extends StatefulWidget {
  const _ZToastOverlayWidget({required this.controller});

  final ZToastController controller;

  @override
  State<_ZToastOverlayWidget> createState() => _ZToastOverlayWidgetState();
}

class _ZToastOverlayWidgetState extends State<_ZToastOverlayWidget>
    with TickerProviderStateMixin {
  late final AnimationController _enterController;
  late final CurvedAnimation _curvedAnim;
  late final Animation<double> _fadeAnim;
  late final Animation<double> _scaleAnim;
  final ZMicroShakeController _shakeController = ZMicroShakeController();
  AnimationController? _spinnerController;
  Timer? _dismissTimer;
  int _lastDurationRevision = -1;
  int _iconReplayRevision = 0;
  ZToastType? _lastType;
  bool _lastHadCustomIcon = false;
  late final bool _initialFailShake;
  bool _initialized = false;
  bool _dismissing = false;
  Duration _strokeDelay = Duration.zero;
  Duration _strokeDuration = Duration.zero;
  Duration _shakeDelay = Duration.zero;

  ZMotionScheme _motionOf(BuildContext context) =>
      widget.controller.tokens.motion;

  Duration _containerEnterDuration(ZMotionScheme motion, bool reduced) =>
      reduced
          ? Duration.zero
          : Duration(
              milliseconds:
                  math.max(1, (motion.fast.inMilliseconds * 0.8).round()),
            );

  Duration _strokeAnimDuration(ZMotionScheme motion, bool reduced) => reduced
      ? Duration.zero
      : Duration(
          milliseconds:
              math.max(1, (motion.normal.inMilliseconds * 0.8).round()),
        );

  @override
  void initState() {
    super.initState();
    final motion = widget.controller.tokens.motion;
    _enterController = AnimationController(
      vsync: this,
      duration: _containerEnterDuration(motion, false),
      reverseDuration: motion.exitFast,
    );
    _curvedAnim = CurvedAnimation(
      parent: _enterController,
      curve: motion.enter,
      reverseCurve: motion.exit,
    );
    _fadeAnim = _curvedAnim;
    _scaleAnim = Tween<double>(begin: 0.94, end: 1.0).animate(_curvedAnim);

    widget.controller._onDismissRequest = _startAnimatedDismiss;
    widget.controller._config.addListener(_onConfigChanged);
    final initial = widget.controller._config.value;
    _lastType = initial.type;
    _lastHadCustomIcon = initial.icon != null;
    _initialFailShake = initial.type == ZToastType.fail && initial.icon == null;
    _syncConfig(initial, isInitial: true);
    unawaited(_enterController.forward());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = ZMotion.isReduced(context);
    final motion = _motionOf(context);
    _enterController
      ..duration = _containerEnterDuration(motion, reduced)
      ..reverseDuration = reduced ? Duration.zero : motion.exitFast;
    _curvedAnim
      ..curve = motion.enter
      ..reverseCurve = motion.exit;
    _strokeDuration = _strokeAnimDuration(motion, reduced);

    if (!_initialized) {
      _initialized = true;
      final config = widget.controller._config.value;
      _strokeDelay = reduced ? Duration.zero : motion.micro;
      _shakeDelay = reduced
          ? Duration.zero
          : Duration(
              milliseconds: _strokeDelay.inMilliseconds +
                  (_strokeDuration.inMilliseconds * 0.7).round(),
            );
      if (reduced && !_dismissing) {
        _enterController.value = 1.0;
      }
      if (config.type == ZToastType.fail && config.icon == null) {
        ZHaptics.lightImpact(context, enabled: motion.hapticsEnabled);
      }
      return;
    }

    if (reduced &&
        !_dismissing &&
        _enterController.status == AnimationStatus.forward) {
      _enterController.value = 1.0;
    }
  }

  void _onConfigChanged() {
    if (!mounted) return;
    _syncConfig(widget.controller._config.value, isInitial: false);
    setState(() {});
  }

  void _syncConfig(_ZToastConfig config, {required bool isInitial}) {
    final needsSpinner = config.type == ZToastType.loading &&
        config.loadingType == ZToastLoadingType.spinner;
    if (needsSpinner) {
      _spinnerController ??= AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 900),
      )..repeat();
    } else if (_spinnerController != null) {
      _spinnerController!.stop();
      _spinnerController!.dispose();
      _spinnerController = null;
    }

    if (!isInitial) {
      final hasCustomIcon = config.icon != null;
      final isDefaultFail = config.type == ZToastType.fail && !hasCustomIcon;
      if (!isDefaultFail) {
        _shakeController.cancel();
      }
      final isStrokeType =
          config.type == ZToastType.success || config.type == ZToastType.fail;
      final transitionedToStroke = isStrokeType &&
          !hasCustomIcon &&
          (_lastType != config.type || _lastHadCustomIcon);
      if (transitionedToStroke) {
        final reduced = ZMotion.isReduced(context);
        final motion = _motionOf(context);
        _iconReplayRevision++;
        _strokeDelay = Duration.zero;
        _strokeDuration = _strokeAnimDuration(motion, reduced);
        _shakeDelay = reduced
            ? Duration.zero
            : Duration(
                milliseconds: (_strokeDuration.inMilliseconds * 0.7).round(),
              );
        if (isDefaultFail) {
          if (!reduced) {
            _shakeController.shake();
          }
          ZHaptics.lightImpact(context, enabled: motion.hapticsEnabled);
        }
      }
      _lastType = config.type;
      _lastHadCustomIcon = hasCustomIcon;
    }

    if (config.durationRevision != _lastDurationRevision) {
      _lastDurationRevision = config.durationRevision;
      _dismissTimer?.cancel();
      _dismissTimer = null;
      if (config.duration > Duration.zero) {
        _dismissTimer = Timer(config.duration, () {
          if (mounted) {
            widget.controller.close();
          }
        });
      }
    }
  }

  Future<void> _startAnimatedDismiss() async {
    if (_dismissing) return;
    _dismissing = true;
    _dismissTimer?.cancel();
    _dismissTimer = null;
    if (mounted) {
      if (ZMotion.isReduced(context)) {
        _enterController.value = 0.0;
      } else {
        await _enterController.reverse();
      }
    }
    widget.controller._finishAnimatedDismiss();
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    _dismissTimer = null;
    widget.controller._onDismissRequest = null;
    widget.controller._config.removeListener(_onConfigChanged);
    widget.controller._active = false;
    if (identical(_activeController, widget.controller)) {
      _activeController = null;
    }
    _shakeController.dispose();
    _spinnerController?.dispose();
    _curvedAnim.dispose();
    _enterController.dispose();
    widget.controller._disposeNotifier();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = widget.controller._config.value;
    final t = widget.controller.tokens.toast;
    final size = MediaQuery.maybeSizeOf(context) ?? const Size(375, 812);
    final padding = MediaQuery.maybePaddingOf(context) ?? EdgeInsets.zero;
    final viewInsetsBottom =
        MediaQuery.maybeViewInsetsOf(context)?.bottom ?? 0.0;
    final availableHeight = math.max(
      0.0,
      size.height - padding.top - padding.bottom - viewInsetsBottom,
    );
    final maxWidth = size.width * t.maxWidthFactor;
    final isTextOnly = config.type == ZToastType.text && config.icon == null;
    final showBackdrop =
        config.forbidClick || config.overlay || config.closeOnClickOverlay;

    final Widget boxContent = isTextOnly
        ? ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: t.textMinWidth,
              maxWidth: maxWidth,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: t.textPaddingH,
                vertical: t.textPaddingV,
              ),
              child: Text(
                config.message,
                textAlign: TextAlign.center,
                textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                style: ZTextStyles.body.copyWith(color: t.text),
              ),
            ),
          )
        : ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: t.iconBoxMinSize,
              minHeight: t.iconBoxMinSize,
              maxWidth: maxWidth,
            ),
            child: Padding(
              padding: EdgeInsets.all(t.iconBoxPadding),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedSwitcher(
                    duration: ZMotion.resolve(context, _motionOf(context).fast),
                    switchInCurve: _motionOf(context).enter,
                    switchOutCurve: _motionOf(context).exit,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: ZMotion.shouldAnimateSpatial(context)
                          ? ScaleTransition(
                              scale: animation.drive(
                                Tween<double>(begin: 0.75, end: 1.0),
                              ),
                              child: child,
                            )
                          : child,
                    ),
                    child: KeyedSubtree(
                      key: ValueKey<(ZToastType, ZToastLoadingType, int)>(
                        (
                          config.type,
                          config.loadingType,
                          identityHashCode(config.icon),
                        ),
                      ),
                      child: _buildIcon(config, t),
                    ),
                  ),
                  if (config.message.isNotEmpty) ...[
                    SizedBox(height: t.iconGap),
                    Text(
                      config.message,
                      textAlign: TextAlign.center,
                      textHeightBehavior: ZTextStyles.defaultTextHeightBehavior,
                      style: ZTextStyles.body.copyWith(color: t.text),
                    ),
                  ],
                ],
              ),
            ),
          );

    final semanticBox = Semantics(
      liveRegion: true,
      label: config.message,
      child: DecoratedBox(
        key: ZToast.toastBoxKey,
        decoration: BoxDecoration(
          color: t.bg,
          borderRadius: BorderRadius.circular(t.radius),
          border: t.borderColor != null
              ? Border.all(color: t.borderColor!, width: 1)
              : null,
        ),
        child: AnimatedSize(
          duration: ZMotion.resolve(context, _motionOf(context).fast),
          curve: _motionOf(context).standardCurve,
          alignment: Alignment.center,
          child: boxContent,
        ),
      ),
    );

    final shakenBox = ZMicroShake(
      controller: _shakeController,
      playOnMount: _initialFailShake,
      amplitude: 3.5,
      delay: _shakeDelay,
      child: semanticBox,
    );

    final toastBox = FadeTransition(
      opacity: _fadeAnim,
      child: ZMotion.isReduced(context)
          ? semanticBox
          : ScaleTransition(
              scale: _scaleAnim,
              child: shakenBox,
            ),
    );

    final interactiveToast = config.closeOnClick
        ? GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => widget.controller.close(),
            child: toastBox,
          )
        : IgnorePointer(child: toastBox);

    final EdgeInsets positionPadding = switch (config.position) {
      ZToastPosition.top =>
        EdgeInsets.only(top: availableHeight * t.edgeOffsetFactor),
      ZToastPosition.middle => EdgeInsets.zero,
      ZToastPosition.bottom =>
        EdgeInsets.only(bottom: availableHeight * t.edgeOffsetFactor),
    };

    final Alignment alignment = switch (config.position) {
      ZToastPosition.top => Alignment.topCenter,
      ZToastPosition.middle => Alignment.center,
      ZToastPosition.bottom => Alignment.bottomCenter,
    };

    final baseTheme = Theme.of(context);
    final mergedExtensions = baseTheme.extensions.values
        .where((ext) => ext is! ZTokens)
        .toList()
      ..add(widget.controller.tokens);

    return Theme(
      data: baseTheme.copyWith(extensions: mergedExtensions),
      child: Material(
        type: MaterialType.transparency,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (showBackdrop)
              Positioned.fill(
                child: GestureDetector(
                  key: ZToast.overlayKey,
                  behavior: HitTestBehavior.opaque,
                  onTap: config.closeOnClickOverlay
                      ? () => widget.controller.close()
                      : null,
                  child: ColoredBox(
                    color: config.overlay ? t.overlayBg : Colors.transparent,
                  ),
                ),
              ),
            Padding(
              padding: EdgeInsets.only(bottom: viewInsetsBottom),
              child: SafeArea(
                child: Padding(
                  padding: positionPadding,
                  child: Align(
                    alignment: alignment,
                    child: interactiveToast,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIcon(_ZToastConfig config, ZToastTokens t) {
    if (config.icon != null) {
      return IconTheme(
        data: IconThemeData(size: t.iconSize, color: t.iconColor),
        child: config.icon!,
      );
    }

    return switch (config.type) {
      ZToastType.loading => config.loadingType == ZToastLoadingType.spinner &&
              _spinnerController != null
          ? AnimatedBuilder(
              animation: _spinnerController!,
              builder: (_, __) => CustomPaint(
                size: Size.square(t.loadingSize),
                painter: _ZToastSpinnerPainter(
                  color: t.iconColor,
                  progress: _spinnerController!.value,
                ),
              ),
            )
          : SizedBox.square(
              dimension: t.loadingSize,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: t.iconColor,
              ),
            ),
      ZToastType.success => ZStrokePathIcon.check(
          color: t.iconColor,
          size: t.iconSize,
          duration: _strokeDuration,
          delay: _strokeDelay,
          replayKey: _iconReplayRevision,
        ),
      ZToastType.fail => ZStrokePathIcon.cross(
          color: t.iconColor,
          size: t.iconSize,
          duration: _strokeDuration,
          delay: _strokeDelay,
          replayKey: _iconReplayRevision,
        ),
      ZToastType.text => const SizedBox.shrink(),
    };
  }
}

class _ZToastSpinnerPainter extends CustomPainter {
  const _ZToastSpinnerPainter({
    required this.color,
    required this.progress,
  });

  static const int _spokeCount = 12;

  final Color color;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;
    final activeIndex = (progress * _spokeCount).floor() % _spokeCount;

    final paint = Paint()
      ..strokeWidth = size.width * 0.08
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < _spokeCount; i++) {
      final distance = (i - activeIndex + _spokeCount) % _spokeCount;
      final alpha = 0.25 + 0.75 * (distance / (_spokeCount - 1));
      paint.color = color.withValues(alpha: alpha);

      final angle = (2 * math.pi * i) / _spokeCount;
      final cosA = math.cos(angle);
      final sinA = math.sin(angle);
      final start = center + Offset(cosA * radius * 0.48, sinA * radius * 0.48);
      final end = center + Offset(cosA * radius * 0.92, sinA * radius * 0.92);
      canvas.drawLine(start, end, paint);
    }
  }

  @override
  bool shouldRepaint(_ZToastSpinnerPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
